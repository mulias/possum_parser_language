const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const runtime = @import("../runtime.zig");
const Chunk = runtime.Chunk;
const ChunkError = runtime.ChunkError;
const OpCode = runtime.OpCode;
pub const RangeLimitKind = runtime.RangeLimitKind;
pub const MatchCmpKind = runtime.MatchCmpKind;
pub const MatchCastKind = runtime.MatchCastKind;
pub const MatchTypeClass = runtime.MatchTypeClass;
pub const MatchCountMode = runtime.MatchCountMode;
pub const MatchEnd = runtime.MatchEnd;
pub const MatchBoundSide = runtime.MatchBoundSide;
const Region = @import("../region.zig").Region;
const StringTable = runtime.StringTable;

// Linear instruction list emitted by the compiler for a single function.
// Jumps reference instruction indices. Byte offsets, jump distances, and
// variable-length operand encodings are resolved when the instructions are
// written to a Chunk.
pub const Ir = struct {
    instructions: ArrayList(Insn) = .empty,
    // Set when writeTo fails with ShortOverflow, so the caller can report
    // where the oversized jump is.
    overflow_region: ?Region = null,
    // Set when verify fails, so the caller can report which instruction
    // failed.
    verify_failure: ?Index = null,

    pub const Index = u32;

    pub const unpatched_jump: Index = std.math.maxInt(Index);

    // A match register, numbered from the base of the window it is in.
    pub const Reg = enum(u8) { _ };

    pub const Insn = struct {
        operand: Operand,
        region: Region,
    };

    pub const Operand = union(enum) {
        none: OpCode,
        byte: struct { op: OpCode, byte: u8 },
        byte_pair: struct { op: OpCode, byte1: u8, region1: Region, byte2: u8, region2: Region },
        long: struct { op: OpCode, value: u32 },
        get_constant: u24,
        get_constant_mutable: u24,
        push_string: StringTable.Id,
        push_var: StringTable.Id,
        call_function_constant: u24,
        call_tail_function_constant: u24,
        jump: struct { op: OpCode, target: Index },
        jump_back: struct { op: OpCode, target: Index },
        // Match step operands. Registers are match window registers.
        // Semidet steps carry no fail target: on failure they jump to the
        // innermost open window's shared fail block, recorded on
        // MatchWindowEnter (w_enter).
        // MatchScrutinee (dst): copy the value under test from the stack top
        // into dst.
        match_scrutinee: struct { dst: Reg },
        // MatchSubScrutinee (dst, parent_src): copy a register of the
        // enclosing window into this window's dst.
        match_sub_scrutinee: struct { dst: Reg, parent_src: Reg },
        // MatchIterInit (cursor): reset a member scan cursor.
        match_iter_init: struct { cursor: Reg },
        // MatchBind (slot, src): copy src into a frame-local slot.
        match_bind: struct { slot: u8, src: Reg },
        // MatchElem (dst, src, index, from): det projection of src's
        // element at index, counted from either end.
        match_elem: struct { dst: Reg, src: Reg, index: u8, from: MatchEnd },
        // MatchSlice (dst, src, front, back): det copy of src without its
        // first `front` and last `back` elements or bytes.
        match_slice: struct { dst: Reg, src: Reg, front: u8, back: u8 },
        // MatchType (reg, class): semidet type test.
        match_type: struct { reg: Reg, class: MatchTypeClass },
        // MatchEval (reg): semidet — pop the evaluated value and compare it
        // against reg.
        match_eval: struct { reg: Reg },
        // MatchSubtractEval/MatchDivideEval (dst, src): semidet — pop an
        // evaluated number and write src minus or divided by it into dst.
        match_residual_eval: struct { op: OpCode, dst: Reg, src: Reg },
        // MatchMergeEval (dst, src, from): semidet — pop the merged known
        // parts and write the residual of src without them, stripped from
        // either end, into dst.
        match_merge_eval: struct { dst: Reg, src: Reg, from: MatchEnd },
        // MatchRepeatValue/MatchRepeatChunk (src, dst): semidet — pop the
        // evaluated repeat pattern (or count) and write the derived count
        // (or representative chunk) of src into dst.
        match_repeat_eval: struct { op: OpCode, src: Reg, dst: Reg },
        // MatchRangeBound (reg, side): semidet — pop the evaluated bound
        // and test reg against it as one end of a range.
        match_range_bound: struct { reg: Reg, side: MatchBoundSide },
        // MatchClaimSeed (dst, keys): det — a fresh claim array in dst
        // holding the key-list constant's keys.
        match_claim_seed: struct { dst: Reg, keys: u16 },
        // MatchClaimAdd (claim, key): det — append the key register to the
        // claim array.
        match_claim_add: struct { claim: Reg, key: Reg },
        // MatchClaimObject (claim, src): semidet — pop an evaluated object
        // part and claim each of its members against src.
        match_claim_object: struct { claim: Reg, src: Reg },
        // MatchWindowEnter (width, fail target): open a match register
        // window sized to width; the target is the window's shared fail
        // block, where every semidet step inside the window jumps on
        // failure (§ per-window failure continuation).
        w_enter: struct { width: u8, target: Index },
        // MatchCount (register, immediate count, mode): semidet size test.
        // Counts array elements, object members, or string bytes and
        // compares against the immediate.
        match_count: struct { reg: Reg, n: u8, mode: MatchCountMode },
        // MatchCmp (register, comparand kind, arg): semidet equality test.
        // kind selects the comparand — constant (arg = constant index),
        // slot (arg = bound local slot), or reg (arg = another scratch
        // register).
        match_cmp: struct { reg: Reg, kind: MatchCmpKind, arg: u16 },
        // MatchCast (dst, src, target type): semidet parse of src's string
        // bytes into dst as a number, boolean, or JSON document.
        match_cast: struct { dst: Reg, src: Reg, ty: MatchCastKind },
        // MatchStrEnd (reg, from, literal): semidet — reg's string starts
        // (front) or ends (back) with the literal constant.
        match_str_end: struct { reg: Reg, from: MatchEnd, literal: u16 },
        // MatchKey (dst, src, key): semidet — project src's member under
        // the key constant into dst.
        match_key: struct { dst: Reg, src: Reg, key: u16 },
        // MatchMergeBool (dst, src, static): semidet — the residual of a
        // boolean merge of src with the folded static constant, into dst.
        match_merge_bool: struct { dst: Reg, src: Reg, static: u16 },
        // MatchObjectRest (dst, src, keys): det — a fresh object of src's
        // members without the key-list constant's keys, into dst.
        match_object_rest: struct { dst: Reg, src: Reg, keys: u16 },
        // MatchMergeNum (dst, src, folded-constant sum, negate): the
        // residual of a number merge. negate flips src − sum to sum − src
        // for a leftover under an odd negation count.
        match_merge_num: struct { dst: Reg, src: Reg, constant: u16, negate: bool },
        // MatchClaimScan (key_dst, val_dst, src, cursor, claim): semidet
        // member search. Scans src's members from the cursor for the first
        // key not in the claim array register, projects its key and value,
        // and advances the cursor. Fails to the window on exhaustion. The
        // match's own claim happens later via MatchClaimAdd.
        match_claim_scan: struct { key_dst: Reg, val_dst: Reg, src: Reg, cursor: Reg, claim: Reg },
        // MatchClaimKey (key_dst, val_dst, src, claim): semidet member
        // probe by the popped known key (a string, runtime error otherwise).
        // Fails to the window when the key is absent or already in the claim
        // array; on success projects its key and value for the value window
        // and a following MatchClaimAdd.
        match_claim_key: struct { key_dst: Reg, val_dst: Reg, src: Reg, claim: Reg },
        // MatchClaimDoneCount (claim, src, target): object-repeat group-loop
        // head. `src` names the count register holding the target claim size —
        // the whole member count for an object repeat, or a count-derived size
        // for an inexact object-merge repeat. Jumps to the done target once the
        // claim array reaches that size (all groups claimed); otherwise falls
        // through to match one more group. A success branch, not a failure.
        match_claim_done: struct { claim: Reg, src: Reg, target: Index },
        // MatchClaimCount (src, pair_len, seed, count_dst): semidet object-
        // merge repeat count. count_dst = (members(src) - seed) / pair_len,
        // failing to the window when src is not an object, the seed exceeds
        // the member count, or the remainder is nonzero.
        match_claim_count: struct { src: Reg, pair_len: u8, seed: u8, count_dst: Reg },
        // MatchCountLoad (dst, pair_len, claim): semidet — pop the evaluated
        // count product and write the target claim size (the claim array's
        // current length + count * pair_len) into dst, failing on a negative
        // or non-integer count. The array must already be seeded.
        match_count_load: struct { dst: Reg, pair_len: u8, claim: Reg },
        // MatchClaimRest (dst, src, claim): det — a fresh object of src's
        // members whose keys are not in the claim array, its creator handle
        // into dst.
        match_claim_rest: struct { dst: Reg, src: Reg, claim: Reg },
        // MatchBound (reg, side, kind, arg): semidet one-ended range test.
        // An upper side tests value<=bound, a lower side bound<=value;
        // kind is const_elem (arg a constant index) or read (arg a bound
        // local slot). The range-value gate is carried by the comparison;
        // bind/global/eval bounds are split at compile time into MatchBind
        // / a constant / a call + MatchRangeBound, so none reach here.
        match_bound: struct { reg: Reg, side: MatchBoundSide, kind: RangeLimitKind, arg: u16 },
        // MatchRepeatRange (src, count dst, lower kind+arg, upper
        // kind+arg): semidet codepoint scan of src's string against the
        // range bounds, writing the codepoint count into dst. Bound kinds
        // are the non-evaluated range-bound subset (none/const/read).
        match_repeat_range: struct { op: OpCode, src: Reg, dst: Reg, lower_kind: RangeLimitKind, lower_arg: u16, upper_kind: RangeLimitKind, upper_arg: u16 },
        // MatchRepeatInit (src, chunk element length, count dst, base):
        // semidet array-repeat loop entry — array check and divisibility,
        // count = len / L into count_dst, base primed to -L so the first
        // MatchRepeatNext advances it to 0.
        match_repeat_init: struct { src: Reg, len: u8, count_dst: Reg, base: Reg },
        // MatchRepeatNext (src, base, chunk element length, chunk_dst):
        // loop head — advance base by L and jump to the done target when
        // the array is exhausted; otherwise materialize the chunk slice
        // src[base..base+L] into chunk_dst for the chunk sub-pattern.
        match_repeat_next: struct { src: Reg, base: Reg, len: u8, chunk_dst: Reg, target: Index },
        // MatchSpanInit (src, front cursor, end cursor): det span-template
        // loop entry — front = 0, end = src's byte length (string) or
        // element count (array). src's type is fixed by the preceding
        // MatchType.
        match_span_init: struct { src: Reg, front: Reg, end: Reg },
        // MatchSpanRest (dst, src, front cursor, end cursor): det — the
        // span [front..end) into dst: a string substring (InputSubstring
        // range reuse else copy) or a fresh array slice, the solvable's raw
        // range.
        match_span_rest: struct { dst: Reg, src: Reg, front: Reg, end: Reg },
        // MatchSpanChunk (dst, src, cursor, opposite cursor, from,
        // length): semidet — slice a fixed-length array chunk at the cursor
        // (forward [cursor..cursor+len) from the front, else
        // [cursor-len..cursor)), failing if it does not fit before the
        // opposite cursor, materialize it as a fresh array into dst, and
        // advance/retreat the cursor. A structural array-merge part; a
        // child window matches dst.
        match_span_chunk: struct { dst: Reg, src: Reg, cursor: Reg, opp: Reg, from: MatchEnd, len: u8 },
        // MatchStrLit (src, cursor, opposite cursor, from, literal
        // constant): semidet — compare the constant's bytes at the cursor
        // (forward [front..front+len) from the front, else [end-len..end)),
        // failing if they don't fit before the opposite cursor or differ,
        // then advance/retreat the cursor.
        match_str_lit: struct { src: Reg, cursor: Reg, opp: Reg, from: MatchEnd, constant: u16 },
        // MatchSpanVal (src, cursor, opposite cursor, from): semidet —
        // pop the evaluated segment value off the stack and compare/advance
        // by its runtime length: a string chomp (stringified, like
        // MatchStrLit) or an element-wise array compare at the cursor.
        match_span_val: struct { src: Reg, cursor: Reg, opp: Reg, from: MatchEnd },
        // MatchStrChar (dst, src, cursor, opposite cursor, from): semidet —
        // decode one codepoint at the cursor (forward lead-byte length;
        // back continuation walk landing exactly), materialize it as a
        // string into dst, and advance/retreat. The range test follows
        // against dst.
        match_str_char: struct { dst: Reg, src: Reg, cursor: Reg, opp: Reg, from: MatchEnd },
    };

    pub fn deinit(self: *Ir, allocator: Allocator) void {
        self.instructions.deinit(allocator);
    }

    pub fn nextIndex(self: *Ir) Index {
        return @intCast(self.instructions.items.len);
    }

    pub fn push(self: *Ir, allocator: Allocator, operand: Operand, region: Region) !Index {
        const index = self.nextIndex();
        try self.instructions.append(allocator, .{ .operand = operand, .region = region });
        return index;
    }

    // Rewrite the constant push at `index` to push a mutable copy. The
    // compiler only knows a container constant will be mutated by inserts
    // after the push is emitted.
    pub fn patchConstantMutable(self: *Ir, index: Index) void {
        const insn = &self.instructions.items[index];
        const idx = insn.operand.get_constant;
        insn.operand = .{ .get_constant_mutable = idx };
    }

    // Rewrite calls into their tail variants when the frame runs nothing
    // after the callee returns: the call's fallthrough, following
    // unconditional jumps, is End. The compiler emits every call in its
    // non-tail form and marks tail calls here, once the function's shape is
    // final. Run after all jumps are patched.
    pub fn markTailCalls(self: *Ir) void {
        const insns = self.instructions.items;
        for (insns, 0..) |*insn, i| {
            switch (insn.operand) {
                .byte => |*b| {
                    const tail_op: OpCode = switch (b.op) {
                        .CallFunction => .CallTailFunction,
                        .CallFunctionLocal => .CallTailFunctionLocal,
                        else => continue,
                    };
                    if (fallsThroughToEnd(insns, i + 1)) b.op = tail_op;
                },
                .call_function_constant => |idx| {
                    if (fallsThroughToEnd(insns, i + 1)) {
                        insn.operand = .{ .call_tail_function_constant = idx };
                    }
                },
                else => {},
            }
        }
    }

    // Whether execution reaching `start` runs only unconditional forward
    // jumps before ending the frame.
    fn fallsThroughToEnd(insns: []const Insn, start: usize) bool {
        var i = start;
        while (i < insns.len) {
            switch (insns[i].operand) {
                .none => |op| return op == .End,
                .jump => |j| {
                    if (j.op != .Jump) return false;
                    i = j.target;
                },
                else => return false,
            }
        }
        return false;
    }

    // Point the jump at `index` to the next instruction to be emitted.
    pub fn patchJumpTarget(self: *Ir, index: Index) void {
        const insn = &self.instructions.items[index];
        const target = switch (insn.operand) {
            .jump => |*j| &j.target,
            .w_enter => |*m| &m.target,
            .match_repeat_next => |*m| &m.target,
            .match_claim_done => |*m| &m.target,
            else => unreachable,
        };
        std.debug.assert(target.* == unpatched_jump);
        target.* = self.nextIndex();
    }

    // Set the width of the MatchWindowEnter at `index`, known only once
    // every step in the window has taken its registers.
    pub fn patchWindowWidth(self: *Ir, index: Index, width: u8) void {
        self.instructions.items[index].operand.w_enter.width = width;
    }

    pub fn lastByteRegion(self: *Ir) Region {
        const insn = self.instructions.getLast();
        return switch (insn.operand) {
            .byte_pair => |b| b.region2,
            else => insn.region,
        };
    }

    pub fn writeTo(self: *Ir, allocator: Allocator, chunk: *Chunk) !void {
        const insns = self.instructions.items;

        const offsets = try allocator.alloc(u32, insns.len + 1);
        defer allocator.free(offsets);

        var offset: u32 = 0;
        for (insns, 0..) |insn, i| {
            offsets[i] = offset;
            offset += byteLength(insn.operand);
        }
        offsets[insns.len] = offset;

        for (insns, 0..) |insn, i| {
            const region = insn.region;
            const insn_op = operandOp(insn.operand);
            switch (insn.operand) {
                .none => |op| try chunk.writeOp(allocator, op, region),
                .byte => |b| {
                    try chunk.writeOp(allocator, b.op, region);
                    try chunk.write(allocator, b.byte, region);
                },
                .byte_pair => |b| {
                    try chunk.writeOp(allocator, b.op, region);
                    try chunk.write(allocator, b.byte1, b.region1);
                    try chunk.write(allocator, b.byte2, b.region2);
                },
                .long => |l| {
                    try chunk.writeOp(allocator, l.op, region);
                    try chunk.writeLong(allocator, l.value, region);
                },
                .get_constant => |idx| try writeIndexed(chunk, allocator, idx, .GetConstant, .GetConstant2, .GetConstant3, region),
                .get_constant_mutable => |idx| try writeIndexed(chunk, allocator, idx, .GetConstantMutable, .GetConstantMutable2, .GetConstantMutable3, region),
                .push_string => |sid| try writeSid(chunk, allocator, sid, .PushString, .PushString2, .PushString3, .PushString4, region),
                .push_var => |sid| try writeSid(chunk, allocator, sid, .PushVar, .PushVar2, .PushVar3, .PushVar4, region),
                .call_function_constant => |idx| try writeIndexed(chunk, allocator, idx, .CallFunctionConstant, .CallFunctionConstant2, .CallFunctionConstant3, region),
                .call_tail_function_constant => |idx| try writeIndexed(chunk, allocator, idx, .CallTailFunctionConstant, .CallTailFunctionConstant2, .CallTailFunctionConstant3, region),
                .jump => |j| {
                    std.debug.assert(j.target != unpatched_jump);
                    std.debug.assert(j.target > i);
                    const distance = offsets[j.target] - (offsets[i] + 3);
                    try self.writeJumpOperand(chunk, allocator, j.op, distance, region);
                },
                .jump_back => |j| {
                    std.debug.assert(j.target <= i);
                    const distance = (offsets[i] + 3) - offsets[j.target];
                    try self.writeJumpOperand(chunk, allocator, j.op, distance, region);
                },
                .match_scrutinee => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                },
                .match_sub_scrutinee => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.parent_src), region);
                },
                .match_iter_init => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                },
                .match_bind => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, m.slot, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                },
                .match_elem => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, m.index, region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                },
                .match_slice => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, m.front, region);
                    try chunk.write(allocator, m.back, region);
                },
                .match_type => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, @intFromEnum(m.class), region);
                },
                .match_eval => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                },
                .match_residual_eval => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                },
                .match_merge_eval => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                },
                .match_repeat_eval => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                },
                .match_range_bound => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, @intFromEnum(m.side), region);
                },
                .match_claim_seed => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.writeShort(allocator, m.keys, region);
                },
                .match_claim_add => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                    try chunk.write(allocator, @intFromEnum(m.key), region);
                },
                .match_claim_object => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                },
                .match_str_end => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                    try chunk.writeShort(allocator, m.literal, region);
                },
                .match_key => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.writeShort(allocator, m.key, region);
                },
                .match_merge_bool => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.writeShort(allocator, m.static, region);
                },
                .match_object_rest => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.writeShort(allocator, m.keys, region);
                },
                .w_enter => |m| {
                    std.debug.assert(m.target != unpatched_jump);
                    std.debug.assert(m.target > i);
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, m.width, region);
                    const insn_len = byteLength(insn.operand);
                    const distance = offsets[m.target] - (offsets[i] + insn_len);
                    try self.writeShortDistance(chunk, allocator, distance, region);
                },
                .match_count => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, m.n, region);
                    try chunk.write(allocator, @intFromEnum(m.mode), region);
                },
                .match_cmp => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, @intFromEnum(m.kind), region);
                    try chunk.writeShort(allocator, m.arg, region);
                },
                .match_cast => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.ty), region);
                },
                .match_merge_num => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.writeShort(allocator, m.constant, region);
                    try chunk.write(allocator, @intFromBool(m.negate), region);
                },
                .match_claim_scan => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.key_dst), region);
                    try chunk.write(allocator, @intFromEnum(m.val_dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                },
                .match_claim_key => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.key_dst), region);
                    try chunk.write(allocator, @intFromEnum(m.val_dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                },
                .match_claim_done => |m| {
                    std.debug.assert(m.target != unpatched_jump);
                    std.debug.assert(m.target > i);
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    const insn_len = byteLength(insn.operand);
                    const distance = offsets[m.target] - (offsets[i] + insn_len);
                    try self.writeShortDistance(chunk, allocator, distance, region);
                },
                .match_claim_count => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, m.pair_len, region);
                    try chunk.write(allocator, m.seed, region);
                    try chunk.write(allocator, @intFromEnum(m.count_dst), region);
                },
                .match_count_load => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, m.pair_len, region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                },
                .match_claim_rest => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.claim), region);
                },
                .match_bound => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.reg), region);
                    try chunk.write(allocator, @intFromEnum(m.side), region);
                    try chunk.write(allocator, @intFromEnum(m.kind), region);
                    try chunk.writeShort(allocator, m.arg, region);
                },
                .match_repeat_range => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.lower_kind), region);
                    try chunk.writeShort(allocator, m.lower_arg, region);
                    try chunk.write(allocator, @intFromEnum(m.upper_kind), region);
                    try chunk.writeShort(allocator, m.upper_arg, region);
                },
                .match_repeat_init => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, m.len, region);
                    try chunk.write(allocator, @intFromEnum(m.count_dst), region);
                    try chunk.write(allocator, @intFromEnum(m.base), region);
                },
                .match_repeat_next => |m| {
                    std.debug.assert(m.target != unpatched_jump);
                    std.debug.assert(m.target > i);
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.base), region);
                    try chunk.write(allocator, m.len, region);
                    try chunk.write(allocator, @intFromEnum(m.chunk_dst), region);
                    const insn_len = byteLength(insn.operand);
                    const distance = offsets[m.target] - (offsets[i] + insn_len);
                    try self.writeShortDistance(chunk, allocator, distance, region);
                },
                .match_span_init => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.front), region);
                    try chunk.write(allocator, @intFromEnum(m.end), region);
                },
                .match_span_rest => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.front), region);
                    try chunk.write(allocator, @intFromEnum(m.end), region);
                },
                .match_span_chunk => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                    try chunk.write(allocator, @intFromEnum(m.opp), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                    try chunk.write(allocator, m.len, region);
                },
                .match_str_lit => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                    try chunk.write(allocator, @intFromEnum(m.opp), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                    try chunk.writeShort(allocator, m.constant, region);
                },
                .match_span_val => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                    try chunk.write(allocator, @intFromEnum(m.opp), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                },
                .match_str_char => |m| {
                    try chunk.writeOp(allocator, insn_op, region);
                    try chunk.write(allocator, @intFromEnum(m.dst), region);
                    try chunk.write(allocator, @intFromEnum(m.src), region);
                    try chunk.write(allocator, @intFromEnum(m.cursor), region);
                    try chunk.write(allocator, @intFromEnum(m.opp), region);
                    try chunk.write(allocator, @intFromEnum(m.from), region);
                },
            }
        }
    }

    fn writeShortDistance(self: *Ir, chunk: *Chunk, allocator: Allocator, distance: u32, region: Region) !void {
        if (distance > std.math.maxInt(u16)) {
            self.overflow_region = region;
            return ChunkError.ShortOverflow;
        }
        try chunk.writeShort(allocator, @intCast(distance), region);
    }

    fn writeJumpOperand(self: *Ir, chunk: *Chunk, allocator: Allocator, op: OpCode, distance: u32, region: Region) !void {
        if (distance > std.math.maxInt(u16)) {
            self.overflow_region = region;
            return ChunkError.ShortOverflow;
        }
        try chunk.writeOp(allocator, op, region);
        try chunk.writeShort(allocator, @intCast(distance), region);
    }

    fn writeSid(chunk: *Chunk, allocator: Allocator, id: StringTable.Id, op1: OpCode, op2: OpCode, op3: OpCode, op4: OpCode, region: Region) !void {
        const sid = @intFromEnum(id);
        if (sid <= 0xFF) {
            try chunk.writeOp(allocator, op1, region);
            try chunk.write(allocator, @intCast(sid), region);
        } else if (sid <= 0xFFFF) {
            try chunk.writeOp(allocator, op2, region);
            try chunk.writeShort(allocator, @intCast(sid), region);
        } else if (sid <= 0xFFFFFF) {
            try chunk.writeOp(allocator, op3, region);
            try chunk.writeMedium(allocator, @intCast(sid), region);
        } else {
            try chunk.writeOp(allocator, op4, region);
            try chunk.writeLong(allocator, sid, region);
        }
    }

    fn writeIndexed(chunk: *Chunk, allocator: Allocator, idx: u24, op1: OpCode, op2: OpCode, op3: OpCode, region: Region) !void {
        if (idx <= 0xFF) {
            try chunk.writeOp(allocator, op1, region);
            try chunk.write(allocator, @intCast(idx), region);
        } else if (idx <= 0xFFFF) {
            try chunk.writeOp(allocator, op2, region);
            try chunk.writeShort(allocator, @intCast(idx), region);
        } else {
            try chunk.writeOp(allocator, op3, region);
            try chunk.writeMedium(allocator, idx, region);
        }
    }

    fn byteLength(operand: Operand) u32 {
        return switch (operand) {
            .none => 1,
            .byte => 2,
            .byte_pair => 3,
            .long => 5,
            .get_constant,
            .get_constant_mutable,
            .call_function_constant,
            .call_tail_function_constant,
            => |idx| indexedByteLength(idx),
            .push_string, .push_var => |sid| sidByteLength(sid),
            .jump, .jump_back => 3,
            .match_scrutinee => 2,
            .match_sub_scrutinee => 3,
            .match_iter_init => 2,
            .match_bind => 3,
            .match_elem => 5,
            .match_slice => 5,
            .match_type => 3,
            .match_eval => 2,
            .match_residual_eval => 3,
            .match_merge_eval => 4,
            .match_repeat_eval => 3,
            .match_range_bound => 3,
            .match_claim_seed => 4,
            .match_claim_add => 3,
            .match_claim_object => 3,
            .match_str_end => 5,
            .match_key => 5,
            .match_merge_bool => 5,
            .match_object_rest => 5,
            .w_enter => 4,
            .match_count => 4,
            .match_cmp => 5,
            .match_cast => 4,
            .match_merge_num => 6,
            .match_claim_scan => 6,
            .match_claim_key => 5,
            .match_claim_done => 5,
            .match_claim_count => 5,
            .match_count_load => 4,
            .match_claim_rest => 4,
            .match_bound => 6,
            .match_repeat_range => 9,
            .match_repeat_init => 5,
            .match_repeat_next => 7,
            .match_span_init => 4,
            .match_span_rest => 5,
            .match_span_chunk => 7,
            .match_str_lit => 7,
            .match_span_val => 5,
            .match_str_char => 6,
        };
    }

    fn indexedByteLength(idx: u24) u32 {
        if (idx <= 0xFF) return 2;
        if (idx <= 0xFFFF) return 3;
        return 4;
    }

    fn sidByteLength(id: StringTable.Id) u32 {
        const sid = @intFromEnum(id);
        if (sid <= 0xFF) return 2;
        if (sid <= 0xFFFF) return 3;
        if (sid <= 0xFFFFFF) return 4;
        return 5;
    }

    pub const VerifyError = error{
        StackUnderflow,
        StackDepthMismatch,
        UnreachableInstruction,
        UnpatchedJumpTarget,
        InvalidJumpTarget,
        OperandKindMismatch,
        UnverifiableOp,
        LocalSlotOutOfRange,
        RegisterOutsideWindow,
        MissingEnd,
    };

    // Check that the instruction list is well formed before serializing it:
    // every instruction is reachable, jumps are patched and land in bounds,
    // no op pops more than the stack holds, stack depth agrees wherever two
    // paths join, local slot reads stay inside the frame, match registers
    // stay inside their window, and no path falls off the end of the
    // function. `entry_depth` is the number of stack values in the frame at
    // entry: the function itself plus its arguments. On failure
    // `verify_failure` holds the offending instruction index.
    pub fn verify(self: *Ir, allocator: Allocator, entry_depth: u32) (Allocator.Error || VerifyError)!void {
        const insns = self.instructions.items;

        if (insns.len == 0) return self.verifyFail(0, VerifyError.MissingEnd);

        try self.verifyRegisters(allocator);

        const depths = try allocator.alloc(?u32, insns.len);
        defer allocator.free(depths);
        @memset(depths, null);
        depths[0] = entry_depth;

        for (insns, 0..) |insn, i| {
            const index: Index = @intCast(i);
            const depth = depths[i] orelse return self.verifyFail(index, VerifyError.UnreachableInstruction);
            const op = operandOp(insn.operand);

            if (localSlotOperand(op, insn.operand)) |slot| {
                // The value for slot N sits N + 1 above the function elem.
                if (slot + 2 > depth) return self.verifyFail(index, VerifyError.LocalSlotOutOfRange);
            }

            switch (op.stackEffect()) {
                .fixed => |effect| {
                    switch (insn.operand) {
                        .jump, .jump_back => return self.verifyFail(index, VerifyError.OperandKindMismatch),
                        else => {},
                    }
                    const next = try self.applyEffect(index, depth, effect);
                    try self.flowTo(depths, index, i + 1, next);
                },
                .call => {
                    const arg_count: u32 = switch (insn.operand) {
                        .byte => |b| b.byte,
                        else => return self.verifyFail(index, VerifyError.OperandKindMismatch),
                    };
                    const next = try self.applyEffect(index, depth, .{ .pops = arg_count + 1, .pushes = 1 });
                    try self.flowTo(depths, index, i + 1, next);
                },
                .branch => |branch| {
                    const forward_target: ?Index = switch (insn.operand) {
                        .jump => |j| j.target,
                        .w_enter => |m| m.target,
                        .match_repeat_next => |m| m.target,
                        .match_claim_done => |m| m.target,
                        .jump_back => null,
                        else => return self.verifyFail(index, VerifyError.OperandKindMismatch),
                    };
                    const target: Index = if (forward_target) |t| target: {
                        if (t == unpatched_jump) return self.verifyFail(index, VerifyError.UnpatchedJumpTarget);
                        if (t <= index or t >= insns.len) return self.verifyFail(index, VerifyError.InvalidJumpTarget);
                        break :target t;
                    } else target: {
                        const j = insn.operand.jump_back;
                        if (j.target > index) return self.verifyFail(index, VerifyError.InvalidJumpTarget);
                        break :target j.target;
                    };
                    const jump_depth = try self.applyEffect(index, depth, branch.jump);
                    try self.flowTo(depths, index, target, jump_depth);
                    if (branch.fallthrough) |effect| {
                        const next = try self.applyEffect(index, depth, effect);
                        try self.flowTo(depths, index, i + 1, next);
                    }
                },
                .terminal => {
                    if (depth < 1) return self.verifyFail(index, VerifyError.StackUnderflow);
                },
                .unknown => return self.verifyFail(index, VerifyError.UnverifiableOp),
            }
        }
    }

    // Every match register operand must be below the width of the window it
    // names. A forward walk tracks open windows the way matchFailTargets
    // does: a window opens at its MatchWindowEnter and closes at its fail
    // block.
    fn verifyRegisters(self: *Ir, allocator: Allocator) (Allocator.Error || VerifyError)!void {
        const Window = struct { fail: Index, width: u8 };
        var windows = ArrayList(Window).empty;
        defer windows.deinit(allocator);
        for (self.instructions.items, 0..) |insn, i| {
            const index: Index = @intCast(i);
            while (windows.items.len > 0 and windows.getLast().fail == index) _ = windows.pop();
            if (!regArgFits(insn.operand)) return self.verifyFail(index, VerifyError.RegisterOutsideWindow);
            const regs = regOperands(insn.operand);
            if (regs.len > 0) {
                const window = windows.getLastOrNull() orelse return self.verifyFail(index, VerifyError.RegisterOutsideWindow);
                for (regs.slice()) |reg| {
                    if (@intFromEnum(reg) >= window.width) return self.verifyFail(index, VerifyError.RegisterOutsideWindow);
                }
            }
            switch (insn.operand) {
                .w_enter => |m| try windows.append(allocator, .{ .fail = m.target, .width = m.width }),
                .match_sub_scrutinee => |m| {
                    if (windows.items.len < 2) return self.verifyFail(index, VerifyError.RegisterOutsideWindow);
                    const parent = windows.items[windows.items.len - 2];
                    if (@intFromEnum(m.parent_src) >= parent.width) return self.verifyFail(index, VerifyError.RegisterOutsideWindow);
                },
                else => {},
            }
        }
    }

    pub const RegOperands = struct {
        buf: [5]Reg = undefined,
        len: u8 = 0,

        fn of(regs: []const Reg) RegOperands {
            var operands = RegOperands{ .len = @intCast(regs.len) };
            @memcpy(operands.buf[0..regs.len], regs);
            return operands;
        }

        pub fn slice(self: *const RegOperands) []const Reg {
            return self.buf[0..self.len];
        }
    };

    // Whether a register-kind MatchCmp's u16 arg fits in a register number,
    // which regOperands requires.
    fn regArgFits(operand: Operand) bool {
        return switch (operand) {
            .match_cmp => |m| m.kind != .reg or m.arg <= std.math.maxInt(u8),
            else => true,
        };
    }

    // The match registers an instruction names in its own window.
    // MatchSubScrutinee's parent_src names a register of the enclosing
    // window instead, so it is not listed. A register-kind MatchCmp's arg
    // must fit in a byte (regArgFits).
    pub fn regOperands(operand: Operand) RegOperands {
        return switch (operand) {
            .none,
            .byte,
            .byte_pair,
            .long,
            .get_constant,
            .get_constant_mutable,
            .push_string,
            .push_var,
            .call_function_constant,
            .call_tail_function_constant,
            .jump,
            .jump_back,
            .w_enter,
            => .{},
            .match_scrutinee => |m| RegOperands.of(&.{m.dst}),
            .match_sub_scrutinee => |m| RegOperands.of(&.{m.dst}),
            .match_iter_init => |m| RegOperands.of(&.{m.cursor}),
            .match_bind => |m| RegOperands.of(&.{m.src}),
            .match_elem => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_slice => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_type => |m| RegOperands.of(&.{m.reg}),
            .match_eval => |m| RegOperands.of(&.{m.reg}),
            .match_residual_eval => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_merge_eval => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_repeat_eval => |m| RegOperands.of(&.{ m.src, m.dst }),
            .match_range_bound => |m| RegOperands.of(&.{m.reg}),
            .match_claim_seed => |m| RegOperands.of(&.{m.dst}),
            .match_claim_add => |m| RegOperands.of(&.{ m.claim, m.key }),
            .match_claim_object => |m| RegOperands.of(&.{ m.claim, m.src }),
            .match_count => |m| RegOperands.of(&.{m.reg}),
            .match_cmp => |m| switch (m.kind) {
                .reg => RegOperands.of(&.{ m.reg, @enumFromInt(m.arg) }),
                .constant, .slot => RegOperands.of(&.{m.reg}),
            },
            .match_cast => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_str_end => |m| RegOperands.of(&.{m.reg}),
            .match_key => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_merge_bool => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_object_rest => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_merge_num => |m| RegOperands.of(&.{ m.dst, m.src }),
            .match_claim_scan => |m| RegOperands.of(&.{ m.key_dst, m.val_dst, m.src, m.cursor, m.claim }),
            .match_claim_key => |m| RegOperands.of(&.{ m.key_dst, m.val_dst, m.src, m.claim }),
            .match_claim_done => |m| RegOperands.of(&.{ m.claim, m.src }),
            .match_claim_count => |m| RegOperands.of(&.{ m.src, m.count_dst }),
            .match_count_load => |m| RegOperands.of(&.{ m.dst, m.claim }),
            .match_claim_rest => |m| RegOperands.of(&.{ m.dst, m.src, m.claim }),
            .match_bound => |m| RegOperands.of(&.{m.reg}),
            .match_repeat_range => |m| RegOperands.of(&.{ m.src, m.dst }),
            .match_repeat_init => |m| RegOperands.of(&.{ m.src, m.count_dst, m.base }),
            .match_repeat_next => |m| RegOperands.of(&.{ m.src, m.base, m.chunk_dst }),
            .match_span_init => |m| RegOperands.of(&.{ m.src, m.front, m.end }),
            .match_span_rest => |m| RegOperands.of(&.{ m.dst, m.src, m.front, m.end }),
            .match_span_chunk => |m| RegOperands.of(&.{ m.dst, m.src, m.cursor, m.opp }),
            .match_str_lit => |m| RegOperands.of(&.{ m.src, m.cursor, m.opp }),
            .match_span_val => |m| RegOperands.of(&.{ m.src, m.cursor, m.opp }),
            .match_str_char => |m| RegOperands.of(&.{ m.dst, m.src, m.cursor, m.opp }),
        };
    }

    fn applyEffect(self: *Ir, index: Index, depth: u32, effect: OpCode.StackEffect.PopPush) VerifyError!u32 {
        if (depth < effect.pops) return self.verifyFail(index, VerifyError.StackUnderflow);
        return depth - effect.pops + effect.pushes;
    }

    fn flowTo(self: *Ir, depths: []?u32, from: Index, to: usize, depth: u32) VerifyError!void {
        if (to >= depths.len) return self.verifyFail(from, VerifyError.MissingEnd);
        if (depths[to]) |existing| {
            if (existing != depth) return self.verifyFail(from, VerifyError.StackDepthMismatch);
        } else {
            depths[to] = depth;
        }
    }

    fn verifyFail(self: *Ir, index: Index, err: VerifyError) VerifyError {
        self.verify_failure = index;
        return err;
    }

    pub fn operandOp(operand: Operand) OpCode {
        return switch (operand) {
            .none => |op| op,
            .byte => |b| b.op,
            .byte_pair => |b| b.op,
            .long => |l| l.op,
            .get_constant => .GetConstant,
            .get_constant_mutable => .GetConstantMutable,
            .push_string => .PushString,
            .push_var => .PushVar,
            .call_function_constant => .CallFunctionConstant,
            .call_tail_function_constant => .CallTailFunctionConstant,
            .jump => |j| j.op,
            .jump_back => |j| j.op,
            .w_enter => .MatchWindowEnter,
            .match_scrutinee => .MatchScrutinee,
            .match_sub_scrutinee => .MatchSubScrutinee,
            .match_iter_init => .MatchIterInit,
            .match_bind => .MatchBind,
            .match_elem => .MatchElem,
            .match_slice => .MatchSlice,
            .match_type => .MatchType,
            .match_eval => .MatchEval,
            .match_residual_eval => |m| m.op,
            .match_merge_eval => .MatchMergeEval,
            .match_repeat_eval => |m| m.op,
            .match_range_bound => .MatchRangeBound,
            .match_claim_seed => .MatchClaimSeed,
            .match_claim_add => .MatchClaimAdd,
            .match_claim_object => .MatchClaimObject,
            .match_str_end => .MatchStrEnd,
            .match_key => .MatchKey,
            .match_merge_bool => .MatchMergeBool,
            .match_object_rest => .MatchObjectRest,
            .match_count => .MatchCount,
            .match_cmp => .MatchCmp,
            .match_cast => .MatchCast,
            .match_merge_num => .MatchMergeNum,
            .match_claim_scan => .MatchClaimScan,
            .match_claim_key => .MatchClaimKey,
            .match_claim_done => .MatchClaimDoneCount,
            .match_claim_count => .MatchClaimCount,
            .match_count_load => .MatchCountLoad,
            .match_claim_rest => .MatchClaimRest,
            .match_bound => .MatchBound,
            .match_repeat_range => |m| m.op,
            .match_repeat_init => .MatchRepeatInit,
            .match_repeat_next => .MatchRepeatNext,
            .match_span_init => .MatchSpanInit,
            .match_span_rest => .MatchSpanRest,
            .match_span_chunk => .MatchSpanChunk,
            .match_str_lit => .MatchStrLit,
            .match_span_val => .MatchSpanVal,
            .match_str_char => .MatchStrChar,
        };
    }

    pub fn localSlotOperand(op: OpCode, operand: Operand) ?u32 {
        return switch (op) {
            .CallFunctionLocal,
            .CallTailFunctionLocal,
            .CaptureLocal,
            .GetLocal,
            .GetLocalMove,
            => switch (operand) {
                .byte => |b| b.byte,
                else => null,
            },
            else => null,
        };
    }

    // The local slot an instruction overwrites without reading its previous
    // value, if any. Match scratch registers live on the match register
    // stack, not the frame, so only SetLocal and BindLocal target a frame
    // slot here.
    pub fn localSlotDefOperand(op: OpCode, operand: Operand) ?u32 {
        return switch (op) {
            .BindLocal, .SetLocal => switch (operand) {
                .byte => |b| b.byte,
                else => null,
            },
            else => null,
        };
    }

    // For each instruction, the IR index of the fail block it jumps to on
    // failure, or unpatched_jump for instructions that don't fail to a
    // window. A forward walk tracks open windows: MatchWindowEnter pushes
    // its fail target and it is popped once the walk reaches that fail
    // block, so a window-failing op (and a MatchRefail cascading out of a
    // just-closed child) resolves to the innermost still-open window.
    pub fn matchFailTargets(self: *const Ir, allocator: Allocator) Allocator.Error![]Index {
        const insns = self.instructions.items;
        const targets = try allocator.alloc(Index, insns.len);
        @memset(targets, unpatched_jump);
        var stack = ArrayList(Index).empty;
        defer stack.deinit(allocator);
        for (insns, 0..) |insn, i| {
            const index: Index = @intCast(i);
            while (stack.items.len > 0 and stack.getLast() == index) _ = stack.pop();
            const op = operandOp(insn.operand);
            if (op == .MatchWindowEnter) {
                try stack.append(allocator, insn.operand.w_enter.target);
            } else if (op.failsToWindow() and stack.items.len > 0) {
                targets[i] = stack.getLast();
            }
        }
        return targets;
    }
};

const testing = std.testing;

fn testRegion(n: usize) Region {
    return Region.new(n, n + 1);
}

test "simple ops and byte operands" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 7 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .byte_pair = .{
        .op = .ParseCodepointRange,
        .byte1 = 'a',
        .region1 = testRegion(2),
        .byte2 = 'z',
        .region2 = testRegion(3),
    } }, testRegion(1));
    _ = try ir.push(allocator, .{ .long = .{ .op = .AssertParamTypes4, .value = 0x01020304 } }, testRegion(4));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(5));

    var chunk = Chunk{ .source_region = testRegion(0) };
    defer chunk.deinit(allocator);
    try ir.writeTo(allocator, &chunk);

    try testing.expectEqualSlices(u8, &[_]u8{
        @intFromEnum(OpCode.Merge),
        @intFromEnum(OpCode.GetLocal),
        7,
        @intFromEnum(OpCode.ParseCodepointRange),
        'a',
        'z',
        @intFromEnum(OpCode.AssertParamTypes4),
        0x01,
        0x02,
        0x03,
        0x04,
        @intFromEnum(OpCode.End),
    }, chunk.code.items);

    try testing.expectEqual(testRegion(2), chunk.regions.items[4]);
    try testing.expectEqual(testRegion(3), chunk.regions.items[5]);
}

test "indexed operands choose the shortest encoding" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .get_constant = 0x05 }, testRegion(0));
    _ = try ir.push(allocator, .{ .get_constant = 0x1234 }, testRegion(1));
    _ = try ir.push(allocator, .{ .get_constant = 0x123456 }, testRegion(2));
    _ = try ir.push(allocator, .{ .call_function_constant = 0x02 }, testRegion(4));
    _ = try ir.push(allocator, .{ .call_tail_function_constant = 0x123456 }, testRegion(5));

    var chunk = Chunk{ .source_region = testRegion(0) };
    defer chunk.deinit(allocator);
    try ir.writeTo(allocator, &chunk);

    try testing.expectEqualSlices(u8, &[_]u8{
        @intFromEnum(OpCode.GetConstant),
        0x05,
        @intFromEnum(OpCode.GetConstant2),
        0x12,
        0x34,
        @intFromEnum(OpCode.GetConstant3),
        0x12,
        0x34,
        0x56,
        @intFromEnum(OpCode.CallFunctionConstant),
        0x02,
        @intFromEnum(OpCode.CallTailFunctionConstant3),
        0x12,
        0x34,
        0x56,
    }, chunk.code.items);
}

test "jump distances are resolved from instruction indices" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // Mirror of the `or` emission pattern:
    //   SetInputMark; <left>; Or -> after; <right>; after:
    _ = try ir.push(allocator, .{ .none = .SetInputMark }, testRegion(0));
    const loop_start = ir.nextIndex();
    _ = try ir.push(allocator, .{ .get_constant = 0x1234 }, testRegion(1));
    const jump = try ir.push(allocator, .{ .jump = .{ .op = .Or, .target = Ir.unpatched_jump } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(3));
    _ = try ir.push(allocator, .{ .jump_back = .{ .op = .JumpBack, .target = loop_start } }, testRegion(4));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(5));

    var chunk = Chunk{ .source_region = testRegion(0) };
    defer chunk.deinit(allocator);
    try ir.writeTo(allocator, &chunk);

    // Byte layout:
    //   0: SetInputMark
    //   1: GetConstant2 (3 bytes)
    //   4: Or +4 (target byte 11)
    //   7: Merge
    //   8: JumpBack -10 (target byte 1)
    //  11: End
    try testing.expectEqualSlices(u8, &[_]u8{
        @intFromEnum(OpCode.SetInputMark),
        @intFromEnum(OpCode.GetConstant2),
        0x12,
        0x34,
        @intFromEnum(OpCode.Or),
        0x00,
        0x04,
        @intFromEnum(OpCode.Merge),
        @intFromEnum(OpCode.JumpBack),
        0x00,
        0x0A,
        @intFromEnum(OpCode.End),
    }, chunk.code.items);
}

test "markTailCalls rewrites calls that fall through to End" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .CallFunction, .byte = 1 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(2));

    ir.markTailCalls();

    try testing.expectEqual(OpCode.CallTailFunction, ir.instructions.items[1].operand.byte.op);
}

test "markTailCalls rewrites local and constant call forms" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // Conditional shape: each branch's call reaches End, the then-branch
    // through an unconditional Jump.
    _ = try ir.push(allocator, .{ .none = .SetInputMark }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .ParseCodepoint }, testRegion(1));
    const cond = try ir.push(allocator, .{ .jump = .{ .op = .ConditionalThen, .target = Ir.unpatched_jump } }, testRegion(2));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .CallFunctionLocal, .byte = 0 } }, testRegion(3));
    const then_done = try ir.push(allocator, .{ .jump = .{ .op = .Jump, .target = Ir.unpatched_jump } }, testRegion(4));
    ir.patchJumpTarget(cond);
    _ = try ir.push(allocator, .{ .call_function_constant = 7 }, testRegion(5));
    ir.patchJumpTarget(then_done);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(6));

    ir.markTailCalls();

    try testing.expectEqual(OpCode.CallTailFunctionLocal, ir.instructions.items[3].operand.byte.op);
    try testing.expectEqual(@as(u24, 7), ir.instructions.items[5].operand.call_tail_function_constant);
}

test "markTailCalls leaves calls whose result the frame consumes" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // A call followed by Merge, and a call followed by a conditional jump
    // that targets End: both still run frame code after returning.
    _ = try ir.push(allocator, .{ .byte = .{ .op = .CallFunction, .byte = 0 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(1));
    _ = try ir.push(allocator, .{ .call_function_constant = 2 }, testRegion(2));
    const jump = try ir.push(allocator, .{ .jump = .{ .op = .JumpIfFailure, .target = Ir.unpatched_jump } }, testRegion(3));
    _ = try ir.push(allocator, .{ .none = .Drop }, testRegion(4));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(5));

    ir.markTailCalls();

    try testing.expectEqual(OpCode.CallFunction, ir.instructions.items[0].operand.byte.op);
    try testing.expectEqual(@as(u24, 2), ir.instructions.items[2].operand.call_function_constant);
}

test "verify accepts a balanced function" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // Mirror of the `or` emission pattern for a zero-arity function:
    //   SetInputMark; <left>; Or -> after; <right>; after: End
    _ = try ir.push(allocator, .{ .none = .SetInputMark }, testRegion(0));
    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(1));
    const jump = try ir.push(allocator, .{ .jump = .{ .op = .Or, .target = Ir.unpatched_jump } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .ParseCodepoint }, testRegion(3));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(4));

    try ir.verify(allocator, 1);
}

test "verify accepts a loop with a balanced body" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // Repeat shape: accumulator on the stack, then loop parsing and merging
    // until the parser fails, dropping the failure on the way out.
    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 0 } }, testRegion(0));
    const loop_start = ir.nextIndex();
    _ = try ir.push(allocator, .{ .none = .ParseCodepoint }, testRegion(1));
    const done = try ir.push(allocator, .{ .jump = .{ .op = .JumpIfFailure, .target = Ir.unpatched_jump } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(3));
    _ = try ir.push(allocator, .{ .jump_back = .{ .op = .JumpBack, .target = loop_start } }, testRegion(4));
    ir.patchJumpTarget(done);
    _ = try ir.push(allocator, .{ .none = .Drop }, testRegion(5));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(6));

    // Entry: function + one arg holding the accumulator.
    try ir.verify(allocator, 2);
}

test "verify rejects popping past the frame" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .none = .Merge }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(1));

    try testing.expectError(Ir.VerifyError.StackUnderflow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 0), ir.verify_failure.?);
}

test "verify rejects join points with mismatched depths" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    // The fallthrough path pushes one more value than the jump path.
    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(0));
    const jump = try ir.push(allocator, .{ .jump = .{ .op = .JumpIfFailure, .target = Ir.unpatched_jump } }, testRegion(1));
    _ = try ir.push(allocator, .{ .get_constant = 1 }, testRegion(2));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(3));

    try testing.expectError(Ir.VerifyError.StackDepthMismatch, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 2), ir.verify_failure.?);
}

test "verify rejects a loop that grows the stack" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    const loop_start = ir.nextIndex();
    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(0));
    _ = try ir.push(allocator, .{ .jump_back = .{ .op = .JumpBack, .target = loop_start } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(2));

    try testing.expectError(Ir.VerifyError.StackDepthMismatch, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 1), ir.verify_failure.?);
}

test "verify rejects an unpatched jump" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .jump = .{ .op = .Jump, .target = Ir.unpatched_jump } }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(1));

    try testing.expectError(Ir.VerifyError.UnpatchedJumpTarget, ir.verify(allocator, 1));
}

test "verify rejects unreachable instructions" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    const jump = try ir.push(allocator, .{ .jump = .{ .op = .Jump, .target = Ir.unpatched_jump } }, testRegion(0));
    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(1));
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(2));

    try testing.expectError(Ir.VerifyError.UnreachableInstruction, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 1), ir.verify_failure.?);
}

test "verify rejects falling off the end of the function" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(0));

    try testing.expectError(Ir.VerifyError.MissingEnd, ir.verify(allocator, 1));
}

test "verify rejects local slots outside the frame" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .GetLocal, .byte = 3 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(1));

    // Frame holds the function plus two args: slots 0 and 1 only.
    try testing.expectError(Ir.VerifyError.LocalSlotOutOfRange, ir.verify(allocator, 3));
}

test "verify rejects call args exceeding stack depth" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(0));
    _ = try ir.push(allocator, .{ .byte = .{ .op = .CallFunction, .byte = 3 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(2));

    try testing.expectError(Ir.VerifyError.StackUnderflow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 1), ir.verify_failure.?);
}

test "verify rejects ops whose effect can't be modeled" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .byte = .{ .op = .NativeCode, .byte = 0 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(1));

    try testing.expectError(Ir.VerifyError.UnverifiableOp, ir.verify(allocator, 1));
}

test "verify rejects a branch op emitted without a jump operand" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .get_constant = 0 }, testRegion(0));
    _ = try ir.push(allocator, .{ .none = .Or }, testRegion(1));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(2));

    try testing.expectError(Ir.VerifyError.OperandKindMismatch, ir.verify(allocator, 1));
}

test "verify rejects a register past the window width" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .w_enter = .{ .width = 1, .target = 3 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .match_scrutinee = .{ .dst = @enumFromInt(0) } }, testRegion(1));
    _ = try ir.push(allocator, .{ .match_type = .{ .reg = @enumFromInt(1), .class = .array } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .MatchWindowExit }, testRegion(3));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(4));

    try testing.expectError(Ir.VerifyError.RegisterOutsideWindow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 2), ir.verify_failure.?);
}

test "verify rejects a register after its window's fail block" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .w_enter = .{ .width = 1, .target = 2 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .match_scrutinee = .{ .dst = @enumFromInt(0) } }, testRegion(1));
    _ = try ir.push(allocator, .{ .match_type = .{ .reg = @enumFromInt(0), .class = .array } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(3));

    try testing.expectError(Ir.VerifyError.RegisterOutsideWindow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 2), ir.verify_failure.?);
}

test "verify rejects a register comparand wider than a byte" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .w_enter = .{ .width = 1, .target = 3 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .match_scrutinee = .{ .dst = @enumFromInt(0) } }, testRegion(1));
    _ = try ir.push(allocator, .{ .match_cmp = .{ .reg = @enumFromInt(0), .kind = .reg, .arg = 256 } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .MatchWindowExit }, testRegion(3));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(4));

    try testing.expectError(Ir.VerifyError.RegisterOutsideWindow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 2), ir.verify_failure.?);
}

test "verify checks a sub-scrutinee source against the enclosing window" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    _ = try ir.push(allocator, .{ .w_enter = .{ .width = 2, .target = 4 } }, testRegion(0));
    _ = try ir.push(allocator, .{ .w_enter = .{ .width = 3, .target = 3 } }, testRegion(1));
    _ = try ir.push(allocator, .{ .match_sub_scrutinee = .{ .dst = @enumFromInt(0), .parent_src = @enumFromInt(2) } }, testRegion(2));
    _ = try ir.push(allocator, .{ .none = .MatchWindowExit }, testRegion(3));
    _ = try ir.push(allocator, .{ .none = .MatchWindowExit }, testRegion(4));
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(5));

    try testing.expectError(Ir.VerifyError.RegisterOutsideWindow, ir.verify(allocator, 1));
    try testing.expectEqual(@as(Ir.Index, 2), ir.verify_failure.?);
}

test "oversized jump reports overflow with the jump region" {
    const allocator = testing.allocator;
    var ir = Ir{};
    defer ir.deinit(allocator);

    const jump = try ir.push(allocator, .{ .jump = .{ .op = .Jump, .target = Ir.unpatched_jump } }, testRegion(9));
    var i: usize = 0;
    while (i < 22000) : (i += 1) {
        _ = try ir.push(allocator, .{ .byte_pair = .{
            .op = .ParseCodepointRange,
            .byte1 = 'a',
            .region1 = testRegion(0),
            .byte2 = 'z',
            .region2 = testRegion(0),
        } }, testRegion(0));
    }
    ir.patchJumpTarget(jump);
    _ = try ir.push(allocator, .{ .none = .End }, testRegion(0));

    var chunk = Chunk{ .source_region = testRegion(0) };
    defer chunk.deinit(allocator);
    try testing.expectError(ChunkError.ShortOverflow, ir.writeTo(allocator, &chunk));
    try testing.expectEqual(testRegion(9), ir.overflow_region.?);
}
