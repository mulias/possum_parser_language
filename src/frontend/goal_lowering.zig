// Choose match-step strategies for bound, checked goal constraints. The compiler
// consumes the recorded strategies during emission.
const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const Ast = @import("goal_ast.zig");
const Frontend = @import("../frontend.zig");

frontend: *const Frontend,

const GoalLowering = @This();

/// Choose lowering strategies for all match arms and constraint sets. allocator
/// must live as long as the AST.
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

fn lowerConstraints(self: GoalLowering, allocator: Allocator, ast: *const Ast, constraints: []Ast.Constraint) error{OutOfMemory}!void {
    for (constraints) |*constraint| constraint.lowering = try self.constraintLowering(allocator, ast, constraint.*);
}

fn constraintLowering(self: GoalLowering, allocator: Allocator, ast: *const Ast, constraint: Ast.Constraint) error{OutOfMemory}!Ast.Lowering {
    return switch (constraint.kind) {
        .is_type => .step,
        .len_eq, .len_min, .keys_exact, .keys_min => .step,
        .has_key, .str_prefix, .str_suffix, .bind, .eq_slot, .eq_global => .step,
        .eq_const => .step,
        .eval_eq => .step,
        .in_range => |c| if (rangeLimitsSupported(c.lower, c.upper)) .step else .unsupported,
        .negated => |c| if (c.part != .local) .step else .unsupported,
        .match_template => |c| if (try self.templateLowering(allocator, ast, c.segments.items)) |template| .{ .template = template } else .unsupported,
        .search_key => |c| if (searchKeySupported(ast, c.key)) .{ .search = searchKeyMode(ast, c.key, c.value_first) } else .unsupported,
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
        .number => if (try classifyNumMergeStep(allocator, ast, ty, parts)) |step| .{ .number = step } else self.knownMergeLowering(ast, parts, solvable_index),
        .boolean => if (classifyBoolMergeStep(ast, ty, parts)) |step| .{ .boolean = step } else self.knownMergeLowering(ast, parts, solvable_index),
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

// Choose an object-repeat claim strategy. Exact repeats derive their count from
// member coverage; repeats followed by a rest require a known count product.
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

// Choose a repeat strategy from its pattern and count factors, or return null
// when unsupported. Known patterns derive a count; known counts solve a chunk;
// an unbound pattern and count greedily take the whole value with count 1.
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

// Return a fixed array chunk's length, or null for unsupported shapes. Nested
// arrays and constant-key objects may contain leaf tests and binds; projections
// must have fixed lengths.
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
        // Repeated binds compare against the first chunk. Range-bound bindings
        // are not checked for equality across chunks.
        .keys_exact, .has_key, .bind, .eq_slot, .eq_const, .eq_global, .str_prefix, .str_suffix, .in_range => {},
        else => return null,
    };
    if (!root_array or len == null) return null;

    for (set.places.items) |def| switch (def) {
        .scrutinee, .elem, .key => {},
        else => return null,
    };
    return len;
}

// Return an all-placeholder object chunk's member count, or null. Such chunks
// need only a divisibility check, without per-member matching.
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

// Return a supported constrained object chunk's pair count, or null. Pairs claim
// disjoint members; group 0 binds and subsequent groups compare. Constant-key
// values support only leaf constraints.
fn repeatObjectSearchLen(ast: *const Ast, set_id: Ast.SetId) ?u8 {
    const set = &ast.constraint_sets.items[set_id];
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
            // Only placeholders and single binders select fresh keys in this shape.
            if (key_set.constraints.items.len > 0) {
                if (key_set.constraints.items.len != 1) return null;
                if (key_set.constraints.items[0].kind != .bind) return null;
                if (key_set.constraints.items[0].kind.bind.maybe_bound) return null;
            }
        },
        .bind, .eq_const, .eq_slot, .eq_global => {},
        .in_range => |c| if (!rangeLimitsSupported(c.lower, c.upper)) return null,
        else => return null,
    };
    if (!root_object or len == null) return null;
    return len;
}

// Whether an array chunk needs per-element matching beyond type and length checks.
fn repeatChunkNeedsLoop(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    for (set.constraints.items) |constraint| {
        if (Ast.constraintPrimaryPlace(constraint.kind)) |place| {
            if (place != 0) return true;
        }
    }
    return false;
}

// Return a single root range constraint with open, bound-read, or constant bounds.
// Return null for unsupported shapes.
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

// Choose count steps, or return null. Products divide the derived count by
// evaluable factors, leaving a residual for the sole unbound factor.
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

// Whether a count set has only supported single-place leaf constraints.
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

// Whether the count is one unbound binder or placeholder, allowing a greedy
// bare pattern to use the repeat identity.
fn repeatCountBareUnbound(factors: []const Ast.Part) bool {
    return factors.len == 1 and switch (factors[0]) {
        .bind, .placeholder => true,
        else => false,
    };
}

// Whether a search key is a supported leaf or computed sub-pattern. Literal
// keys use has_key constraints instead. A key an empty repeat may have left
// unbound would need a probe or a scan chosen at run time.
fn searchKeySupported(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1 or set.constraints.items.len != 1) return true;
    return switch (set.constraints.items[0].kind) {
        .eq_const => false,
        .bind => |c| !c.maybe_bound,
        else => true,
    };
}

// Probe a known key; otherwise scan, binding, matching, or ignoring the candidate key.
// A key that reads its value's bind is matched against each candidate.
fn searchKeyMode(ast: *const Ast, set_id: Ast.SetId, value_first: bool) Ast.SearchKey {
    if (value_first) return .scan_match;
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

// Choose numeric residual steps with one leftover. Other parts are folded
// constants or signed terms evaluated at match time, in source order. Multiple
// unknowns are unsupported.
fn classifyNumMergeStep(
    allocator: Allocator,
    ast: *const Ast,
    ty: ?Ast.ValueType,
    parts: []const Ast.Part,
) error{OutOfMemory}!?Ast.NumMergeStep {
    if ((ty orelse return null) != .number) return null;
    var found: ?Ast.NumMergeStep = null;
    var terms = ArrayList(Ast.NumMergeStep.Term).empty;
    // A read leftover displaced by an unknown becomes a term at its source position.
    var read_leftover: ?Ast.NumMergeStep.Term = null;
    var read_term_index: usize = 0;
    for (parts, 0..) |part, i| {
        // A structural leftover receives the residual in a child window and must
        // be the only unbound part.
        if (part == .sub) structural: {
            const set = &ast.constraint_sets.items[part.sub];
            if (set.constraints.items.len == 1 and set.constraints.items[0].kind == .negated) break :structural;
            if (found) |f| {
                if (f.leftover != .read) return null;
                try terms.insert(allocator, read_term_index, read_leftover.?);
            }
            found = .{ .part_index = i, .negate = false, .leftover = .{ .sub = part.sub }, .terms = &.{} };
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
            .bind, .placeholder => {
                if (found) |f| {
                    // An unbound part takes precedence over a read as the leftover.
                    if (f.leftover != .read) return null;
                    try terms.insert(allocator, read_term_index, read_leftover.?);
                }
                found = .{ .part_index = i, .negate = negate, .leftover = switch (inner) {
                    .bind => |l| .{ .bind = l.slot },
                    .placeholder => .placeholder,
                    else => unreachable,
                }, .terms = &.{} };
            },
            .read => |l| {
                if (found == null) {
                    found = .{ .part_index = i, .negate = negate, .leftover = .{ .read = l.slot }, .terms = &.{} };
                    read_leftover = .{ .part = inner, .negate = negate };
                    read_term_index = terms.items.len;
                } else {
                    try terms.append(allocator, .{ .part = inner, .negate = negate });
                }
            },
            .expr => |node| if (negate or !ast.constNumberNode(node)) {
                try terms.append(allocator, signedTerm(ast, node, negate));
            },
            .global => try terms.append(allocator, .{ .part = inner, .negate = negate }),
            else => return null,
        }
    }
    var step = found orelse return null;
    step.terms = terms.items;
    return step;
}

// Move negations around an evaluated part into the term's sign, so a non-number
// fails the match instead of raising in NegateNumber.
fn signedTerm(ast: *const Ast, id: Ast.NodeId, negate: bool) Ast.NumMergeStep.Term {
    var node = id;
    var sign = negate;
    while (ast.goals.items[node].node == .neg) {
        node = ast.goals.items[node].node.neg;
        sign = !sign;
    }
    return .{ .part = .{ .expr = node }, .negate = sign };
}

// Whether an untyped or string merge can evaluate its known parts and match
// the residual at runtime. Supports at most one bind/read/placeholder leftover;
// structural leftovers need another strategy.
fn mergeEvalSupported(self: GoalLowering, ast: *const Ast, ty: ?Ast.ValueType, parts: []const Ast.Part, solvable_index: ?u32) bool {
    if (ty != null and ty != .string) return false;
    if (parts.len < 2) return false;
    const si = solvable_index orelse {
        // Typed merges without a solvable part take their type's lowering.
        if (ty != null) return false;
        for (parts) |part| {
            if (!self.evaluableMergePart(ast, part)) return false;
        }
        return true;
    };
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

// A number or boolean merge with every part known evaluates the merge and
// compares it with the scrutinee.
fn knownMergeLowering(self: GoalLowering, ast: *const Ast, parts: []const Ast.Part, solvable_index: ?u32) ?Ast.MergeLowering {
    if (solvable_index != null) return null;
    for (parts) |part| {
        if (!self.evaluableMergePart(ast, part)) return null;
    }
    return .eval;
}

// Choose string cursor steps for literals, character ranges, and nested templates.
// Evaluated merge parts use runtime residuals because template steps stringify
// non-string values, which string merges must reject.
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

// Choose object-merge claim steps for structural groups, known-count repeats, and
// runtime objects, with an optional bind or placeholder taking the unclaimed rest.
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
                    .empty_unbound = r.empty_unbound,
                } };
            } else if (repeatObjectSearchLen(ast, set_id) != null) .group else return null,
            else => return null,
        };
    }
    return roles;
}

// Return an object-repeat merge part, or null. Its count must be known because
// the merge rest already consumes the unknown member surplus.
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

// Whether a part can be evaluated for a merge. Non-zero-arity function globals
// are rejected during emission.
fn evaluableMergePart(self: GoalLowering, ast: *const Ast, part: Ast.Part) bool {
    return switch (part) {
        .read, .global => true,
        .expr => |id| self.evaluableExpr(ast, id),
        else => false,
    };
}

// Choose a boolean residual for one bind/read/placeholder and literal boolean
// parts. The residual is scrutinee AND NOT the literals' OR.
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

// Choose array cursor steps for runtime values and fixed structural chunks,
// with one optional bind or placeholder taking the residual span.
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

// Return a structural array part's fixed element count, or null if it has a rest.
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

// A lowered template segment, a nested template to splice, or an unsupported shape.
const TemplatePart = union(enum) {
    seg: Ast.TemplateSeg,
    splice: []const Ast.Segment,
    unsupported,
};

fn templatePart(self: GoalLowering, allocator: Allocator, ast: *const Ast, part: Ast.Part) error{OutOfMemory}!TemplatePart {
    return switch (part) {
        .placeholder, .bind => .{ .seg = .{ .solvable = .{ .raw = part } } },
        .read => .{ .seg = .{ .value = part } },
        .expr => |id| if (ast.constPatternNode(id))
            .{ .seg = .{ .constant = id } }
        else if (self.evaluableExpr(ast, id))
            .{ .seg = .{ .value = part } }
        else
            .unsupported,
        .sub => |set_id| try self.templateSubPart(allocator, ast, set_id),
        .global => .{ .seg = .{ .value = part } },
        .local => .unsupported,
    };
}

fn templateSubPart(self: GoalLowering, allocator: Allocator, ast: *const Ast, set_id: Ast.SetId) error{OutOfMemory}!TemplatePart {
    if (ast.templateSubTemplate(set_id)) |segments| return .{ .splice = segments };
    if (templateRangeLimits(ast, set_id)) |limits| {
        // Numeric ranges cast a whole substring; character ranges consume one codepoint.
        return .{ .seg = if (templateRangeNumeric(ast, limits))
            .{ .solvable = .{ .range_cast = limits } }
        else
            .{ .char_range = limits } };
    }
    if (try templateMergeSolvable(allocator, ast, set_id)) |step| return .{ .seg = .{ .solvable = .{ .merge_cast = .{ .set = set_id, .step = step } } } };
    if (templateCastSupported(ast, set_id)) return .{ .seg = .{ .solvable = .{ .structural = set_id } } };
    if (self.templateRepeatSolvable(ast, set_id)) return .{ .seg = .{ .solvable = .{ .repeat = set_id } } };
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
        .part => |part| switch (try self.templatePart(allocator, ast, part)) {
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

// Return a numeric or boolean template merge strategy, or null for unsupported types.
fn templateMergeSolvable(allocator: Allocator, ast: *const Ast, set_id: Ast.SetId) error{OutOfMemory}!?Ast.MergeStep {
    const set = &ast.constraint_sets.items[set_id];
    if (set.places.items.len != 1) return null;
    if (set.constraints.items.len != 1) return null;
    switch (set.constraints.items[0].kind) {
        .solve_merge => |c| {
            if (try classifyNumMergeStep(allocator, ast, c.ty, c.parts.items)) |step| return .{ .number = step };
            if (classifyBoolMergeStep(ast, c.ty, c.parts.items)) |step| return .{ .boolean = step };
            return null;
        },
        else => return null,
    }
}

// Whether a template repeat can match its raw substring in a child window.
// A supported repeat incompatible with strings still fails at runtime.
fn templateRepeatSolvable(self: GoalLowering, ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return false;
    return switch (set.constraints.items[0].kind) {
        .solve_repeat => |c| self.repeatLowering(ast, c.pattern, c.count_factors.items, c.solvable_index) != null,
        else => false,
    };
}

// Whether a template can parse JSON into an array/object and match it in a child
// window. The root type must be structural or a container-typed merge.
fn templateCastSupported(ast: *const Ast, set_id: Ast.SetId) bool {
    const set = &ast.constraint_sets.items[set_id];
    for (set.constraints.items) |constraint| switch (constraint.kind) {
        .is_type => |c| if (c.place == 0 and (c.ty == .array or c.ty == .object)) return true,
        .solve_merge => |c| if (c.place == 0 and (c.ty == .array or c.ty == .object)) return true,
        else => {},
    };
    return false;
}

// Return a single root range's step-encodable bounds, or null.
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

// Whether a template range has a numeric literal bound and needs numeric casting.
// Ranges with only runtime bounds default to character comparison.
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

// Choose static prefix/suffix steps when literals fit in a byte and surround
// one bind/placeholder; otherwise choose cursor steps. Return null if unsupported.
fn templateLowering(self: GoalLowering, allocator: Allocator, ast: *const Ast, segments: []const Ast.Segment) error{OutOfMemory}!?Ast.TemplateLowering {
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

    var segs = ArrayList(Ast.TemplateSeg).empty;
    if (!try self.appendTemplateSegs(allocator, ast, segments, &segs)) return null;
    if (templateSolvableCount(segs.items) > 1) return null;
    return .{ .cursor = segs.items };
}

// Whether an expression can be safely evaluated by match steps. Reject unsupported
// shapes and calls through value-named locals, whose emitted calls omit runtime
// function checks.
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
        .seq => |seq| {
            for (seq.goals.items) |goal| if (!self.evaluableExpr(ast, goal)) return false;
            return true;
        },
        .alt => |arms| {
            for (arms.items) |arm| {
                if (arm.guard) |guard| if (!self.evaluableExpr(ast, guard)) return false;
                if (arm.body) |body| if (!self.evaluableExpr(ast, body)) return false;
            }
            return true;
        },
        .match, .lambda, .repeat, .range => false,
    };
}
