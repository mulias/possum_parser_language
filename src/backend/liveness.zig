const std = @import("std");
const Allocator = std.mem.Allocator;
const Ir = @import("ir.zig").Ir;

/// Local slot operands are a single byte.
pub const max_locals = 256;

pub const SlotSet = std.bit_set.StaticBitSet(max_locals);

/// Last-use analysis for frame-local slots over verified IR. deaths[i] contains
/// slots whose final read on every reachable path occurs at instruction i.
/// Definitions kill prior liveness; match registers sit in frame slots above the
/// locals and are not tracked. Bindings only overwrite slots unbound or out of scope on every incoming
/// path, so they kill liveness even when the match fails. Paths that skip remaining
/// reads retain the slot conservatively.
pub const Liveness = struct {
    deaths: []SlotSet,

    /// Compute local-slot deaths for verified IR. Only frame-local operands count;
    /// match registers are not tracked.
    pub fn analyze(allocator: Allocator, ir: *const Ir) Allocator.Error!Liveness {
        const insns = ir.instructions.items;

        const fail_targets = try ir.matchFailTargets(allocator);
        defer allocator.free(fail_targets);

        const reads = try allocator.alloc(SlotSet, insns.len);
        defer allocator.free(reads);
        const defs = try allocator.alloc(SlotSet, insns.len);
        defer allocator.free(defs);
        for (insns, 0..) |insn, i| {
            reads[i] = instructionReads(insn.operand);
            defs[i] = instructionDefs(insn.operand);
        }

        const live_in = try allocator.alloc(SlotSet, insns.len);
        defer allocator.free(live_in);
        @memset(live_in, SlotSet.initEmpty());

        // Loop back-edges require iteration until liveness reaches a fixed point.
        var changed = true;
        while (changed) {
            changed = false;
            var i = insns.len;
            while (i > 0) {
                i -= 1;
                const in = liveOut(insns, live_in, fail_targets, i).differenceWith(defs[i]).unionWith(reads[i]);
                if (!in.eql(live_in[i])) {
                    live_in[i] = in;
                    changed = true;
                }
            }
        }

        const deaths = try allocator.alloc(SlotSet, insns.len);
        errdefer allocator.free(deaths);
        for (insns, 0..) |_, i| {
            deaths[i] = reads[i].differenceWith(liveOut(insns, live_in, fail_targets, i));
        }

        return .{ .deaths = deaths };
    }

    pub fn deinit(self: *Liveness, allocator: Allocator) void {
        allocator.free(self.deaths);
    }

    pub fn diesAt(self: Liveness, index: Ir.Index, slot: usize) bool {
        return self.deaths[index].isSet(slot);
    }
};

fn instructionReads(operand: Ir.Operand) SlotSet {
    var reads = SlotSet.initEmpty();
    switch (operand) {
        .match_cmp => |m| if (m.kind == .slot) reads.set(@intCast(m.arg)),
        .match_bind => |m| if (m.op == .MatchBindOrCmp) reads.set(m.slot),
        .match_bound => |m| if (m.kind == .read) reads.set(@intCast(m.arg)),
        .match_repeat_range => |m| {
            if (m.lower_kind == .read) reads.set(@intCast(m.lower_arg));
            if (m.upper_kind == .read) reads.set(@intCast(m.upper_arg));
        },
        else => {
            const op = Ir.operandOp(operand);
            if (Ir.localSlotOperand(op, operand)) |slot| reads.set(slot);
        },
    }
    return reads;
}

fn instructionDefs(operand: Ir.Operand) SlotSet {
    var defs = SlotSet.initEmpty();
    switch (operand) {
        .match_bind => |m| defs.set(m.slot),
        else => {
            const op = Ir.operandOp(operand);
            if (Ir.localSlotDefOperand(op, operand)) |slot| defs.set(slot);
        },
    }
    return defs;
}

// Compute successor liveness using the control-flow invariants checked by Ir.verify.
fn liveOut(insns: []const Ir.Insn, live_in: []const SlotSet, fail_targets: []const Ir.Index, i: usize) SlotSet {
    const operand = insns[i].operand;
    const op = Ir.operandOp(operand);
    // MatchRefail only cascades; other fallible steps also have a fallthrough path.
    if (op.failsToWindow()) {
        const target = fail_targets[i];
        std.debug.assert(target != Ir.unpatched_jump);
        var out = live_in[target];
        if (op != .MatchRefail) out.setUnion(live_in[i + 1]);
        return out;
    }
    switch (op.stackEffect()) {
        .fixed, .call, .reserve => return live_in[i + 1],
        .branch => |branch| {
            const target = switch (operand) {
                .jump => |j| j.target,
                .jump_back => |j| j.target,
                .w_enter => |m| m.target,
                .match_repeat_next => |m| m.target,
                .match_claim_done => |m| m.target,
                else => unreachable,
            };
            std.debug.assert(target != Ir.unpatched_jump);
            var out = live_in[target];
            if (branch.fallthrough != null) out.setUnion(live_in[i + 1]);
            return out;
        },
        .terminal => return SlotSet.initEmpty(),
        // NativeCode bypasses the IR and has no statically known stack effect.
        .unknown => unreachable,
    }
}

const testing = std.testing;
const Region = @import("../region.zig").Region;

fn testRegion(n: usize) Region {
    return Region.new(n, n + 1);
}

fn slots(comptime indices: []const usize) SlotSet {
    var set = SlotSet.initEmpty();
    for (indices) |index| set.set(index);
    return set;
}

test "a slot dies at its last read" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(3));

    var liveness = try Liveness.analyze(allocator, &ir);
    defer liveness.deinit(allocator);

    try testing.expectEqual(slots(&.{}), liveness.deaths[0]);
    try testing.expectEqual(slots(&.{0}), liveness.deaths[1]);
    try testing.expectEqual(slots(&.{}), liveness.deaths[2]);
}

test "a read behind a branch keeps the slot live at the branch" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    const jump = try ir.push(allocator, .{ .jump = .{ .op = .JumpIfFailure, .target = Ir.unpatched_jump } }, testRegion(1));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(3));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(4));

    var liveness = try Liveness.analyze(allocator, &ir);
    defer liveness.deinit(allocator);

    try testing.expectEqual(slots(&.{}), liveness.deaths[0]);
    try testing.expectEqual(slots(&.{0}), liveness.deaths[2]);
}

test "a loop back-edge keeps a slot read at the loop head alive" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    const loop_start = ir.nextIndex();
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    const done = try ir.push(allocator, .{ .jump = .{ .op = .JumpIfFailure, .target = Ir.unpatched_jump } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .Drop }, testRegion(2));
    _ = try ir.push(allocator, .{ .jump_back = .{ .op = .JumpBack, .target = loop_start } }, testRegion(3));
    ir.patchJumpTarget(done);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(4));

    var liveness = try Liveness.analyze(allocator, &ir);
    defer liveness.deinit(allocator);

    for (liveness.deaths) |death_set| {
        try testing.expectEqual(slots(&.{}), death_set);
    }
}

test "a SetLocal definition ends the previous value's live range" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .SetLocal, .byte = 0 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(3));

    var liveness = try Liveness.analyze(allocator, &ir);
    defer liveness.deinit(allocator);

    try testing.expectEqual(slots(&.{0}), liveness.deaths[0]);
    try testing.expectEqual(slots(&.{}), liveness.deaths[1]);
    try testing.expectEqual(slots(&.{0}), liveness.deaths[2]);
}

// A repeat loop whose first exit lands on a block after the back jump that
// leaves the local unbound, then a null default for the still-unbound local.
test "a bind-or-compare and a null default read the local they may write" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    const local = 3;
    _ = try ir.push(allocator, .{ .match_reserve = .{ .count = 4 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = local } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .Drop }, testRegion(2));
    _ = try ir.push(allocator, .{ .w_enter = .{ .start = testReg(0), .width = 3, .target = 14 } }, testRegion(3));
    _ = try ir.push(allocator, .{ .match_scrutinee = .{ .dst = testReg(0) } }, testRegion(4));
    const first = try ir.push(allocator, .{ .match_repeat_next = .{
        .src = testReg(0),
        .base = testReg(1),
        .len = 1,
        .chunk_dst = testReg(2),
        .target = Ir.unpatched_jump,
    } }, testRegion(5));
    _ = try ir.push(allocator, .{ .match_bind = .{ .op = .MatchBindOrCmp, .slot = local, .src = testReg(2) } }, testRegion(6));
    const head = ir.nextIndex();
    const next = try ir.push(allocator, .{ .match_repeat_next = .{
        .src = testReg(0),
        .base = testReg(1),
        .len = 1,
        .chunk_dst = testReg(2),
        .target = Ir.unpatched_jump,
    } }, testRegion(7));
    _ = try ir.push(allocator, .{ .match_cmp = .{ .reg = testReg(2), .kind = .slot, .arg = local } }, testRegion(8));
    _ = try ir.push(allocator, .{ .jump_back = .{ .op = .JumpBack, .target = head } }, testRegion(9));
    ir.patchJumpTarget(first);
    _ = try ir.push(allocator, .{ .none = .PushUnderscoreVar }, testRegion(10));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .SetLocal, .byte = local } }, testRegion(11));
    ir.patchJumpTarget(next);
    _ = try ir.push(allocator, .{ .byte = .{ .op = .MatchNullIfUnbound, .byte = local } }, testRegion(12));
    const ok = try ir.push(allocator, .{ .jump = .{ .op = .Jump, .target = Ir.unpatched_jump } }, testRegion(13));
    _ = try ir.push(allocator, .{ .none = .MatchFail }, testRegion(14));
    ir.patchJumpTarget(ok);
    _ = try ir.push(allocator, .{ .match_release = .{ .start = testReg(0), .count = 3 } }, testRegion(15));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(16));

    try ir.verify(allocator, 1);

    var liveness = try Liveness.analyze(allocator, &ir);
    defer liveness.deinit(allocator);

    try testing.expectEqual(slots(&.{}), liveness.deaths[1]);
    try testing.expectEqual(slots(&.{local}), liveness.deaths[12]);
}

fn testReg(n: u8) Ir.Reg {
    return @enumFromInt(n);
}
