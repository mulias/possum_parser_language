const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const Frontend = @import("../frontend.zig");
const Ast = @import("goal_ast.zig");
const Module = @import("../runtime.zig").Module;
const Region = @import("../region.zig").Region;
const Strings = @import("string_table.zig").FrontendStringTable;
const Paths = @import("path_table.zig").PathTable;

/// A local's boundness across incoming control paths: none, all, or some.
/// maybe holds only inside one pattern: a repeat that matched no chunk left the
/// local unbound on some run-time paths.
pub const State = enum { unbound, bound, split, maybe };

/// A local's binding state. stale marks an out-of-scope value still held in the
/// frame after a failed alternative or previous loop iteration; ignored when bound.
pub const Slot = struct {
    state: State = .unbound,
    stale: bool = false,
};

pub const Env = struct {
    slots: [max_locals]Slot = @splat(.{}),
};

pub const max_locals = 256;
pub const SlotSet = std.bit_set.StaticBitSet(max_locals);

pub const Diagnostic = struct {
    module_id: Module.Id,
    region: Region,
    name: ?Strings.Id,
    kind: Kind,

    pub const Kind = enum {
        unbound,
        out_of_scope,
        split,
        extra_unbound_part,
        unbound_function_var,
        cycle,
    };
};

/// Mark slots changed by after relative to base as stale in target: their values
/// may remain in the frame after their bindings leave scope.
pub fn markStaleBinds(target: *Env, base: *const Env, after: *const Env) void {
    for (&target.slots, base.slots, after.slots) |*t, b, a| {
        if (a.stale or (b.state == .unbound and a.state != .unbound)) {
            t.stale = true;
        }
    }
}

pub fn joinEnv(a: *const Env, b: *const Env) Env {
    var out = Env{};
    for (&out.slots, a.slots, b.slots) |*o, x, y| {
        if (x.state == .bound and y.state == .bound) {
            o.* = .{ .state = .bound, .stale = false };
        } else if (x.state == .unbound and y.state == .unbound) {
            o.* = .{ .state = .unbound, .stale = x.stale or y.stale };
        } else {
            o.* = .{ .state = .split, .stale = x.stale or y.stale };
        }
    }
    return out;
}

/// Classify goal identifiers and pattern occurrences as bindings, reads, or globals.
/// Schedule constraints by readiness, enforcing at most one unbound composite part.
/// Clear caps with unbound reads and compute lambda captures at their creation sites.
/// Lambda captures propagate through every intervening lexical scope.
pub fn analyzeModule(
    frontend: *Frontend,
    module_id: Module.Id,
    ast: *Ast,
    diagnostics: *ArrayList(Diagnostic),
) Allocator.Error!void {
    var analyzer = Analyzer{
        .frontend = frontend,
        .module_id = module_id,
        .ast = ast,
        .allocator = frontend.arena.allocator(),
        .diagnostics = diagnostics,
    };

    for (ast.declarations.items) |decl| {
        const node = frontend.findNode(module_id, decl.name).?;
        try analyzer.analyzeFunction(node, decl.body, decl.params.items.len, decl.region);
    }
    if (ast.main) |main_id| {
        const node = frontend.findNode(module_id, ast.main_name.?).?;
        const region = ast.goals.items[main_id].region;
        try analyzer.analyzeFunction(node, main_id, 0, region);
    }
}

const Analyzer = struct {
    frontend: *Frontend,
    module_id: Module.Id,
    ast: *Ast,
    allocator: Allocator,
    diagnostics: *ArrayList(Diagnostic),
    scopes: ArrayList(Scope) = .empty,

    // A lexical frame whose environment is frozen at the child lambda's creation site.
    const Scope = struct {
        node: *Frontend.DependencyGraphNode,
        env: *Env,
        lambda: ?*Ast.Lambda,
        region: Region,
    };

    fn analyzeFunction(
        self: *Analyzer,
        node: *Frontend.DependencyGraphNode,
        body: Ast.NodeId,
        arity: usize,
        region: Region,
    ) Allocator.Error!void {
        var env = Env{};
        for (0..arity) |slot| env.slots[slot].state = .bound;

        try self.scopes.append(self.allocator, .{
            .node = node,
            .env = &env,
            .lambda = null,
            .region = region,
        });
        defer _ = self.scopes.pop();

        try self.analyzeGoal(&env, body);
    }

    fn currentScope(self: *Analyzer) *Scope {
        return &self.scopes.items[self.scopes.items.len - 1];
    }

    fn diagnose(self: *Analyzer, region: Region, name: ?Strings.Id, kind: Diagnostic.Kind) !void {
        try self.diagnostics.append(self.allocator, .{
            .module_id = self.module_id,
            .region = region,
            .name = name,
            .kind = kind,
        });
    }

    fn isPlaceholder(self: *Analyzer, name: Paths.Id) bool {
        return std.mem.eql(u8, self.frontend.pathString(name), "_");
    }

    fn localSlot(node: *const Frontend.DependencyGraphNode, segment: Strings.Id) ?u8 {
        for (node.locals(), 0..) |local, i| {
            if (local == segment) return @intCast(i);
        }
        return null;
    }

    // Whether a pattern name resolves to a global, which takes precedence over locals.
    fn patternGlobal(self: *Analyzer, name: Paths.Id) bool {
        return self.currentScope().node.dependencyNamed(name) != null;
    }

    // Look up a pattern local without recording captures.
    fn patternSlot(self: *Analyzer, name: Paths.Id) ?u8 {
        if (self.isPlaceholder(name)) return null;
        if (self.patternGlobal(name)) return null;
        const segment = self.frontend.paths.single(name) orelse return null;
        return localSlot(self.currentScope().node, segment);
    }

    // Resolve a local, recording and binding captures through each intervening lambda.
    fn resolveLocal(self: *Analyzer, env: *Env, segment: Strings.Id) !?u8 {
        const slot = localSlot(self.currentScope().node, segment) orelse return null;
        if (self.captureOwner(segment)) |owner| {
            try self.recordCapture(env, owner, segment);
        }
        return slot;
    }

    // Return the outermost enclosing owner of a name, or null for a current-frame local.
    // Enclosing names cannot be shadowed by lambdas.
    fn captureOwner(self: *Analyzer, segment: Strings.Id) ?usize {
        const last = self.scopes.items.len - 1;
        for (self.scopes.items[0..last], 0..) |scope, i| {
            if (localSlot(scope.node, segment) != null) return i;
        }
        return null;
    }

    fn recordCapture(self: *Analyzer, env: *Env, owner: usize, segment: Strings.Id) !void {
        const scopes = self.scopes.items;
        var i = owner + 1;
        while (i < scopes.len) : (i += 1) {
            const scope = scopes[i];
            const lambda = scope.lambda.?;

            var recorded = false;
            for (lambda.captures.items) |existing| {
                if (existing == segment) {
                    recorded = true;
                    break;
                }
            }
            if (!recorded) {
                try lambda.captures.append(self.allocator, segment);
                if (i == owner + 1) {
                    // The chain's outermost lambda reads the owner's
                    // frame at creation; unbound there is the error.
                    const owner_slot = localSlot(scopes[owner].node, segment).?;
                    try self.readLocal(scopes[owner].env, owner_slot, segment, scope.region);
                }
            }

            const slot = localSlot(scope.node, segment).?;
            const scope_env = if (i == scopes.len - 1) env else scope.env;
            scope_env.slots[slot] = .{ .state = .bound, .stale = false };
        }
    }

    fn readLocal(self: *Analyzer, env: *Env, slot: u8, name: Strings.Id, region: Region) !void {
        switch (env.slots[slot].state) {
            .bound => {},
            .unbound => try self.diagnose(
                region,
                name,
                if (env.slots[slot].stale) .out_of_scope else .unbound,
            ),
            .split => try self.diagnose(region, name, .split),
            .maybe => @panic("Internal Error: maybe-bound local outside its pattern"),
        }
    }

    // Eval position: a bare ident is a local read when the current frame
    // holds the segment, a global reference otherwise.
    fn readIdent(self: *Analyzer, env: *Env, ident: *Ast.Ident, region: Region) !void {
        if (self.isPlaceholder(ident.name)) {
            ident.resolution = .placeholder;
            return;
        }
        const segment = self.frontend.paths.single(ident.name) orelse {
            ident.resolution = .global;
            return;
        };
        if (try self.resolveLocal(env, segment)) |slot| {
            try self.readLocal(env, slot, segment, region);
            ident.resolution = .{ .local = slot };
        } else {
            ident.resolution = .global;
        }
    }

    fn analyzeGoal(self: *Analyzer, env: *Env, id: Ast.NodeId) Allocator.Error!void {
        const rnode = &self.ast.goals.items[id];
        switch (rnode.node) {
            .true, .false, .null, .string, .number_string, .number_float => {},
            .ident => |*ident| try self.readIdent(env, ident, rnode.region),
            .call => |call| {
                try self.analyzeGoal(env, call.callee);
                for (call.args) |arg| try self.analyzeOperand(env, arg);
            },
            .lambda => |*lambda| try self.analyzeLambda(env, lambda, rnode.region),
            .seq => |seq| for (seq.goals.items) |goal| try self.analyzeGoal(env, goal),
            .merge => |merge| {
                try self.analyzeGoal(env, merge.left);
                try self.analyzeGoal(env, merge.right);
            },
            .mult => |mult| {
                try self.analyzeGoal(env, mult.left);
                try self.analyzeGoal(env, mult.right);
            },
            .neg, .to_string => |inner| try self.analyzeGoal(env, inner),
            .range => |range| {
                if (range.lower) |lower| try self.analyzeOperand(env, lower);
                if (range.upper) |upper| try self.analyzeOperand(env, upper);
            },
            .array => |elems| for (elems.items) |elem| try self.analyzeGoal(env, elem),
            .object => |pairs| for (pairs.items) |pair| {
                try self.analyzeGoal(env, pair.key);
                try self.analyzeGoal(env, pair.value);
            },
            .alt => |arms| try self.analyzeAlt(env, arms.items),
            .match => |*match| try self.analyzeMatch(env, match),
            .repeat => |*repeat| try self.analyzeRepeat(env, repeat),
        }
    }

    // Evaluation continues past a failed call argument or range bound, so its
    // bindings stay inside it.
    fn analyzeOperand(self: *Analyzer, env: *Env, id: Ast.NodeId) Allocator.Error!void {
        if (!self.ast.containsBind(id)) return self.analyzeGoal(env, id);
        var operand_env = env.*;
        try self.analyzeGoal(&operand_env, id);
        const before = env.*;
        markStaleBinds(env, &before, &operand_env);
    }

    fn analyzeLambda(self: *Analyzer, env: *Env, lambda: *Ast.Lambda, region: Region) !void {
        const node = self.frontend.findNode(self.module_id, lambda.name).?;
        self.currentScope().env = env;

        var lambda_env = Env{};
        try self.scopes.append(self.allocator, .{
            .node = node,
            .env = &lambda_env,
            .lambda = lambda,
            .region = region,
        });
        defer _ = self.scopes.pop();

        try self.analyzeGoal(&lambda_env, lambda.body);
    }

    // Analyze committed choice. Failed guards leave bindings out of scope for later
    // arms; body bindings never leak to those arms. Join all arm exit environments.
    fn analyzeAlt(self: *Analyzer, env: *Env, arms: []const Ast.AltArm) !void {
        var acc = env.*;
        var joined: ?Env = null;
        for (arms) |arm| {
            var arm_env = acc;
            if (arm.guard) |guard| {
                try self.analyzeGoal(&arm_env, guard);
                const pre = acc;
                markStaleBinds(&acc, &pre, &arm_env);
            }
            if (arm.body) |body| try self.analyzeGoal(&arm_env, body);
            joined = if (joined) |prev| joinEnv(&prev, &arm_env) else arm_env;
        }
        if (joined) |result| env.* = result;
    }

    fn analyzeMatch(self: *Analyzer, env: *Env, match: *Ast.Match) !void {
        try self.analyzeGoal(env, match.scrutinee);

        var acc = env.*;
        var joined: ?Env = null;
        for (match.arms.items) |*arm| {
            var arm_env = acc;
            arm.null_after = try self.destructure(&arm_env, arm.constraints.items);
            const pre = acc;
            markStaleBinds(&acc, &pre, &arm_env);
            joined = if (joined) |prev| joinEnv(&prev, &arm_env) else arm_env;
        }
        if (joined) |result| env.* = result;
    }

    // Analyze a repeat with fresh per-iteration bindings, which remain out of scope
    // after the loop. Check the cap before binding the count.
    fn analyzeRepeat(self: *Analyzer, env: *Env, repeat: *Ast.Repeat) !void {
        var binds = SlotSet.initEmpty();
        self.collectGoalBinds(repeat.body, &binds);

        var body_env = env.*;
        staleUnbound(&body_env, &binds);
        try self.analyzeGoal(&body_env, repeat.body);

        var out = env.*;
        staleUnbound(&out, &binds);

        try self.classifyCap(&out, &repeat.cap);
        if (repeat.count_test) |set_id| {
            // A count pattern holds no repeat chunk.
            const unresolved = try self.destructure(&out, self.ast.constraint_sets.items[set_id].constraints.items);
            std.debug.assert(unresolved.len == 0);
        }
        env.* = out;
    }

    fn staleUnbound(env: *Env, binds: *const SlotSet) void {
        var iter = binds.iterator(.{});
        while (iter.next()) |slot| {
            if (env.slots[slot].state == .unbound) {
                env.slots[slot].stale = true;
            }
        }
    }

    // A repeat cap survives only when every read is bound at the loop:
    // an unbound cap clears, and the count test binds instead.
    fn classifyCap(self: *Analyzer, env: *Env, cap: *Ast.Limit) !void {
        switch (cap.*) {
            .none, .bind, .read, .global, .solve => {},
            .local => |name| {
                if (self.patternGlobal(name)) {
                    cap.* = .{ .global = name };
                    return;
                }
                const segment = self.frontend.paths.single(name) orelse {
                    cap.* = .{ .global = name };
                    return;
                };
                const slot = (try self.resolveLocal(env, segment)) orelse {
                    cap.* = .{ .global = name };
                    return;
                };
                cap.* = if (env.slots[slot].state == .bound)
                    .{ .read = .{ .slot = slot, .name = name } }
                else
                    .none;
            },
            .expr => |expr| if (!(try self.capExprBound(env, expr))) {
                cap.* = .none;
            },
        }
    }

    // Resolve a cap expression if all reads are bound. Unbound reads silently clear
    // the cap instead of producing a diagnostic.
    fn capExprBound(self: *Analyzer, env: *Env, id: Ast.NodeId) Allocator.Error!bool {
        const rnode = &self.ast.goals.items[id];
        switch (rnode.node) {
            .true, .false, .null, .string, .number_string, .number_float => return true,
            .ident => |*ident| {
                if (self.isPlaceholder(ident.name)) {
                    ident.resolution = .placeholder;
                    return false;
                }
                if (self.patternGlobal(ident.name)) {
                    ident.resolution = .global;
                    return true;
                }
                const segment = self.frontend.paths.single(ident.name) orelse {
                    ident.resolution = .global;
                    return true;
                };
                const slot = (try self.resolveLocal(env, segment)) orelse {
                    ident.resolution = .global;
                    return true;
                };
                ident.resolution = .{ .local = slot };
                return env.slots[slot].state == .bound;
            },
            .merge => |merge| {
                const left = try self.capExprBound(env, merge.left);
                const right = try self.capExprBound(env, merge.right);
                return left and right;
            },
            .mult => |mult| {
                const left = try self.capExprBound(env, mult.left);
                const right = try self.capExprBound(env, mult.right);
                return left and right;
            },
            .neg, .to_string => |inner| return self.capExprBound(env, inner),
            .call => |call| {
                var all = try self.capExprBound(env, call.callee);
                for (call.args) |arg| {
                    const arg_bound = try self.capExprBound(env, arg);
                    all = all and arg_bound;
                }
                return all;
            },
            else => return false,
        }
    }

    // A destructure site. After a successful match every local the
    // pattern references is bound; evaluated positions (call callees and
    // arguments) must be bound elsewhere. Returns the locals an empty
    // repeat may leave unbound, which become null once the pattern matched.
    fn destructure(self: *Analyzer, env: *Env, constraints: []Ast.Constraint) Allocator.Error![]const u8 {
        var bindable = SlotSet.initEmpty();
        self.collectBindable(constraints, &bindable);
        try self.scheduleConstraints(env, &bindable, constraints, null);

        var unresolved = ArrayList(u8).empty;
        for (&env.slots, 0..) |*slot, i| {
            if (slot.state != .maybe) continue;
            try unresolved.append(self.allocator, @intCast(i));
            slot.state = .bound;
        }
        return unresolved.items;
    }

    // Schedule the earliest ready constraint until no progress is possible. A ready
    // constraint solves at most one unknown and waits for pending producers of its
    // evaluated reads. A ready constraint holding a repeat chunk is picked after the
    // other ready ones while another pending constraint can bind one of the chunk's
    // unbound variables. On a stall, the earliest pending constraint is a cycle when it
    // has at most one unknown, since it waits on a read no runnable constraint binds;
    // otherwise classification reports its extra unknowns. It is classified either
    // way, and its unbound reads are not reported again. Producers are visible only
    // within this list. A nested list classifies within its outer constraint's site.
    fn scheduleConstraints(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        constraints: []Ast.Constraint,
        outer: ?Site,
    ) Allocator.Error!void {
        if (constraints.len <= 1) {
            for (constraints) |*constraint| try self.classifyScheduled(env, bindable, constraint, outer, false);
            return;
        }

        const n = constraints.len;
        const producers = try self.allocator.alloc(SlotSet, n);
        for (producers, 0..) |*set, i| {
            set.* = SlotSet.initEmpty();
            self.collectBindable(constraints[i .. i + 1], set);
        }
        const chunks = try self.allocator.alloc(SlotSet, n);
        for (chunks, 0..) |*set, i| {
            set.* = SlotSet.initEmpty();
            self.collectChunkBindable(constraints[i .. i + 1], set);
        }
        const scheduled = try self.allocator.alloc(bool, n);
        @memset(scheduled, false);
        const order = try self.allocator.alloc(u32, n);

        var count: usize = 0;
        while (count < n) : (count += 1) {
            var pick: ?usize = null;
            var waiting: ?usize = null;
            for (constraints, 0..) |constraint, i| {
                if (scheduled[i]) continue;
                if (!self.constraintReady(env, constraints, producers, scheduled, i, constraint)) continue;
                if (!mustWaitForBinders(env, producers, chunks[i], scheduled, i)) {
                    pick = i;
                    break;
                }
                if (waiting == null) waiting = i;
            }
            const index = pick orelse waiting orelse stalled: {
                const earliest = std.mem.indexOfScalar(bool, scheduled, false).?;
                if (self.countSolvableParts(env, constraints[earliest]) <= 1) {
                    try self.diagnose(constraints[earliest].region, null, .cycle);
                }
                break :stalled earliest;
            };
            scheduled[index] = true;
            order[count] = @intCast(index);
            const forced = pick == null and waiting == null;
            try self.classifyScheduled(env, bindable, &constraints[index], outer, forced);
        }

        for (order, 0..) |src, dst| {
            if (src != dst) break;
        } else return;
        const temp = try self.allocator.alloc(Ast.Constraint, n);
        for (order, 0..) |src, dst| temp[dst] = constraints[src];
        @memcpy(constraints, temp);
    }

    // Where a constraint is classified: the null_before list of its root
    // constraint, and whether the scheduler forced it or an enclosing
    // constraint after a stall.
    const Site = struct {
        null_before: *ArrayList(u8),
        forced: bool,
    };

    fn classifyScheduled(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        constraint: *Ast.Constraint,
        outer: ?Site,
        forced: bool,
    ) Allocator.Error!void {
        if (outer) |site| {
            return self.classifyConstraint(env, bindable, constraint, .{
                .null_before = site.null_before,
                .forced = site.forced or forced,
            });
        }
        var null_before = ArrayList(u8).empty;
        try self.classifyConstraint(env, bindable, constraint, .{ .null_before = &null_before, .forced = forced });
        constraint.null_before = null_before.items;
    }

    // A repeat that matches no chunk binds none of its chunk variables, so it
    // runs after every other constraint that can bind one of them. A local an
    // empty repeat may have left unbound is bound by the last of its binders.
    fn mustWaitForBinders(
        env: *const Env,
        producers: []const SlotSet,
        chunk: SlotSet,
        scheduled: []const bool,
        index: usize,
    ) bool {
        var slots = chunk;
        slots.setUnion(producers[index]);
        var iter = slots.iterator(.{});
        while (iter.next()) |slot| {
            const waits = switch (env.slots[slot].state) {
                .unbound => chunk.isSet(slot),
                .maybe => true,
                .bound, .split => false,
            };
            if (!waits) continue;
            for (producers, 0..) |producer, i| {
                if (i != index and !scheduled[i] and producer.isSet(slot)) return true;
            }
        }
        return false;
    }

    fn constraintReady(
        self: *Analyzer,
        env: *const Env,
        constraints: []const Ast.Constraint,
        producers: []const SlotSet,
        scheduled: []const bool,
        index: usize,
        constraint: Ast.Constraint,
    ) bool {
        // Evals that run, run in source order relative to each other.
        if (constraint.kind == .eval_eq) {
            for (constraints[0..index], 0..) |earlier, i| {
                if (!scheduled[i] and earlier.kind == .eval_eq) return false;
            }
        }

        var reads = SlotSet.initEmpty();
        self.collectEvalReads(constraint, &reads);
        var iter = reads.iterator(.{});
        while (iter.next()) |slot| {
            const state = env.slots[slot].state;
            if (state != .unbound and state != .maybe) continue;
            for (producers, 0..) |producer, i| {
                if (i != index and !scheduled[i] and producer.isSet(slot)) return false;
            }
        }

        return self.countSolvableParts(env, constraint) <= 1;
    }

    // Count unbound locals and placeholders requiring a composite solve. Evaluable
    // expressions and structural sub-patterns do not count.
    fn countSolvableParts(self: *Analyzer, env: *const Env, constraint: Ast.Constraint) u32 {
        var count: u32 = 0;
        switch (constraint.kind) {
            .solve_merge => |merge| for (merge.parts.items) |part| {
                if (self.partIsSolvable(env, part)) count += 1;
            },
            .match_template => |template| for (template.segments.items) |segment| switch (segment) {
                .literal => {},
                .part => |part| if (self.partIsSolvable(env, part)) {
                    count += 1;
                },
            },
            else => {},
        }
        return count;
    }

    fn partIsSolvable(self: *Analyzer, env: *const Env, part: Ast.Part) bool {
        return switch (part) {
            .placeholder, .bind => true,
            .read, .global, .expr, .sub => false,
            // A maybe-bound local is read, as null when still unbound.
            .local => |name| blk: {
                const slot = self.patternSlot(name) orelse break :blk false;
                break :blk switch (env.slots[slot].state) {
                    .unbound, .split => true,
                    .bound, .maybe => false,
                };
            },
        };
    }

    fn partUnboundName(self: *Analyzer, part: Ast.Part) ?Strings.Id {
        return switch (part) {
            .local => |name| self.frontend.paths.single(name),
            .bind => |local| self.frontend.paths.single(local.name),
            else => null,
        };
    }

    // Return the sole solvable merge-part index, diagnosing additional unbound parts
    // before classification.
    fn checkSolvableParts(
        self: *Analyzer,
        env: *const Env,
        constraint: Ast.Constraint,
        region: Region,
    ) !?u32 {
        var solvable: ?u32 = null;
        switch (constraint.kind) {
            .solve_merge => |merge| for (merge.parts.items, 0..) |part, index| {
                if (!self.partIsSolvable(env, part)) continue;
                if (solvable == null) {
                    solvable = @intCast(index);
                } else {
                    try self.diagnose(region, self.partUnboundName(part), .extra_unbound_part);
                }
            },
            .match_template => |template| for (template.segments.items) |segment| switch (segment) {
                .literal => {},
                .part => |part| {
                    if (!self.partIsSolvable(env, part)) continue;
                    if (solvable == null) {
                        solvable = 0;
                    } else {
                        try self.diagnose(region, self.partUnboundName(part), .extra_unbound_part);
                    }
                },
            },
            else => unreachable,
        }
        return solvable;
    }

    // Return the sole unbound count-factor index after classification, diagnosing
    // additional binders or placeholders.
    fn repeatSolvableIndex(
        self: *Analyzer,
        factors: []const Ast.Part,
        region: Region,
    ) !?u32 {
        var solvable: ?u32 = null;
        for (factors, 0..) |factor, index| {
            switch (factor) {
                .bind, .placeholder => {},
                else => continue,
            }
            if (solvable == null) {
                solvable = @intCast(index);
            } else {
                try self.diagnose(region, self.partUnboundName(factor), .extra_unbound_part);
            }
        }
        return solvable;
    }

    // Slots a constraint reads in evaluated positions: eval_eq
    // expressions, expression parts, and the evaluated interior of
    // compound range limits (whose bare locals bind rather than read).
    fn collectEvalReads(self: *Analyzer, constraint: Ast.Constraint, set: *SlotSet) void {
        switch (constraint.kind) {
            .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key => {},
            .eq_const, .local, .bind, .eq_slot, .eq_global => {},
            .eval_eq => |eval| self.collectExprSlots(eval.expr, set),
            .in_range => |range| {
                self.collectLimitEvalReads(range.lower, set);
                self.collectLimitEvalReads(range.upper, set);
            },
            .negated => |negated| self.collectPartEvalReads(negated.part, set),
            .solve_merge => |merge| for (merge.parts.items) |part| {
                self.collectPartEvalReads(part, set);
            },
            .match_template => |template| for (template.segments.items) |segment| switch (segment) {
                .literal => {},
                .part => |part| self.collectPartEvalReads(part, set),
            },
            .solve_repeat => |repeat| {
                self.collectPartEvalReads(repeat.pattern, set);
                for (repeat.count_factors.items) |factor| self.collectPartEvalReads(factor, set);
                if (self.sharedRepeatLocal(repeat.pattern, repeat.count_factors.items)) |slot| set.set(slot);
            },
            .claim_members => |claim| {
                self.collectPartEvalReads(claim.pattern, set);
                for (claim.count_factors.items) |factor| self.collectPartEvalReads(factor, set);
                if (self.sharedRepeatLocal(claim.pattern, claim.count_factors.items)) |slot| set.set(slot);
            },
            .search_key => |search| {
                for (self.ast.constraint_sets.items[search.key].constraints.items) |sub| {
                    self.collectEvalReads(sub, set);
                }
                for (self.ast.constraint_sets.items[search.value].constraints.items) |sub| {
                    self.collectEvalReads(sub, set);
                }
            },
        }
    }

    fn collectPartEvalReads(self: *Analyzer, part: Ast.Part, set: *SlotSet) void {
        switch (part) {
            .placeholder, .local, .bind, .read, .global => {},
            .expr => |expr| self.collectExprSlots(expr, set),
            .sub => |set_id| for (self.ast.constraint_sets.items[set_id].constraints.items) |sub| {
                self.collectEvalReads(sub, set);
            },
        }
    }

    fn collectLimitEvalReads(self: *Analyzer, limit: Ast.Limit, set: *SlotSet) void {
        switch (limit) {
            .none, .local, .bind, .read, .global => {},
            .expr, .solve => |expr| self.collectLimitExprEvalReads(expr, set),
        }
    }

    fn collectLimitExprEvalReads(self: *Analyzer, id: Ast.NodeId, set: *SlotSet) void {
        switch (self.ast.goals.items[id].node) {
            // A bare local in a compound limit binds (the limit solves
            // for it), so it is not a read.
            .ident => {},
            .merge => |merge| {
                self.collectLimitExprEvalReads(merge.left, set);
                self.collectLimitExprEvalReads(merge.right, set);
            },
            .neg => |inner| self.collectLimitExprEvalReads(inner, set),
            else => self.collectExprSlots(id, set),
        }
    }

    fn classifyConstraint(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        constraint: *Ast.Constraint,
        site: Site,
    ) Allocator.Error!void {
        const region = constraint.region;
        switch (constraint.kind) {
            .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key, .eq_const => {},
            .bind, .eq_slot, .eq_global => unreachable,
            .local => |occ| try self.classifyLocalConstraint(env, constraint, occ, region),
            .eval_eq => |eval| try self.walkPatternExpr(env, bindable, eval.expr, site),
            // A bare limit binds to the value before the other limit is evaluated.
            .in_range => |*range| if (range.upper == .local and range.lower != .local) {
                try self.classifyLimit(env, bindable, &range.upper, region, site);
                try self.classifyLimit(env, bindable, &range.lower, region, site);
            } else {
                try self.classifyLimit(env, bindable, &range.lower, region, site);
                try self.classifyLimit(env, bindable, &range.upper, region, site);
            },
            .negated => |*negated| try self.classifyPart(env, bindable, &negated.part, region, site),
            // Array and object merges walk their parts in order and give the solvable
            // part what is left. Other merges and templates evaluate every expression
            // part before they solve the unknown one.
            .solve_merge => |*merge| {
                merge.solvable_index = try self.checkSolvableParts(env, constraint.*, region);
                const in_order = if (merge.ty) |ty| ty == .array or ty == .object else false;
                if (in_order) {
                    for (merge.parts.items, 0..) |*part, i| {
                        if (merge.solvable_index == @as(?u32, @intCast(i))) continue;
                        try self.classifyPart(env, bindable, part, region, site);
                    }
                    if (merge.solvable_index) |i| try self.classifyPart(env, bindable, &merge.parts.items[i], region, site);
                } else {
                    for (merge.parts.items) |*part| {
                        if (part.* == .expr) try self.classifyPart(env, bindable, part, region, site);
                    }
                    for (merge.parts.items) |*part| {
                        if (part.* != .expr) try self.classifyPart(env, bindable, part, region, site);
                    }
                }
            },
            .match_template => |*template| {
                _ = try self.checkSolvableParts(env, constraint.*, region);
                for (template.segments.items) |*segment| switch (segment.*) {
                    .part => |*part| if (part.* == .expr) try self.classifyPart(env, bindable, part, region, site),
                    .literal => {},
                };
                for (template.segments.items) |*segment| switch (segment.*) {
                    .part => |*part| if (part.* != .expr) try self.classifyPart(env, bindable, part, region, site),
                    .literal => {},
                };
            },
            .solve_repeat => |*repeat| {
                repeat.empty_unbound = try self.classifyRepeat(env, bindable, &repeat.pattern, repeat.count_factors.items, region, site);
                repeat.solvable_index = try self.repeatSolvableIndex(repeat.count_factors.items, region);
            },
            .claim_members => |*claim| {
                claim.empty_unbound = try self.classifyRepeat(env, bindable, &claim.pattern, claim.count_factors.items, region, site);
                claim.solvable_index = try self.repeatSolvableIndex(claim.count_factors.items, region);
            },
            .search_key => |*search| {
                const key = self.ast.constraint_sets.items[search.key].constraints.items;
                const value = self.ast.constraint_sets.items[search.value].constraints.items;
                search.value_first = self.keyReadsValueBind(env, key, value);
                if (search.value_first) {
                    try self.scheduleConstraints(env, bindable, value, site);
                    try self.scheduleConstraints(env, bindable, key, site);
                } else {
                    try self.scheduleConstraints(env, bindable, key, site);
                    try self.scheduleConstraints(env, bindable, value, site);
                }
            },
        }
    }

    // A computed key that reads a local only its value binds is tested after the
    // value binds it.
    fn keyReadsValueBind(self: *Analyzer, env: *const Env, key: []const Ast.Constraint, value: []const Ast.Constraint) bool {
        var reads = SlotSet.initEmpty();
        for (key) |constraint| self.collectEvalReads(constraint, &reads);
        var binds = SlotSet.initEmpty();
        self.collectBindable(value, &binds);
        reads.setIntersection(binds);
        var iter = reads.iterator(.{});
        while (iter.next()) |slot| {
            if (env.slots[slot].state == .unbound) return true;
        }
        return false;
    }

    // Classify a repeat's pattern and count factors in the order they run. The
    // count of an array or object chunk, or of a bare pattern, is evaluated
    // before the pattern is matched, so a bare count factor binds and the chunks
    // compare. An evaluated pattern is evaluated first. Return the locals an
    // empty repeat leaves unbound.
    fn classifyRepeat(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        pattern: *Ast.Part,
        count_factors: []Ast.Part,
        region: Region,
        site: Site,
    ) Allocator.Error![]const u8 {
        try self.checkSharedRepeatLocal(env, pattern.*, count_factors, region);
        const count_first = pattern.* == .local or self.containerChunk(pattern.*);
        if (count_first) {
            for (count_factors) |*factor| try self.classifyPart(env, bindable, factor, region, site);
        }
        const before = env.*;
        try self.classifyPart(env, bindable, pattern, region, site);
        const chunk_env = env.*;
        if (!count_first) {
            for (count_factors) |*factor| try self.classifyPart(env, bindable, factor, region, site);
        }
        if (pattern.* != .sub) return &.{};
        return self.leaveChunkMaybe(env, &before, &chunk_env);
    }

    // A bare pattern solved from its count cannot also be the count: `A * A`.
    fn checkSharedRepeatLocal(self: *Analyzer, env: *const Env, pattern: Ast.Part, count_factors: []const Ast.Part, region: Region) !void {
        const slot = self.sharedRepeatLocal(pattern, count_factors) orelse return;
        switch (env.slots[slot].state) {
            .unbound, .maybe => try self.diagnose(region, self.partUnboundName(pattern), .extra_unbound_part),
            .bound, .split => {},
        }
    }

    // The slot of a bare pattern that is also a bare count factor.
    fn sharedRepeatLocal(self: *Analyzer, pattern: Ast.Part, count_factors: []const Ast.Part) ?u8 {
        const name = switch (pattern) {
            .local => |name| name,
            else => return null,
        };
        for (count_factors) |factor| switch (factor) {
            .local => |factor_name| if (factor_name == name) return self.patternSlot(name),
            else => {},
        };
        return null;
    }

    fn containerChunk(self: *Analyzer, pattern: Ast.Part) bool {
        const set_id = switch (pattern) {
            .sub => |set_id| set_id,
            else => return false,
        };
        for (self.ast.constraint_sets.items[set_id].constraints.items) |constraint| switch (constraint.kind) {
            .is_type => |c| if (c.place == 0) return c.ty == .array or c.ty == .object,
            else => {},
        };
        return false;
    }

    // A repeat that matches no chunk leaves its chunk's binds undone: mark each
    // local the chunk bound maybe-bound, and return those that were unbound
    // before the chunk.
    fn leaveChunkMaybe(self: *Analyzer, env: *Env, before: *const Env, chunk_env: *const Env) Allocator.Error![]const u8 {
        var fresh = ArrayList(u8).empty;
        for (&env.slots, before.slots, chunk_env.slots, 0..) |*slot, prior, chunk, i| {
            if (chunk.state != .bound) continue;
            switch (prior.state) {
                .unbound => try fresh.append(self.allocator, @intCast(i)),
                .maybe => {},
                .bound, .split => continue,
            }
            slot.state = .maybe;
        }
        return fresh.items;
    }

    fn classifyLocalConstraint(
        self: *Analyzer,
        env: *Env,
        constraint: *Ast.Constraint,
        occ: anytype,
        region: Region,
    ) !void {
        if (try self.classifyOccurrence(env, occ.name, region)) |classified| {
            constraint.kind = switch (classified) {
                .bind => |slot| .{ .bind = .{ .place = occ.place, .slot = slot, .name = occ.name } },
                .read => |slot| .{ .eq_slot = .{ .place = occ.place, .slot = slot, .name = occ.name } },
                .maybe => |slot| .{ .bind = .{ .place = occ.place, .slot = slot, .name = occ.name, .maybe_bound = true } },
            };
        } else {
            constraint.kind = .{ .eq_global = .{ .place = occ.place, .name = occ.name } };
        }
    }

    const Occurrence = union(enum) { bind: u8, read: u8, maybe: u8 };

    // Classify a bare pattern occurrence as a global, binding, or read. Split bindings
    // are diagnosed and rebound to avoid cascading errors. A maybe-bound local is
    // bound afterward either way.
    fn classifyOccurrence(
        self: *Analyzer,
        env: *Env,
        name: Paths.Id,
        region: Region,
    ) !?Occurrence {
        if (self.patternGlobal(name)) return null;
        const segment = self.frontend.paths.single(name) orelse return null;
        const slot = (try self.resolveLocal(env, segment)) orelse return null;
        const state = &env.slots[slot];
        switch (state.state) {
            .bound => return .{ .read = slot },
            .unbound => {
                state.* = .{ .state = .bound, .stale = false };
                return .{ .bind = slot };
            },
            .split => {
                try self.diagnose(region, segment, .split);
                state.* = .{ .state = .bound, .stale = false };
                return .{ .bind = slot };
            },
            .maybe => {
                state.* = .{ .state = .bound, .stale = false };
                return .{ .maybe = slot };
            },
        }
    }

    // A part or limit reads a maybe-bound local, as null when still unbound.
    fn readMaybe(self: *Analyzer, slot: u8, site: Site) Allocator.Error!u8 {
        try site.null_before.append(self.allocator, slot);
        return slot;
    }

    fn classifyPart(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        part: *Ast.Part,
        region: Region,
        site: Site,
    ) Allocator.Error!void {
        switch (part.*) {
            .placeholder, .bind, .read, .global => {},
            .local => |name| {
                part.* = if (try self.classifyOccurrence(env, name, region)) |classified|
                    switch (classified) {
                        .bind => |slot| .{ .bind = .{ .slot = slot, .name = name } },
                        .read => |slot| .{ .read = .{ .slot = slot, .name = name } },
                        .maybe => |slot| .{ .read = .{ .slot = try self.readMaybe(slot, site), .name = name } },
                    }
                else
                    .{ .global = name };
            },
            .expr => |expr| try self.walkPatternExpr(env, bindable, expr, site),
            .sub => |set_id| try self.scheduleConstraints(
                env,
                bindable,
                self.ast.constraint_sets.items[set_id].constraints.items,
                site,
            ),
        }
    }

    fn classifyLimit(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        limit: *Ast.Limit,
        region: Region,
        site: Site,
    ) Allocator.Error!void {
        switch (limit.*) {
            .none, .bind, .read, .global, .solve => {},
            .local => |name| {
                limit.* = if (try self.classifyOccurrence(env, name, region)) |classified|
                    switch (classified) {
                        .bind => |slot| .{ .bind = .{ .slot = slot, .name = name } },
                        .read => |slot| .{ .read = .{ .slot = slot, .name = name } },
                        .maybe => |slot| .{ .read = .{ .slot = try self.readMaybe(slot, site), .name = name } },
                    }
                else
                    .{ .global = name };
            },
            .expr => |expr| if (try self.walkLimitExpr(env, bindable, expr, site)) {
                limit.* = .{ .solve = expr };
            },
        }
    }

    // Classify bare locals in compound limits as pattern occurrences, while evaluating
    // nested calls. Return whether any occurrence binds.
    fn walkLimitExpr(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        id: Ast.NodeId,
        site: Site,
    ) Allocator.Error!bool {
        const rnode = &self.ast.goals.items[id];
        switch (rnode.node) {
            .ident => |*ident| {
                if (self.isPlaceholder(ident.name)) {
                    ident.resolution = .placeholder;
                    return false;
                }
                const classified = (try self.classifyOccurrence(env, ident.name, rnode.region)) orelse {
                    ident.resolution = .global;
                    return false;
                };
                switch (classified) {
                    .bind => |slot| {
                        ident.resolution = .{ .local = slot };
                        return true;
                    },
                    .read => |slot| {
                        ident.resolution = .{ .local = slot };
                        return false;
                    },
                    .maybe => |slot| {
                        ident.resolution = .{ .local = try self.readMaybe(slot, site) };
                        return false;
                    },
                }
            },
            .merge => |merge| {
                const left_binds = try self.walkLimitExpr(env, bindable, merge.left, site);
                const right_binds = try self.walkLimitExpr(env, bindable, merge.right, site);
                return left_binds or right_binds;
            },
            .neg => |inner| return self.walkLimitExpr(env, bindable, inner, site),
            else => {
                try self.walkPatternExpr(env, bindable, id, site);
                return false;
            },
        }
    }

    // Check evaluated pattern expressions. Their reads require a binding made
    // before the expression is evaluated.
    fn walkPatternExpr(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        id: Ast.NodeId,
        site: Site,
    ) Allocator.Error!void {
        const rnode = &self.ast.goals.items[id];
        switch (rnode.node) {
            .true, .false, .null, .string, .number_string, .number_float => {},
            .ident => |*ident| try self.patternExprIdent(env, bindable, ident, rnode.region, site),
            .call => |call| {
                try self.walkPatternExpr(env, bindable, call.callee, site);
                for (call.args) |arg| try self.walkPatternExpr(env, bindable, arg, site);
            },
            .neg, .to_string => |inner| try self.walkPatternExpr(env, bindable, inner, site),
            .merge => |merge| {
                try self.walkPatternExpr(env, bindable, merge.left, site);
                try self.walkPatternExpr(env, bindable, merge.right, site);
            },
            .mult => |mult| {
                try self.walkPatternExpr(env, bindable, mult.left, site);
                try self.walkPatternExpr(env, bindable, mult.right, site);
            },
            .array => |elems| for (elems.items) |elem| try self.walkPatternExpr(env, bindable, elem, site),
            .object => |pairs| for (pairs.items) |pair| {
                try self.walkPatternExpr(env, bindable, pair.key, site);
                try self.walkPatternExpr(env, bindable, pair.value, site);
            },
            .range => |range| {
                if (range.lower) |lower| try self.walkPatternExpr(env, bindable, lower, site);
                if (range.upper) |upper| try self.walkPatternExpr(env, bindable, upper, site);
            },
            .seq => |seq| for (seq.goals.items) |goal| try self.walkPatternExpr(env, bindable, goal, site),
            .alt => |arms| for (arms.items) |arm| {
                if (arm.guard) |guard| try self.walkPatternExpr(env, bindable, guard, site);
                if (arm.body) |body| try self.walkPatternExpr(env, bindable, body, site);
            },
            .lambda => |*lambda| try self.analyzeLambda(env, lambda, rnode.region),
            .match, .repeat => unreachable,
        }
    }

    fn patternExprIdent(
        self: *Analyzer,
        env: *Env,
        bindable: *const SlotSet,
        ident: *Ast.Ident,
        region: Region,
        site: Site,
    ) !void {
        if (self.isPlaceholder(ident.name)) {
            ident.resolution = .placeholder;
            return self.diagnose(region, self.frontend.paths.single(ident.name), .unbound_function_var);
        }
        if (self.patternGlobal(ident.name)) {
            ident.resolution = .global;
            return;
        }
        const segment = self.frontend.paths.single(ident.name) orelse {
            ident.resolution = .global;
            return;
        };
        const slot = (try self.resolveLocal(env, segment)) orelse {
            ident.resolution = .global;
            return;
        };

        // Constraints run after the binders of their reads, so an unbound read has
        // no order that binds it first. A forced constraint was already reported.
        const state = &env.slots[slot];
        switch (state.state) {
            .bound => {},
            .unbound => if (!site.forced or !bindable.isSet(slot)) {
                try self.diagnose(region, segment, .unbound_function_var);
            },
            .split => if (bindable.isSet(slot)) {
                try self.diagnose(region, segment, .split);
            } else {
                try self.diagnose(region, segment, .unbound_function_var);
            },
            .maybe => _ = try self.readMaybe(slot, site),
        }

        // Treat as bound afterward to avoid cascading errors.
        state.* = .{ .state = .bound, .stale = false };
        ident.resolution = .{ .local = slot };
    }

    // Every slot an occurrence in this constraint list can bind: all
    // local occurrences except evaluated positions.
    fn collectBindable(self: *Analyzer, constraints: []const Ast.Constraint, set: *SlotSet) void {
        for (constraints) |constraint| {
            switch (constraint.kind) {
                .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key => {},
                .eq_const, .eval_eq => {},
                .bind, .eq_slot, .eq_global => {},
                .local => |occ| if (self.patternSlot(occ.name)) |slot| set.set(slot),
                .in_range => |range| {
                    self.collectBindableLimit(range.lower, set);
                    self.collectBindableLimit(range.upper, set);
                },
                .negated => |negated| self.collectBindablePart(negated.part, set),
                .solve_merge => |merge| for (merge.parts.items) |part| {
                    self.collectBindablePart(part, set);
                },
                .match_template => |template| for (template.segments.items) |segment| {
                    switch (segment) {
                        .literal => {},
                        .part => |part| self.collectBindablePart(part, set),
                    }
                },
                .solve_repeat => |repeat| {
                    self.collectBindablePart(repeat.pattern, set);
                    for (repeat.count_factors.items) |factor| self.collectBindablePart(factor, set);
                },
                .claim_members => |claim| {
                    self.collectBindablePart(claim.pattern, set);
                    for (claim.count_factors.items) |factor| self.collectBindablePart(factor, set);
                },
                .search_key => |search| {
                    self.collectBindable(self.ast.constraint_sets.items[search.key].constraints.items, set);
                    self.collectBindable(self.ast.constraint_sets.items[search.value].constraints.items, set);
                },
            }
        }
    }

    // Every slot a repeat chunk in the constraints can bind, through nested sets.
    fn collectChunkBindable(self: *Analyzer, constraints: []const Ast.Constraint, set: *SlotSet) void {
        for (constraints) |constraint| {
            switch (constraint.kind) {
                .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key => {},
                .eq_const, .eval_eq, .bind, .eq_slot, .eq_global, .local, .in_range => {},
                .negated => |negated| self.collectNestedChunkBindable(negated.part, set),
                .solve_merge => |merge| for (merge.parts.items) |part| {
                    self.collectNestedChunkBindable(part, set);
                },
                .match_template => |template| for (template.segments.items) |segment| {
                    switch (segment) {
                        .literal => {},
                        .part => |part| self.collectNestedChunkBindable(part, set),
                    }
                },
                .solve_repeat => |repeat| if (repeat.pattern == .sub) self.collectBindablePart(repeat.pattern, set),
                .claim_members => |claim| if (claim.pattern == .sub) self.collectBindablePart(claim.pattern, set),
                .search_key => |search| {
                    self.collectChunkBindable(self.ast.constraint_sets.items[search.key].constraints.items, set);
                    self.collectChunkBindable(self.ast.constraint_sets.items[search.value].constraints.items, set);
                },
            }
        }
    }

    fn collectNestedChunkBindable(self: *Analyzer, part: Ast.Part, set: *SlotSet) void {
        switch (part) {
            .placeholder, .expr, .bind, .read, .global, .local => {},
            .sub => |set_id| self.collectChunkBindable(self.ast.constraint_sets.items[set_id].constraints.items, set),
        }
    }

    fn collectBindablePart(self: *Analyzer, part: Ast.Part, set: *SlotSet) void {
        switch (part) {
            .placeholder, .expr, .bind, .read, .global => {},
            .local => |name| if (self.patternSlot(name)) |slot| set.set(slot),
            .sub => |set_id| self.collectBindable(
                self.ast.constraint_sets.items[set_id].constraints.items,
                set,
            ),
        }
    }

    fn collectBindableLimit(self: *Analyzer, limit: Ast.Limit, set: *SlotSet) void {
        switch (limit) {
            .none, .bind, .read, .global => {},
            .local => |name| if (self.patternSlot(name)) |slot| set.set(slot),
            .expr, .solve => |expr| self.collectBindableLimitExpr(expr, set),
        }
    }

    fn collectBindableLimitExpr(self: *Analyzer, id: Ast.NodeId, set: *SlotSet) void {
        switch (self.ast.goals.items[id].node) {
            .ident => |ident| if (self.patternSlot(ident.name)) |slot| set.set(slot),
            .merge => |merge| {
                self.collectBindableLimitExpr(merge.left, set);
                self.collectBindableLimitExpr(merge.right, set);
            },
            .neg => |inner| self.collectBindableLimitExpr(inner, set),
            else => {},
        }
    }

    // Every slot the subtree's destructures may write, evaluated
    // positions included (they mark their variables bound), for repeat
    // body scoping. Lambdas are separate frames and are skipped.
    fn collectGoalBinds(self: *Analyzer, id: Ast.NodeId, set: *SlotSet) void {
        switch (self.ast.goals.items[id].node) {
            .true, .false, .null, .string, .number_string, .number_float, .ident, .lambda => {},
            .call => |call| {
                self.collectGoalBinds(call.callee, set);
                for (call.args) |arg| self.collectGoalBinds(arg, set);
            },
            .seq => |seq| for (seq.goals.items) |goal| self.collectGoalBinds(goal, set),
            .merge => |merge| {
                self.collectGoalBinds(merge.left, set);
                self.collectGoalBinds(merge.right, set);
            },
            .mult => |mult| {
                self.collectGoalBinds(mult.left, set);
                self.collectGoalBinds(mult.right, set);
            },
            .neg, .to_string => |inner| self.collectGoalBinds(inner, set),
            .range => |range| {
                if (range.lower) |lower| self.collectGoalBinds(lower, set);
                if (range.upper) |upper| self.collectGoalBinds(upper, set);
            },
            .array => |elems| for (elems.items) |elem| self.collectGoalBinds(elem, set),
            .object => |pairs| for (pairs.items) |pair| {
                self.collectGoalBinds(pair.key, set);
                self.collectGoalBinds(pair.value, set);
            },
            .alt => |arms| for (arms.items) |arm| {
                if (arm.guard) |guard| self.collectGoalBinds(guard, set);
                if (arm.body) |body| self.collectGoalBinds(body, set);
            },
            .match => |match| {
                self.collectGoalBinds(match.scrutinee, set);
                for (match.arms.items) |arm| {
                    self.collectPatternSlots(arm.constraints.items, set);
                }
            },
            .repeat => |repeat| {
                self.collectGoalBinds(repeat.body, set);
                if (repeat.count_test) |set_id| {
                    self.collectPatternSlots(
                        self.ast.constraint_sets.items[set_id].constraints.items,
                        set,
                    );
                }
            },
        }
    }

    fn collectPatternSlots(self: *Analyzer, constraints: []const Ast.Constraint, set: *SlotSet) void {
        for (constraints) |constraint| {
            switch (constraint.kind) {
                .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key => {},
                .eq_const => {},
                .bind, .eq_slot, .eq_global => {},
                .local => |occ| if (self.patternSlot(occ.name)) |slot| set.set(slot),
                .eval_eq => |eval| self.collectExprSlots(eval.expr, set),
                .in_range => |range| {
                    self.collectPatternLimitSlots(range.lower, set);
                    self.collectPatternLimitSlots(range.upper, set);
                },
                .negated => |negated| self.collectPatternPartSlots(negated.part, set),
                .solve_merge => |merge| for (merge.parts.items) |part| {
                    self.collectPatternPartSlots(part, set);
                },
                .match_template => |template| for (template.segments.items) |segment| {
                    switch (segment) {
                        .literal => {},
                        .part => |part| self.collectPatternPartSlots(part, set),
                    }
                },
                .solve_repeat => |repeat| {
                    self.collectPatternPartSlots(repeat.pattern, set);
                    for (repeat.count_factors.items) |factor| self.collectPatternPartSlots(factor, set);
                },
                .claim_members => |claim| {
                    self.collectPatternPartSlots(claim.pattern, set);
                    for (claim.count_factors.items) |factor| self.collectPatternPartSlots(factor, set);
                },
                .search_key => |search| {
                    self.collectPatternSlots(self.ast.constraint_sets.items[search.key].constraints.items, set);
                    self.collectPatternSlots(self.ast.constraint_sets.items[search.value].constraints.items, set);
                },
            }
        }
    }

    fn collectPatternPartSlots(self: *Analyzer, part: Ast.Part, set: *SlotSet) void {
        switch (part) {
            .placeholder, .bind, .read, .global => {},
            .local => |name| if (self.patternSlot(name)) |slot| set.set(slot),
            .expr => |expr| self.collectExprSlots(expr, set),
            .sub => |set_id| self.collectPatternSlots(
                self.ast.constraint_sets.items[set_id].constraints.items,
                set,
            ),
        }
    }

    fn collectPatternLimitSlots(self: *Analyzer, limit: Ast.Limit, set: *SlotSet) void {
        switch (limit) {
            .none, .bind, .read, .global => {},
            .local => |name| if (self.patternSlot(name)) |slot| set.set(slot),
            .expr, .solve => |expr| self.collectExprSlots(expr, set),
        }
    }

    fn collectExprSlots(self: *Analyzer, id: Ast.NodeId, set: *SlotSet) void {
        switch (self.ast.goals.items[id].node) {
            .ident => |ident| if (self.patternSlot(ident.name)) |slot| set.set(slot),
            .call => |call| {
                self.collectExprSlots(call.callee, set);
                for (call.args) |arg| self.collectExprSlots(arg, set);
            },
            .neg, .to_string => |inner| self.collectExprSlots(inner, set),
            .merge => |merge| {
                self.collectExprSlots(merge.left, set);
                self.collectExprSlots(merge.right, set);
            },
            .mult => |mult| {
                self.collectExprSlots(mult.left, set);
                self.collectExprSlots(mult.right, set);
            },
            .array => |elems| for (elems.items) |elem| self.collectExprSlots(elem, set),
            .object => |pairs| for (pairs.items) |pair| {
                self.collectExprSlots(pair.key, set);
                self.collectExprSlots(pair.value, set);
            },
            .range => |range| {
                if (range.lower) |lower| self.collectExprSlots(lower, set);
                if (range.upper) |upper| self.collectExprSlots(upper, set);
            },
            .seq => |seq| for (seq.goals.items) |goal| self.collectExprSlots(goal, set),
            .alt => |arms| for (arms.items) |arm| {
                if (arm.guard) |guard| self.collectExprSlots(guard, set);
                if (arm.body) |body| self.collectExprSlots(body, set);
            },
            else => {},
        }
    }
};

/// Verify that reachable goals contain no unclassified occurrences and lambda
/// captures agree with the dependency graph. Runs in debug builds.
pub fn verifyModule(frontend: *Frontend, module_id: Module.Id, ast: *const Ast) void {
    if (!std.debug.runtime_safety) return;
    var verifier = Verifier{ .frontend = frontend, .module_id = module_id, .ast = ast };
    for (ast.declarations.items) |decl| verifier.verifyGoal(decl.body);
    if (ast.main) |main_id| verifier.verifyGoal(main_id);
}

const Verifier = struct {
    frontend: *Frontend,
    module_id: Module.Id,
    ast: *const Ast,

    fn fail(self: *const Verifier, comptime message: []const u8, name: Paths.Id) noreturn {
        std.debug.print("goal binding: " ++ message ++ ": {s}\n", .{self.frontend.pathString(name)});
        @panic("goal binding post-condition failed");
    }

    fn verifyGoal(self: *const Verifier, id: Ast.NodeId) void {
        switch (self.ast.goals.items[id].node) {
            .true, .false, .null, .string, .number_string, .number_float => {},
            .ident => |ident| if (ident.resolution == .unresolved) {
                self.fail("unresolved ident survived binding", ident.name);
            },
            .call => |call| {
                self.verifyGoal(call.callee);
                for (call.args) |arg| self.verifyGoal(arg);
            },
            .lambda => |lambda| {
                self.verifyCaptures(lambda);
                self.verifyGoal(lambda.body);
            },
            .seq => |seq| for (seq.goals.items) |goal| self.verifyGoal(goal),
            .merge => |merge| {
                self.verifyGoal(merge.left);
                self.verifyGoal(merge.right);
            },
            .mult => |mult| {
                self.verifyGoal(mult.left);
                self.verifyGoal(mult.right);
            },
            .neg, .to_string => |inner| self.verifyGoal(inner),
            .range => |range| {
                if (range.lower) |lower| self.verifyGoal(lower);
                if (range.upper) |upper| self.verifyGoal(upper);
            },
            .array => |elems| for (elems.items) |elem| self.verifyGoal(elem),
            .object => |pairs| for (pairs.items) |pair| {
                self.verifyGoal(pair.key);
                self.verifyGoal(pair.value);
            },
            .alt => |arms| for (arms.items) |arm| {
                if (arm.guard) |guard| self.verifyGoal(guard);
                if (arm.body) |body| self.verifyGoal(body);
            },
            .match => |match| {
                self.verifyGoal(match.scrutinee);
                for (match.arms.items) |arm| {
                    self.verifyConstraints(arm.constraints.items);
                }
            },
            .repeat => |repeat| {
                self.verifyGoal(repeat.body);
                self.verifyLimit(repeat.cap);
                if (repeat.count_test) |set_id| {
                    self.verifyConstraints(self.ast.constraint_sets.items[set_id].constraints.items);
                }
            },
        }
    }

    fn verifyCaptures(self: *const Verifier, lambda: Ast.Lambda) void {
        const node = self.frontend.findNode(self.module_id, lambda.name).?;
        const graph_captures = node.anonymous_function.closure_captures.items;

        var mismatch = lambda.captures.items.len != graph_captures.len;
        if (!mismatch) {
            for (graph_captures) |capture| {
                var found = false;
                for (lambda.captures.items) |segment| {
                    if (segment == capture.local) {
                        found = true;
                        break;
                    }
                }
                if (!found) mismatch = true;
            }
        }
        if (mismatch) {
            self.fail("capture set diverges from dependency graph", lambda.name);
        }
    }

    fn verifyConstraints(self: *const Verifier, constraints: []const Ast.Constraint) void {
        for (constraints) |constraint| {
            switch (constraint.kind) {
                .is_type, .len_eq, .len_min, .str_prefix, .str_suffix, .keys_exact, .keys_min, .has_key => {},
                .bind, .eq_slot, .eq_global => {},
                .eq_const => |eq| self.verifyGoal(eq.value),
                .local => |occ| self.fail("neutral local survived binding", occ.name),
                .eval_eq => |eval| self.verifyGoal(eval.expr),
                .in_range => |range| {
                    self.verifyLimit(range.lower);
                    self.verifyLimit(range.upper);
                },
                .negated => |negated| self.verifyPart(negated.part),
                .solve_merge => |merge| for (merge.parts.items) |part| {
                    self.verifyPart(part);
                    if (part == .bind and merge.solvable_index == null) {
                        self.fail("merge binds a part but has no solvable_index", part.bind.name);
                    }
                },
                .match_template => |template| for (template.segments.items) |segment| {
                    switch (segment) {
                        .literal => {},
                        .part => |part| self.verifyPart(part),
                    }
                },
                .solve_repeat => |repeat| {
                    self.verifyPart(repeat.pattern);
                    for (repeat.count_factors.items) |factor| self.verifyPart(factor);
                },
                .claim_members => |claim| {
                    self.verifyPart(claim.pattern);
                    for (claim.count_factors.items) |factor| self.verifyPart(factor);
                },
                .search_key => |search| {
                    self.verifyConstraints(self.ast.constraint_sets.items[search.key].constraints.items);
                    self.verifyConstraints(self.ast.constraint_sets.items[search.value].constraints.items);
                },
            }
        }
    }

    fn verifyPart(self: *const Verifier, part: Ast.Part) void {
        switch (part) {
            .placeholder, .bind, .read, .global => {},
            .local => |name| self.fail("neutral local part survived binding", name),
            .expr => |expr| self.verifyGoal(expr),
            .sub => |set_id| self.verifyConstraints(self.ast.constraint_sets.items[set_id].constraints.items),
        }
    }

    fn verifyLimit(self: *const Verifier, limit: Ast.Limit) void {
        switch (limit) {
            .none, .bind, .read, .global => {},
            .local => |name| self.fail("neutral local limit survived binding", name),
            .expr, .solve => |expr| self.verifyGoal(expr),
        }
    }
};
