// Chooses how each goal constraint lowers to match steps, and records the
// facts its emitter reads, on the constraint itself. Runs once the goal ast
// is bound and checked; the compiler only emits.
const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const Ast = @import("goal_ast.zig");
const Frontend = @import("../frontend.zig");

frontend: *const Frontend,

const GoalLowering = @This();

// Choose the lowering of every constraint in the module's goal ast: each
// match arm's constraints and each constraint set. Payloads are allocated
// in `allocator`, which must live as long as the ast.
pub fn lowerModule(frontend: *const Frontend, allocator: Allocator, ast: *Ast) error{OutOfMemory}!void {
    const self: GoalLowering = .{ .frontend = frontend };
    for (ast.goals.items) |*rnode| switch (rnode.node) {
        .match => |*match| for (match.arms.items) |*arm| {
            try self.lowerConstraints(allocator, ast, arm.constraints.items);
            arm.object_keys = try objectKeys(allocator, arm.constraints.items);
        },
        else => {},
    };
    for (ast.constraint_sets.items) |*set| {
        try self.lowerConstraints(allocator, ast, set.constraints.items);
        set.object_keys = try objectKeys(allocator, set.constraints.items);
    }
}

// The const keys of each object place a scope's has_key constraints name,
// by place in first-key order.
fn objectKeys(allocator: Allocator, constraints: []const Ast.Constraint) error{OutOfMemory}![]const Ast.ObjectKeys {
    var groups = ArrayList(Ast.ObjectKeys).empty;
    for (constraints) |constraint| switch (constraint.kind) {
        .has_key => |c| if (Ast.ObjectKeys.of(groups.items, c.place).len == 0) {
            try groups.append(allocator, .{ .place = c.place, .keys = try placeKeys(allocator, constraints, c.place) });
        },
        else => {},
    };
    return groups.items;
}

fn placeKeys(allocator: Allocator, constraints: []const Ast.Constraint, place: Ast.PlaceId) error{OutOfMemory}![]const Frontend.StringTable.Id {
    var keys = ArrayList(Frontend.StringTable.Id).empty;
    for (constraints) |constraint| switch (constraint.kind) {
        .has_key => |c| if (c.place == place) try keys.append(allocator, c.sid),
        else => {},
    };
    return keys.items;
}

pub fn hasUnsupported(constraints: []const Ast.Constraint) bool {
    for (constraints) |constraint| {
        if (constraint.lowering == .unsupported) return true;
    }
    return false;
}

// A typed solve_merge whose parts are all values — yet with no
// solvable part and no binder — is the residue of an unresolvable
// scheduling cycle: each merge's eval reads a slot another stuck merge
// was expected to bind, so the fixpoint never orders them, falls back
// to source order, and leaves a merge with nothing to solve for and
// reads that stay unbound.
//
// A merge with a solvable-shaped part (a binder, or a nested structural
// sub-pattern such as a range or repeat) does have something to solve;
// it is an unlowered feature, not a cycle. Binding analysis records a
// leftover binder in solvable_index, so a null index with a bind or
// placeholder part cannot occur — the sub-pattern check is what
// separates the solvable-but-unlowered merges from genuine cycles.
pub fn hasUnresolvableCycle(constraints: []const Ast.Constraint) bool {
    for (constraints) |constraint| switch (constraint.kind) {
        .solve_merge => |c| {
            if (c.ty == null or c.solvable_index != null) continue;
            var has_solvable_part = false;
            for (c.parts.items) |part| switch (part) {
                .bind, .placeholder, .sub => has_solvable_part = true,
                else => {},
            };
            if (!has_solvable_part) return true;
        },
        else => {},
    };
    return false;
}

fn lowerConstraints(self: GoalLowering, allocator: Allocator, ast: *const Ast, constraints: []Ast.Constraint) error{OutOfMemory}!void {
    for (constraints) |*constraint| constraint.lowering = try self.constraintLowering(allocator, ast, constraint.*);
    // Only one claimer may share the claim register block per window.
    if (!singleClaimer(constraints)) {
        for (constraints) |*constraint| switch (constraint.kind) {
            .claim_members => constraint.lowering = .unsupported,
            else => {},
        };
    }
}

fn constraintLowering(self: GoalLowering, allocator: Allocator, ast: *const Ast, constraint: Ast.Constraint) error{OutOfMemory}!Ast.Lowering {
    return switch (constraint.kind) {
        .is_type => .step,
        .len_eq, .len_min, .keys_exact, .keys_min => .step,
        .has_key, .str_prefix, .str_suffix, .bind, .eq_slot, .eq_global => .step,
        .eq_const => .step,
        .eval_eq => .step,
        .in_range => |c| if (rangeLimitsSupported(c.lower, c.upper)) .step else .unsupported,
        // A bare negation composes with any inner but an unresolved local. An
        // evaluable inner (read, global, expr) negates its own evaluated result;
        // a structural inner (bind, placeholder, sub) negates the scrutinee and
        // matches against it in a child window.
        .negated => |c| if (c.part != .local) .step else .unsupported,
        // A template lowers either to the static prefix/suffix/slice
        // layout (path A) or to the cursor-chomp path (path B).
        .match_template => |c| if (try self.templateLowering(allocator, ast, c.segments.items)) |template| .{ .template = template } else .unsupported,
        // A search pair steps when its key sub-pattern is a shallow
        // leaf (bind, ignore, or bound-local probe) or a computed key.
        // Its value matches in a nested window, scrutinized by the found
        // member, whose own steps reject an unsupported value. A bound
        // key probes its member directly; an unbound key scans; either
        // way the value's window is the same.
        .search_key => |c| if (searchKeySupported(ast, c.key)) .{ .search = searchKeyMode(ast, c.key) } else .unsupported,
        .solve_merge => |c| if (try self.mergeLowering(allocator, ast, c.ty, c.parts.items, c.solvable_index)) |merge| .{ .merge = merge } else .unsupported,
        .solve_repeat => |c| if (self.repeatLowering(ast, c.pattern, c.count_factors.items, c.solvable_index)) |shape| .{ .repeat = shape } else .unsupported,
        .claim_members => |c| if (self.claimMembersLowering(ast, c)) |shape| .{ .claim = shape } else .unsupported,
        .local => .unsupported,
    };
}

// The merge's static type picks its emitter; an untyped merge takes the
// runtime-typed residual, and a string merge prefers it over the span
// cursor.
fn mergeLowering(self: GoalLowering, allocator: Allocator, ast: *const Ast, ty: ?Ast.ValueType, parts: []const Ast.Part, solvable_index: ?u32) error{OutOfMemory}!?Ast.MergeLowering {
    const merge_ty = ty orelse return if (self.mergeEvalSupported(ast, ty, parts, solvable_index)) .eval else null;
    return switch (merge_ty) {
        .number => if (classifyNumMergeStep(ast, ty, parts)) |step| .{ .number = step } else null,
        .boolean => if (classifyBoolMergeStep(ast, ty, parts)) |step| .{ .boolean = step } else null,
        .array => if (try self.arrayMergeLowering(allocator, ast, ty, parts, solvable_index)) |roles| .{ .array_span = roles } else null,
        .object => if (try self.objectMergeLowering(allocator, ast, ty, parts, solvable_index)) |roles| .{ .object_claim = roles } else null,
        .string => if (self.mergeEvalSupported(ast, ty, parts, solvable_index))
            .eval
        else if (try self.stringMergeCursorLowering(allocator, ast, ty, parts)) |segs|
            .{ .string_cursor = segs }
        else
            null,
        .null => null,
    };
}

// Whether an object-merge repeat part lowers to inline claim steps. The
// chunk must be an all-placeholder or constrained-pair object (the same
// shapes solve_repeat's object repeats accept); the count must step; and
// a solvable count is admitted only in the exact (no-rest) shape, where
// the object's member count determines it. An inexact (rest) shape needs
// a known count product — the surplus over the claimed groups feeds the
// rest.
fn claimMembersLowering(self: GoalLowering, ast: *const Ast, c: Ast.Constraint.ClaimMembers) ?Ast.ClaimLowering {
    if (c.pattern != .sub) return null;
    const chunk_set_id = c.pattern.sub;
    const object_len = repeatObjectLen(ast, chunk_set_id);
    var shape: Ast.ClaimLowering = .{
        .pair_len = object_len orelse repeatObjectSearchLen(ast, chunk_set_id) orelse return null,
        .all_placeholder = object_len != null,
        .count = null,
    };
    if (c.exact) {
        shape.count = self.repeatCountLowering(ast, c.count_factors.items, c.solvable_index) orelse return null;
        return shape;
    }
    // A rest takes the members past the claimed groups, so the count
    // cannot be derived from the member total: it must be a known product.
    if (c.solvable_index != null) return null;
    if (!self.repeatCountKnown(ast, c.count_factors.items)) return null;
    return shape;
}

// Whether at most one constraint in the set competes for the shared
// claim register block: an object-merge repeat's claim array persists
// until its members_rest place materializes, so a second claim, an
// object_search solve_repeat, or an object solve_merge (each of which
// reseeds the array) would alias it.
fn singleClaimer(constraints: []const Ast.Constraint) bool {
    var claimers: u32 = 0;
    for (constraints) |constraint| switch (constraint.kind) {
        .claim_members => claimers += 1,
        .solve_repeat, .solve_merge => switch (constraint.lowering) {
            .repeat => |shape| if (shape == .object_search) {
                claimers += 1;
            },
            .merge => |merge| if (merge == .object_claim) {
                claimers += 1;
            },
            else => {},
        },
        else => {},
    };
    return claimers <= 1;
}

// How a solve_repeat lowers to inline steps. `value`: the pattern
// operand evaluates at match time (a constant, a bound read, a module
// global, or any evaluable expression — a call, merge, or literal
// container), the count is derived from the scrutinee's value in place,
// and the count operand is tested against it. `chunk`: the pattern is a
// bare binder or placeholder solved from a known count. `range`: the
// pattern is a codepoint range scanned over a string value, the count is
// the codepoint count. `array`: the pattern is a fixed-length array of
// leaf-tested elements, matched chunk by chunk in a loop. Null rejects
// the repeat — deeper structural sub-patterns, non-evaluable pattern
// operands (alts, sequences, nested matches, value-cased local callees).
// `identity`: a bare-binder pattern with an unbound count claims the whole
// scrutinee greedily and binds the count to 1, the repeat's identity (an
// under-constrained trailing part with no scrutinee left to claim). A
// module global pushes via the eval bridge (constant, or a call for a
// zero-arity parser); a non-zero-arity global fails at emit.
fn repeatLowering(self: GoalLowering, ast: *const Ast, pattern_part: Ast.Part, factors: []const Ast.Part, solvable_index: ?u32) ?Ast.RepeatLowering {
    switch (pattern_part) {
        .expr => |id| if (self.evaluableExpr(ast, id)) {
            if (self.repeatCountLowering(ast, factors, solvable_index)) |count| return .{ .value = count };
        },
        .read, .global => if (self.repeatCountLowering(ast, factors, solvable_index)) |count| return .{ .value = count },
        .bind, .placeholder => {
            if (self.repeatCountKnown(ast, factors)) return .chunk;
            if (repeatCountBareUnbound(factors)) return .identity;
        },
        .sub => |set_id| if (self.repeatCountLowering(ast, factors, solvable_index)) |count| {
            if (repeatRangeConstraint(ast, set_id)) |range_constraint| {
                const rc = range_constraint.kind.in_range;
                return .{ .range = .{ .limits = .{ .lower = rc.lower, .upper = rc.upper }, .count = count } };
            }
            if (repeatArrayLen(ast, set_id)) |len| return .{ .array = .{ .len = len, .needs_loop = repeatChunkNeedsLoop(ast, set_id), .count = count } };
            if (repeatObjectLen(ast, set_id)) |len| return .{ .object = .{ .len = len, .count = count } };
            if (repeatObjectSearchLen(ast, set_id)) |len| return .{ .object_search = .{ .pair_len = len, .count = count } };
        },
        .local => {},
    }
    return null;
}

// The chunk element length of a repeat's fixed-length array
// sub-pattern, or null when the sub-pattern doesn't lower to the chunk
// loop. The root must be a fixed-length array (is_type + len_eq on
// place 0); its interior may nest arrays and constant-key objects of
// leaf tests and binds, matched per chunk in a nested window. Rests
// (variable length), ranges, searches, nested repeats, merges, and
// templates inside a chunk are not supported.
fn repeatArrayLen(ast: *const Ast, set_id: Ast.SetId) ?u8 {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len == 0) return null;

    var root_array = false;
    var len: ?u8 = null;
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| if (c.place == 0) {
            if (c.ty != .array) return null;
            root_array = true;
        },
        .len_eq => |c| if (c.place == 0) {
            if (c.len == 0) return null;
            len = c.len;
        },
        // Interior structure tests and leaf tests/binds; a bind
        // compares against the first chunk's value in later chunks.
        // (A range's own bind is not identity-checked across chunks —
        // a pre-existing limitation carried from the leaf-chunk path.)
        .keys_exact, .has_key, .bind, .eq_slot, .eq_const, .eq_global, .str_prefix, .str_suffix, .in_range => {},
        else => return null,
    };
    if (!root_array or len == null) return null;

    // Only fixed projections: the materialized chunk slice is
    // destructured like any array/object pattern. Rests and slices
    // would make the chunk variable-length.
    for (set.places.items) |def| switch (def) {
        .scrutinee, .elem, .key => {},
        else => return null,
    };
    return len;
}

// The member count of a repeat's all-placeholder object sub-pattern, or
// null. The chunk must be a fixed-size object ({_: _}, {_: _, _: _}) that
// imposes no key or value constraint on its members: the repeat then just
// counts members (count = object members / chunk members), with no
// per-member matching. A constrained member ({_: 1}) or a rest fails
// this shape — matching specific members of an unordered object per
// chunk is not a static step sequence; object_search handles the
// constrained-pair forms.
fn repeatObjectLen(ast: *const Ast, set_id: Ast.SetId) ?u8 {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return null;

    var root_object = false;
    var len: ?u8 = null;
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| {
            if (c.place != 0 or c.ty != .object) return null;
            root_object = true;
        },
        .keys_exact => |c| {
            if (c.place != 0 or c.count == 0) return null;
            len = c.count;
        },
        // Every pair must be a bare placeholder search: no key or value
        // constraint, so no member is narrowed and order is irrelevant.
        .search_key => |c| {
            if (c.place != 0) return null;
            const key_set = &ast.constraint_sets.items[c.key];
            const value_set = &ast.constraint_sets.items[c.value];
            if (key_set.constraints.items.len != 0) return null;
            if (value_set.constraints.items.len != 0) return null;
        },
        else => return null,
    };
    if (!root_object or len == null) return null;
    return len;
}

// The pair count of a repeat's constrained-pair object sub-pattern, or
// null. Generalizes repeatObjectLen past bare {_: _} pairs to pairs that
// narrow a member: search pairs with a placeholder or binding key and a
// value matched in a child window ({K: V}, {_: 1}, {_: 1, _: 2}), and const-key pairs
// (has_key) with a leaf value ({"q": _}, {"a": A}). Each group claims
// pair_count members exclusively from a claim array; group 0 binds and
// later groups compare (the rebound variant), so a binding or constant
// key re-probing a claimed member fails a second group. Structural
// const-key values are not supported.
fn repeatObjectSearchLen(ast: *const Ast, set_id: Ast.SetId) ?u8 {
    const set = &ast.constraint_sets.items[set_id];
    // Place 0 is the scrutinee; any others are const-key member
    // projections (`key %0 "..."`) whose leaf value constraints match
    // against the claimed member.
    for (set.places.items, 0..) |def, i| {
        if (i == 0) {
            if (def != .scrutinee) return null;
        } else switch (def) {
            .key => |k| if (k.src != 0) return null,
            else => return null,
        }
    }

    var root_object = false;
    var len: ?u8 = null;
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| {
            if (c.place == 0) {
                if (c.ty != .object) return null;
                root_object = true;
            }
        },
        .keys_exact => |c| {
            if (c.place != 0 or c.count == 0) return null;
            len = c.count;
        },
        .has_key => |c| {
            if (c.place != 0) return null;
        },
        .search_key => |c| {
            if (c.place != 0) return null;
            const key_set = &ast.constraint_sets.items[c.key];
            // The key is a fresh-member selector: a placeholder (no
            // constraint) or a single bind. A key that already tests
            // (a known probe) is not the shape this steps.
            if (key_set.constraints.items.len > 0) {
                if (key_set.constraints.items.len != 1) return null;
                if (key_set.constraints.items[0].kind != .bind) return null;
            }
        },
        // A const key's leaf value constraint on its projected place;
        // structural value kinds are not supported.
        .bind, .eq_const, .eq_slot, .eq_global => {},
        .in_range => |c| if (!rangeLimitsSupported(c.lower, c.upper)) return null,
        else => return null,
    };
    if (!root_object or len == null) return null;
    return len;
}

// Whether a repeat chunk constrains anything beyond the root array's
// type and length — i.e. needs the per-chunk matching loop. A chunk of
// bare placeholders (Array.length's `[_] * L`) does not.
fn repeatChunkNeedsLoop(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    for (set.constraints.items) |constraint| {
        if (Ast.constraintPrimaryPlace(constraint.kind)) |place| {
            if (place != 0) return true;
        }
    }
    return false;
}

// The single range constraint of a repeat's range sub-pattern, or
// null: exactly one place constrained by one in_range whose bounds
// are open, bound reads, or constants — the kinds the scan op
// encodes. Bind and evaluated bounds are not supported.
fn repeatRangeConstraint(ast: *const Ast, set_id: Ast.SetId) ?*const Ast.Constraint {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return null;
    if (set.constraints.items.len != 1) return null;
    const constraint = &set.constraints.items[0];
    switch (constraint.kind) {
        .in_range => |c| {
            if (!repeatRangeLimitSupported(ast, c.lower)) return null;
            if (!repeatRangeLimitSupported(ast, c.upper)) return null;
            return constraint;
        },
        else => return null,
    }
}

// A compound limit that would need inverse solving ((A + 1)..5) has no
// lowering.
fn rangeLimitsSupported(lower: Ast.Limit, upper: Ast.Limit) bool {
    return lower != .local and lower != .solve and upper != .local and upper != .solve;
}

fn repeatRangeLimitSupported(ast: *const Ast, limit: Ast.Limit) bool {
    return switch (limit) {
        .none, .read => true,
        .expr => |id| ast.constPatternNode(id),
        .bind, .local, .global, .solve => false,
    };
}

// How the count factors lower to inline steps against the derived
// count register, or null. A single factor keeps the established
// single-Part shapes (exact/bound counts, a bind, a placeholder, a
// range or leaf count-set); a lone evaluable scalar or global is a
// one-factor product. Multiple factors form a product: every
// non-solvable factor must be an evaluable scalar the derived count
// divides by, leaving the residual for the one unbound factor
// (solvable_index) to bind.
fn repeatCountLowering(self: GoalLowering, ast: *const Ast, factors: []const Ast.Part, solvable_index: ?u32) ?Ast.RepeatCountLowering {
    if (factors.len == 1) {
        return switch (factors[0]) {
            .placeholder, .bind, .read => .single,
            .global => .{ .product = null },
            .expr => |id| if (ast.constPatternNode(id))
                .single
            else if (self.evaluableExpr(ast, id))
                .{ .product = null }
            else
                null,
            .sub => |set_id| if (repeatCountSetSupported(ast, set_id)) .single else null,
            .local => null,
        };
    }
    var range: ?Ast.RangeFactor = null;
    for (factors, 0..) |factor, i| {
        if (solvable_index) |s| if (i == s) continue;
        switch (factor) {
            .read, .global => {},
            .expr => |id| if (!self.evaluableExpr(ast, id)) return null,
            // At most one range factor; solved as `r` in the count
            // product (r · U = residual) for a trailing unbound, or
            // bound-checked against the residual when none follows.
            .sub => |set_id| {
                if (range != null) return null;
                const rc = (repeatRangeConstraint(ast, set_id) orelse return null).kind.in_range;
                range = .{ .index = @intCast(i), .limits = .{ .lower = rc.lower, .upper = rc.upper } };
            },
            else => return null,
        }
    }
    return .{ .product = range };
}

// A count sub-set steps when it is a single place constrained by
// leaf tests: constant equality, ranges with supported bounds, binds,
// and bound reads. Merges, negations, and nested composites are not
// supported.
fn repeatCountSetSupported(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return false;
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .eq_const, .bind, .eq_slot => {},
        .in_range => |c| if (!rangeLimitsSupported(c.lower, c.upper)) return false,
        else => return false,
    };
    return true;
}

// Whether every count factor is an evaluable scalar (no unbound
// solvable, no structural sub-factor): their product is a known value
// usable as the chunk-solve input.
fn repeatCountKnown(self: GoalLowering, ast: *const Ast, factors: []const Ast.Part) bool {
    for (factors) |factor| switch (factor) {
        .read, .global => {},
        .expr => |id| if (!self.evaluableExpr(ast, id)) return false,
        else => return false,
    };
    return true;
}

// A count that is a single unbound binder or placeholder — nothing to
// evaluate and nothing to solve against. Paired with a greedy bare-binder
// pattern it is the repeat's identity (see repeatLowering `.identity`).
fn repeatCountBareUnbound(factors: []const Ast.Part) bool {
    return factors.len == 1 and switch (factors[0]) {
        .bind, .placeholder => true,
        else => false,
    };
}

// Whether a search pair's key sub-pattern lowers to inline steps. A key
// may bind, be ignored, probe a known member by a bound local or module
// global (the eval bridge pushes it for MatchClaimKey), evaluate a call
// to its key ({X("a"): 1}, pushed the same way), or be a computed
// sub-pattern ({"%(0 + N)": 1}, or a decomposed string merge like
// {"a" + B: 1}) the scan matches against each candidate key in a child
// window, which rejects an unsupported constraint. Const keys don't
// arise — a literal key is a has_key place.
fn searchKeySupported(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1 or set.constraints.items.len != 1) return true;
    return set.constraints.items[0].kind != .eq_const;
}

// A key that is a single bound local, module global, or evaluated
// expression is known before the search and probes its member; any other
// key scans. A scanned key binds when it is a single binder, matches its
// key sub-pattern when it has constraints, and accepts any key otherwise.
fn searchKeyMode(ast: *const Ast, set_id: Ast.SetId) Ast.SearchKey {
    if (ast.soleRootConstraint(set_id)) |constraint| switch (constraint.kind) {
        .eq_slot => |c| return .{ .probe = .{ .slot = c.slot } },
        .eq_global => |c| return .{ .probe = .{ .global = c.name } },
        .eval_eq => |c| return .{ .probe = .{ .expr = c.expr } },
        .bind => |c| return .{ .scan_bind = c.slot },
        else => {},
    };
    const set = &ast.constraint_sets.items[set_id];
    return if (set.constraints.items.len > 0) .scan_match else .scan_any;
}

// A number merge steps when exactly one part is the leftover — a bind,
// bound read, or placeholder, possibly under negations — and every
// other part is a value the residual subtracts: a constant number
// (folded), or a bound read, global, or call (evaluated per match). The
// leftover is the residual after subtracting the rest. A negated
// non-leftover part, a negated leftover paired with a runtime part, two
// unknowns, or a non-numeric part is not supported.
fn classifyNumMergeStep(
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
) ?Ast.NumMergeStep {
    if ((ty orelse return null) != .number) return null;
    var found: ?Ast.NumMergeStep = null;
    var has_runtime = false;
    for (parts, 0..) |part, i| {
        // A structural sub-pattern part (anything but the single-negated
        // -value shape handled below) is the leftover: the residual
        // feeds it as a scrutinee in a child window. Like a bind it must
        // be the sole unbound part.
        if (part == .sub) structural: {
            const set = &ast.constraint_sets.items[part.sub];
            if (set.constraints.items.len == 1 and set.constraints.items[0].kind == .negated) break :structural;
            if (found) |f| {
                if (f.leftover != .read or f.negate) return null;
                has_runtime = true;
            }
            found = .{ .part_index = i, .negate = false, .leftover = .{ .sub = part.sub }, .has_runtime_part = false };
            continue;
        }
        var negate = false;
        const inner = switch (part) {
            .sub => |set_id| blk: {
                const set = &ast.constraint_sets.items[set_id];
                if (set.constraints.items.len != 1) return null;
                switch (set.constraints.items[0].kind) {
                    .negated => |n| {
                        negate = n.count % 2 == 1;
                        break :blk n.part;
                    },
                    else => return null,
                }
            },
            else => part,
        };
        switch (inner) {
            // Unbound parts must be the single leftover.
            .bind, .placeholder => {
                if (found) |f| {
                    // A read already taken as the leftover demotes to a
                    // summed part when a genuine unbound appears.
                    if (f.leftover != .read or f.negate) return null;
                    has_runtime = true;
                }
                found = .{ .part_index = i, .negate = negate, .leftover = switch (inner) {
                    .bind => |l| .{ .bind = l.slot },
                    .placeholder => .placeholder,
                    else => unreachable,
                }, .has_runtime_part = false };
            },
            // A read is the leftover only until a genuine unbound part
            // claims that role; otherwise it is a summed runtime value.
            .read => |l| {
                if (found == null) {
                    found = .{ .part_index = i, .negate = negate, .leftover = .{ .read = l.slot }, .has_runtime_part = false };
                } else {
                    if (negate) return null;
                    has_runtime = true;
                }
            },
            // Summed value parts: constants fold, everything else
            // (calls, globals) evaluates at match time. Negation of a
            // summed part is unsupported inline.
            .expr => |node| {
                if (negate) return null;
                if (!ast.constNumberNode(node)) has_runtime = true;
            },
            .global => {
                if (negate) return null;
                has_runtime = true;
            },
            else => return null,
        }
    }
    var step = found orelse return null;
    // Negating the leftover flips the residual sign, which the runtime
    // subtraction chain does not express; reject it.
    if (step.negate and has_runtime) return null;
    step.has_runtime_part = has_runtime;
    return step;
}

// An untyped or string-typed merge steps when it has at most one
// solvable leftover — a bind, bound read, or placeholder — and every
// other part is an evaluable value. At match time the parts merge into
// one value whose runtime type selects the residual (MatchMergeEval):
// number subtract, string/array prefix/suffix, object key removal, or
// boolean OR. A structural leftover is not supported. String-typed
// merges reach here because literal+binder shapes decompose in the
// frontend (str_prefix/slice); only call-part shapes survive as
// solve_merge, and the runtime-typed residual solves them the same way.
fn mergeEvalSupported(self: GoalLowering, ast: *const Ast, ty: ?Ast.ValueType, parts: []const Ast.Part, solvable_index: ?u32) bool {
    if (ty != null and ty != .string) return false;
    if (parts.len < 2) return false;
    const si = solvable_index orelse {
        // No solvable: every part evaluates, so the merge is just an
        // equality test — value must equal the parts merged together.
        // A typed no-solvable merge is the unresolvable-cycle
        // heuristic's domain (hasUnresolvableCycle), so it stays out.
        if (ty != null) return false;
        for (parts) |part| {
            if (!self.evaluableMergePart(ast, part)) return false;
        }
        return true;
    };
    // Exactly one solvable, at any index; every other part evaluates.
    // The parts before it are a prefix and the parts after a suffix, so
    // the residual strips both ends (see emitMergeEvalSolve).
    switch (parts[si]) {
        .bind, .read, .placeholder => {},
        else => return false,
    }
    for (parts, 0..) |part, i| {
        if (i == si) continue;
        if (!self.evaluableMergePart(ast, part)) return false;
    }
    return true;
}

// Whether a string-typed merge lowers to the span-cursor template
// path: each part matches a substring in place — a string constant, a
// codepoint-range or spliced template sub-pattern — and at most one
// solvable (a merge-level bind/placeholder or a template hole) takes
// the residual span. Evaluated parts stay off this path: the span ops
// stringify values (template semantics), but a merge part that is not
// a string must fail, which mergeEvalSupported's runtime residual
// already handles.
fn stringMergeCursorLowering(
    self: GoalLowering,
    allocator: Allocator,
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
) error{OutOfMemory}!?[]const Ast.TemplateSeg {
    if ((ty orelse return null) != .string) return null;
    var segs = ArrayList(Ast.TemplateSeg).empty;
    for (parts) |part| switch (part) {
        .bind, .placeholder => try segs.append(allocator, .{ .solvable = .{ .raw = part } }),
        .expr => |id| if (ast.constStringNode(id)) {
            try segs.append(allocator, .{ .constant = id });
        } else return null,
        .sub => |set_id| {
            if (ast.templateSubTemplate(set_id)) |segments| {
                if (!try self.appendTemplateSegs(allocator, ast, segments, &segs)) return null;
            } else if (templateRangeLimits(ast, set_id)) |limits| {
                // A codepoint range chomps one character; a numeric
                // range would cast, which is template semantics, not
                // merge semantics.
                if (templateRangeNumeric(ast, limits)) return null;
                try segs.append(allocator, .{ .char_range = limits });
            } else return null;
        },
        else => return null,
    };
    if (templateSolvableCount(segs.items) > 1) return null;
    return segs.items;
}

// How each part of an object merge claims members, or null when the
// merge does not lower to inline claim steps: every non-solvable part
// is either a structural object whose set has the constrained-pair
// repeat shape (its members probed and claimed one at a time by the
// repeat-group steps) or a runtime object value (a bound read, module
// global, or evaluable expression, claimed whole by MatchClaimObject),
// and the solvable part, if any, is a bind or placeholder taking the
// unclaimed rest. A sub set holding a single object repeat
// (objectMergeRepeatPart) is also accepted.
fn objectMergeLowering(
    self: GoalLowering,
    allocator: Allocator,
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
    solvable_index: ?u32,
) error{OutOfMemory}!?[]const Ast.ObjectMergePart {
    if ((ty orelse return null) != .object) return null;
    const roles = try allocator.alloc(Ast.ObjectMergePart, parts.len);
    for (parts, roles, 0..) |part, *role, i| {
        if (solvable_index != null and solvable_index.? == i) {
            switch (part) {
                .bind, .placeholder => role.* = .solvable,
                else => return null,
            }
            continue;
        }
        role.* = switch (part) {
            .read, .global => .value,
            .expr => |id| if (self.evaluableExpr(ast, id)) .value else return null,
            .sub => |set_id| if (self.objectMergeRepeatPart(ast, set_id)) |repeat_constraint| blk: {
                const r = repeat_constraint.kind.solve_repeat;
                const chunk = r.pattern.sub;
                break :blk .{ .repeat = .{
                    .chunk = chunk,
                    .pair_len = repeatObjectLen(ast, chunk) orelse repeatObjectSearchLen(ast, chunk).?,
                    .count_factors = r.count_factors.items,
                } };
            } else if (repeatObjectSearchLen(ast, set_id) != null) .group else return null,
            else => return null,
        };
    }
    return roles;
}

// A merge part that is itself an object repeat: a sub set holding a
// single solve_repeat whose pattern is an object chunk. The count must
// be a known product — the merge's solvable takes the unclaimed rest,
// so an unbound count would be underdetermined, the same restriction
// claim_members places on its rest shape.
fn objectMergeRepeatPart(self: GoalLowering, ast: *const Ast, set_id: Ast.SetId) ?*const Ast.Constraint {
    const set = &ast.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return null;
    const constraint = &set.constraints.items[0];
    switch (constraint.kind) {
        .solve_repeat => |r| {
            if (r.pattern != .sub) return null;
            const chunk = r.pattern.sub;
            if (repeatObjectLen(ast, chunk) == null and repeatObjectSearchLen(ast, chunk) == null) return null;
            if (!self.repeatCountKnown(ast, r.count_factors.items)) return null;
            return constraint;
        },
        else => return null,
    }
}

// A merge part the eval bridge can push as a value (emitEvaluablePartValue):
// a bound read, a module global, or an evaluable expression. A
// non-zero-arity global still fails at emit, matching the number path.
fn evaluableMergePart(self: GoalLowering, ast: *const Ast, part: Ast.Part) bool {
    return switch (part) {
        .read, .global => true,
        .expr => |id| self.evaluableExpr(ast, id),
        else => false,
    };
}

// A boolean merge steps when every part but one is a literal `true` or
// `false` and the leftover is a bind, bound read, or placeholder.
// Booleans merge by OR, so the leftover claims the residual
// `scrutinee AND NOT static` (parts to its left claim first). Evaluated
// parts, globals, and second unknowns are not supported.
fn classifyBoolMergeStep(
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
) ?Ast.BoolMergeStep {
    if ((ty orelse return null) != .boolean) return null;
    var static_true = false;
    var found: ?Ast.BoolMergeStep = null;
    for (parts, 0..) |part, i| {
        switch (part) {
            .expr => |node| {
                if (ast.constBoolNode(node)) |b| {
                    if (b) static_true = true;
                } else return null;
            },
            .bind => |l| {
                if (found != null) return null;
                found = .{ .part_index = i, .leftover = .{ .bind = l.slot }, .static_true = false };
            },
            .read => |l| {
                if (found != null) return null;
                found = .{ .part_index = i, .leftover = .{ .read = l.slot }, .static_true = false };
            },
            .placeholder => {
                if (found != null) return null;
                found = .{ .part_index = i, .leftover = .placeholder, .static_true = false };
            },
            else => return null,
        }
    }
    var step = found orelse return null;
    step.static_true = static_true;
    return step;
}

// How each part of an array merge matches on the span-cursor
// scheduler, or null when the merge does not lower to it: every
// non-solvable part is a runtime array value (a bound read or an
// evaluable expression, compared element-wise by MatchSpanVal) or a
// fixed-length structural array (an empty base chomps nothing; a
// non-empty one slices a MatchSpanChunk matched in a child window, which
// rejects an unsupported interior), and the single solvable part is a bind or
// placeholder taking the residual span. Untyped merges keep the plan
// path.
fn arrayMergeLowering(
    self: GoalLowering,
    allocator: Allocator,
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
    solvable_index: ?u32,
) error{OutOfMemory}!?[]const Ast.ArrayMergePart {
    if ((ty orelse return null) != .array) return null;
    const roles = try allocator.alloc(Ast.ArrayMergePart, parts.len);
    for (parts, roles, 0..) |part, *role, i| {
        if (solvable_index != null and solvable_index.? == i) {
            switch (part) {
                .bind, .placeholder => role.* = .solvable,
                else => return null,
            }
            continue;
        }
        role.* = switch (part) {
            .read => .value,
            .expr => |id| if (ast.constPatternNode(id) or self.evaluableExpr(ast, id)) .value else return null,
            .sub => |set_id| .{ .chunk = arrayMergePartFixedLen(ast, set_id) orelse return null },
            else => return null,
        };
    }
    return roles;
}

// A fixed-length structural array merge part's element count, read from
// its len_eq constraint (a rest inside makes it len_min, not fixed, so
// null rejects the merge).
fn arrayMergePartFixedLen(ast: *const Ast, set_id: Ast.SetId) ?u8 {
    const set = &ast.constraint_sets.items[set_id];
    var typed = false;
    var len: ?u8 = null;
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| if (c.place == 0 and c.ty == .array) {
            typed = true;
        },
        .len_eq => |c| if (c.place == 0) {
            len = c.len;
        },
        else => {},
    };
    return if (typed) len else null;
}

// How one template segment part lowers to cursor-path steps.
const TemplatePart = union(enum) {
    seg: Ast.TemplateSeg,
    // A template sub-pattern: concatenation is associative, so its
    // segments splice inline into the enclosing segment list.
    splice: []const Ast.Segment,
    // Rejects the whole template.
    unsupported,
};

fn templatePart(self: GoalLowering, ast: *const Ast, part: Ast.Part) TemplatePart {
    return switch (part) {
        .placeholder, .bind => .{ .seg = .{ .solvable = .{ .raw = part } } },
        .read => .{ .seg = .{ .value = part } },
        .expr => |id| if (ast.constPatternNode(id))
            .{ .seg = .{ .constant = id } }
        else if (self.evaluableExpr(ast, id))
            .{ .seg = .{ .value = part } }
        else
            .unsupported,
        .sub => |set_id| self.templateSubPart(ast, set_id),
        // A global hole evaluates at match time (invoking a zero-arity
        // function) and compares like a bound read; a multi-arity
        // function global is rejected at emit.
        .global => .{ .seg = .{ .value = part } },
        .local => .unsupported,
    };
}

fn templateSubPart(self: GoalLowering, ast: *const Ast, set_id: Ast.SetId) TemplatePart {
    if (ast.templateSubTemplate(set_id)) |segments| return .{ .splice = segments };
    if (templateRangeLimits(ast, set_id)) |limits| {
        // A codepoint range compares one character in place; a
        // numeric range spans an unknown number of digits (and an
        // optional sign), so it casts the whole substring — the
        // solvable's byte range — to a number before the range test.
        return .{ .seg = if (templateRangeNumeric(ast, limits))
            .{ .solvable = .{ .range_cast = limits } }
        else
            .{ .char_range = limits } };
    }
    if (templateMergeSolvable(ast, set_id)) |step| return .{ .seg = .{ .solvable = .{ .merge_cast = .{ .set = set_id, .step = step } } } };
    if (templateCastSupported(ast, set_id)) return .{ .seg = .{ .solvable = .{ .structural = set_id } } };
    if (self.templateRepeatSolvable(ast, set_id)) return .{ .seg = .{ .solvable = .{ .repeat = set_id } } };
    // String-typed and untyped merges are not supported.
    return .unsupported;
}

// Append the cursor-path segments of a template's segment list to
// segs, splicing sub-templates inline. False rejects the template.
fn appendTemplateSegs(
    self: GoalLowering,
    allocator: Allocator,
    ast: *const Ast,
    segments: []const Ast.Segment,
    segs: *ArrayList(Ast.TemplateSeg),
) error{OutOfMemory}!bool {
    for (segments) |segment| switch (segment) {
        .literal => |s| try segs.append(allocator, .{ .literal = s }),
        .part => |part| switch (self.templatePart(ast, part)) {
            .seg => |seg| try segs.append(allocator, seg),
            .splice => |sub_segments| if (!try self.appendTemplateSegs(allocator, ast, sub_segments, segs)) return false,
            .unsupported => return false,
        },
    };
    return true;
}

fn templateSolvableCount(segs: []const Ast.TemplateSeg) u32 {
    var count: u32 = 0;
    for (segs) |seg| {
        if (seg == .solvable) count += 1;
    }
    return count;
}

// Whether a template solvable sub-pattern is a number or boolean merge
// castable to inline steps — a single solve_merge on place 0 accepted
// by the merge-step classifier. Structural and untyped merges are null.
fn templateMergeSolvable(ast: *const Ast, set_id: Ast.SetId) ?Ast.MergeStep {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return null;
    if (set.constraints.items.len != 1) return null;
    switch (set.constraints.items[0].kind) {
        .solve_merge => |c| {
            if (classifyNumMergeStep(ast, c.ty, c.parts.items)) |step| return .{ .number = step };
            if (classifyBoolMergeStep(ast, c.ty, c.parts.items)) |step| return .{ .boolean = step };
            return null;
        },
        else => return null,
    }
}

// Whether a template solvable sub-pattern is a repeat that steps. A
// repeat segment's span stays a string, so the residual span — the
// whole value for a lone segment, or the gap between the fixed cursors —
// is matched against the repeat's steps in a child window, no JSON cast.
// Any repeat that steps on its own qualifies; a string-incompatible
// repeat ([1] * N) fails at runtime.
fn templateRepeatSolvable(self: GoalLowering, ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return false;
    return switch (set.constraints.items[0].kind) {
        .solve_repeat => |c| self.repeatLowering(ast, c.pattern, c.count_factors.items, c.solvable_index) != null,
        else => false,
    };
}

// Whether a template solvable sub-pattern is a structural array/object
// cast lowerable to inline steps: the byte range parses as JSON by the
// pattern's root type — an is_type array/object on place 0, or a
// container-typed solve_merge, which fixes the root type the same way.
// The parsed container feeds a child window as its scrutinee, so the
// recursion is exactly a root arm's, and the child window rejects an
// unsupported interior. Untyped merges (a runtime string-vs-JSON cast
// decision) and repeats are not casts.
fn templateCastSupported(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| if (c.place == 0 and (c.ty == .array or c.ty == .object)) return true,
        .solve_merge => |c| if (c.place == 0 and (c.ty == .array or c.ty == .object)) return true,
        else => {},
    };
    return false;
}

// The lower/upper bounds of a template character-range sub-pattern —
// exactly one place constrained by one in_range with step-encodable
// bounds — or null when the sub-pattern isn't a plain range.
fn templateRangeLimits(ast: *const Ast, set_id: Ast.SetId) ?Ast.RangeLimits {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return null;
    if (set.constraints.items.len != 1) return null;
    switch (set.constraints.items[0].kind) {
        .in_range => |c| {
            if (c.place != 0 or !rangeLimitsSupported(c.lower, c.upper)) return null;
            return .{ .lower = c.lower, .upper = c.upper };
        },
        else => return null,
    }
}

// Whether a template range sub-pattern is a numeric range (integer
// bounds) rather than a codepoint range (character bounds). A template
// hole is always a substring, so a numeric range casts its decoded
// codepoint to a number before the range test; a codepoint range
// compares the character directly. Detected from a numeric literal
// bound; a range with only runtime-valued bounds defaults to codepoint.
fn templateRangeNumeric(ast: *const Ast, limits: Ast.RangeLimits) bool {
    return limitNumericLiteral(ast, limits.lower) or limitNumericLiteral(ast, limits.upper);
}

fn limitNumericLiteral(ast: *const Ast, limit: Ast.Limit) bool {
    const id = switch (limit) {
        .expr => |id| id,
        else => return false,
    };
    return switch (ast.goals.items[id].node) {
        .number_float, .number_string => true,
        .neg => |inner| limitNumericLiteral(ast, .{ .expr = inner }),
        else => false,
    };
}

// Whether a template destructure lowers to inline steps, and by which
// strategy. Null rejects the template.
fn templateLowering(self: GoalLowering, allocator: Allocator, ast: *const Ast, segments: []const Ast.Segment) error{OutOfMemory}!?Ast.TemplateLowering {
    // Path A: the static layout — only literals plus exactly one
    // bind/placeholder, within the 255-byte literal cap.
    var specials: u32 = 0;
    var literal_bytes: usize = 0;
    var only_static = true;
    for (segments) |segment| switch (segment) {
        .literal => |s| literal_bytes += s.len,
        .part => |part| switch (part) {
            .bind, .placeholder => specials += 1,
            else => only_static = false,
        },
    };
    if (only_static and specials == 1 and literal_bytes <= 255) return .static;

    // Path B: every segment (through spliced sub-templates) must be a
    // fixed step or the single solvable.
    var segs = ArrayList(Ast.TemplateSeg).empty;
    if (!try self.appendTemplateSegs(allocator, ast, segments, &segs)) return null;
    if (templateSolvableCount(segs.items) > 1) return null;
    return .{ .cursor = segs.items };
}

// Whether an eval_eq expression lowers to inline steps without risking
// a runtime panic. writeGoal compiles a call with the value path's
// guards, which omit the function-ness assert for a value-cased local
// callee; calling a non-function there panics in callFunction. Reject
// any expression that calls such a callee, or that has a shape the
// step path does not lower.
fn evaluableExpr(self: GoalLowering, ast: *const Ast, id: Ast.NodeId) bool {
    return switch (ast.goals.items[id].node) {
        .true, .false, .null, .string, .number_string, .number_float, .ident => true,
        .neg => |inner| self.evaluableExpr(ast, inner),
        .to_string => |inner| self.evaluableExpr(ast, inner),
        .merge => |m| self.evaluableExpr(ast, m.left) and self.evaluableExpr(ast, m.right),
        .mult => |m| self.evaluableExpr(ast, m.left) and self.evaluableExpr(ast, m.right),
        .array => |elems| {
            for (elems.items) |elem| if (!self.evaluableExpr(ast, elem)) return false;
            return true;
        },
        .object => |pairs| {
            for (pairs.items) |pair| {
                if (!self.evaluableExpr(ast, pair.key)) return false;
                if (!self.evaluableExpr(ast, pair.value)) return false;
            }
            return true;
        },
        .call => |call| {
            const callee = ast.goals.items[call.callee].node;
            if (callee != .ident) return false;
            if (callee.ident.resolution == .local and self.frontend.nameIsValueCase(callee.ident.name)) return false;
            for (call.args) |arg| if (!self.evaluableExpr(ast, arg)) return false;
            return true;
        },
        .alt, .seq, .match, .lambda, .repeat, .range => false,
    };
}
