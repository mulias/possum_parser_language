const std = @import("std");
const Writer = std.Io.Writer;
const Chunk = @import("chunk.zig").Chunk;
const VM = @import("vm.zig").VM;
const Module = @import("module.zig").Module;

/// Range-bound encoding: constant index, local slot, or an open end. Evaluated
/// bounds use MatchRangeBound; MatchBound accepts only constant or local bounds.
pub const RangeLimitKind = enum(u8) {
    none,
    const_elem,
    read,
};

/// MatchCmp comparand encoding: a module constant, frame-local slot, or register
/// in the same match window.
pub const MatchCmpKind = enum(u8) {
    constant,
    slot,
    reg,
};

/// Type parsed from a match register's string bytes by MatchCast.
pub const MatchCastKind = enum(u8) {
    number,
    boolean,
    json,
};

/// MatchType classes. range_value accepts a number or one codepoint, including
/// for ranges with no bounds.
pub const MatchTypeClass = enum(u8) {
    array,
    object,
    string,
    range_value,
};

/// How a MatchCount step compares a register's size to its immediate.
pub const MatchCountMode = enum(u8) {
    equal,
    at_least,
};

/// Which end of a string or array a match step reads or consumes.
pub const MatchEnd = enum(u8) {
    front,
    back,
};

/// Which end of a range a MatchBound or MatchRangeBound step tests.
pub const MatchBoundSide = enum(u8) {
    lower,
    upper,
};

/// Bytecode operations. Match steps use a separate, GC-rooted register stack in
/// nested windows. Fallible steps end with a forward offset to the innermost
/// window's shared failure block; MatchRefail cascades after a child closes.
/// Object claims are exclusive and track keys in an array shared by searches,
/// repeats, and rests.
pub const OpCode = enum(u8) {
    AssertFunctionArity,
    AssertParamTypes,
    AssertParamTypes4,
    BindLocal,
    CallFunction,
    CallFunctionConstant,
    CallFunctionConstant2,
    CallFunctionConstant3,
    CallFunctionLocal,
    CallTailFunction,
    CallTailFunctionConstant,
    CallTailFunctionConstant2,
    CallTailFunctionConstant3,
    CallTailFunctionLocal,
    CaptureLocal,
    ConditionalThen,
    Crash,
    CreateClosure,
    Decrement,
    Drop,
    End,
    GetConstant,
    GetConstant2,
    GetConstant3,
    GetConstantMutable,
    GetConstantMutable2,
    GetConstantMutable3,
    GetLocal,
    GetLocalMove,
    Increment,
    InsertAtIndex,
    InsertKeyVal,
    Jump,
    JumpBack,
    JumpIfFailure,
    JumpIfZero,
    MatchBind,
    MatchBindOrCmp,
    MatchCast,
    MatchClaimAdd,
    MatchClaimCount,
    MatchClaimDoneCount,
    MatchClaimKey,
    MatchClaimObject,
    MatchClaimRest,
    MatchClaimScan,
    MatchClaimSeed,
    MatchCmp,
    MatchCount,
    MatchCountLoad,
    MatchBound,
    MatchDivideEval,
    MatchElem,
    MatchEval,
    MatchFail,
    MatchKey,
    MatchMergeBool,
    MatchMergeNum,
    MatchNullIfUnbound,
    MatchObjectRest,
    MatchRangeBound,
    MatchRefail,
    MatchRepeatChunk,
    MatchRepeatInit,
    MatchRepeatNext,
    MatchRepeatRange,
    MatchRepeatRangeDivide,
    MatchRepeatValue,
    MatchReserve,
    MatchScrutinee,
    MatchIterInit,
    MatchSlice,
    MatchSpanChunk,
    MatchSpanInit,
    MatchSpanRest,
    MatchSpanVal,
    MatchStrChar,
    MatchStrEnd,
    MatchStrLit,
    MatchSubScrutinee,
    MatchSubtractEval,
    MatchAddEval,
    MatchMergeEval,
    MatchType,
    MatchWindowEnter,
    MatchRelease,
    Merge,
    MergeAsString,
    NativeCode,
    NegateNumber,
    NegateParser,
    Or,
    ParseChar,
    ParseCodepoint,
    ParseCodepointRange,
    ParseIntegerRange,
    ParseLowerBoundedRange,
    ParseNumberStringChar,
    ParseRange,
    ParseUpperBoundedRange,
    PopInputMark,
    PushString,
    PushString2,
    PushString3,
    PushString4,
    PushVar,
    PushVar2,
    PushVar3,
    PushVar4,
    PushEmptyArray,
    PushEmptyObject,
    PushEmptyString,
    PushFail,
    PushFalse,
    PushNegInteger,
    PushNull,
    PushInteger,
    PushNumberStringNegOne,
    PushNumberStringOne,
    PushNumberStringThree,
    PushNumberStringTwo,
    PushNumberStringZero,
    PushUnderscoreVar,
    RepeatValue,
    ResetInput,
    SetClosureCaptures,
    SetInputMark,
    SetLocal,
    Swap,
    TakeLeft,
    TakeRight,
    PushTrue,
    ValidateRepeatPattern,

    /// Value-stack effects used for IR verification. Inspected values count as both
    /// popped and pushed. Calls consume the callee and arguments; even tail calls may
    /// fall through when invoking builtins or literal parsers. Branches specify both
    /// paths, with null fallthrough for unconditional jumps. A reservation pushes
    /// the count in its operand. NativeCode is opaque.
    pub const StackEffect = union(enum) {
        fixed: PopPush,
        call,
        reserve,
        branch: struct { fallthrough: ?PopPush, jump: PopPush },
        terminal,
        unknown,

        pub const PopPush = struct { pops: u32, pushes: u32 };
    };

    pub fn stackEffect(self: OpCode) StackEffect {
        return switch (self) {
            .PopInputMark,
            .ResetInput,
            .SetClosureCaptures,
            .SetInputMark,
            // Releases reset registers in their frame slots.
            .MatchRelease,
            .MatchRefail,
            => .{ .fixed = .{ .pops = 0, .pushes = 0 } },

            .CallFunctionConstant,
            .CallFunctionConstant2,
            .CallFunctionConstant3,
            .CallFunctionLocal,
            .CallTailFunctionConstant,
            .CallTailFunctionConstant2,
            .CallTailFunctionConstant3,
            .CallTailFunctionLocal,
            .GetConstant,
            .GetConstant2,
            .GetConstant3,
            .GetConstantMutable,
            .GetConstantMutable2,
            .GetConstantMutable3,
            .GetLocal,
            .GetLocalMove,
            .ParseChar,
            .ParseCodepoint,
            .ParseCodepointRange,
            .ParseIntegerRange,
            .ParseNumberStringChar,
            .PushString,
            .PushString2,
            .PushString3,
            .PushString4,
            .PushVar,
            .PushVar2,
            .PushVar3,
            .PushVar4,
            .PushEmptyArray,
            .PushEmptyObject,
            .PushEmptyString,
            .PushFail,
            .PushFalse,
            .PushNegInteger,
            .PushNull,
            .PushInteger,
            .PushNumberStringNegOne,
            .PushNumberStringOne,
            .PushNumberStringThree,
            .PushNumberStringTwo,
            .PushNumberStringZero,
            .PushTrue,
            .PushUnderscoreVar,
            => .{ .fixed = .{ .pops = 0, .pushes = 1 } },

            .AssertFunctionArity,
            .AssertParamTypes,
            .AssertParamTypes4,
            .CaptureLocal,
            .CreateClosure,
            .Decrement,
            .Increment,
            .NegateNumber,
            .NegateParser,
            .ParseLowerBoundedRange,
            .ParseUpperBoundedRange,
            .ValidateRepeatPattern,
            => .{ .fixed = .{ .pops = 1, .pushes = 1 } },

            .Drop,
            .SetLocal,
            => .{ .fixed = .{ .pops = 1, .pushes = 0 } },

            .MatchBind,
            .MatchClaimAdd,
            .MatchClaimRest,
            .MatchClaimSeed,
            .MatchElem,
            .MatchNullIfUnbound,
            .MatchObjectRest,
            .MatchIterInit,
            .MatchSlice,
            .MatchSpanInit,
            .MatchSpanRest,
            .MatchSubScrutinee,
            => .{ .fixed = .{ .pops = 0, .pushes = 0 } },

            .MatchScrutinee => .{ .fixed = .{ .pops = 1, .pushes = 1 } },

            .MatchReserve => .reserve,

            .BindLocal => .{ .fixed = .{ .pops = 1, .pushes = 1 } },

            .MatchFail => .{ .fixed = .{ .pops = 1, .pushes = 1 } },

            // Fallible match steps preserve stack depth; MatchWindowEnter seeds
            // their shared failure block for verification.
            .MatchBindOrCmp,
            .MatchBound,
            .MatchCast,
            .MatchClaimCount,
            .MatchClaimScan,
            .MatchCmp,
            .MatchCount,
            .MatchKey,
            .MatchMergeBool,
            .MatchMergeNum,
            .MatchRepeatInit,
            .MatchRepeatRange,
            .MatchRepeatRangeDivide,
            .MatchSpanChunk,
            .MatchStrChar,
            .MatchStrEnd,
            .MatchStrLit,
            .MatchType,
            => .{ .fixed = .{ .pops = 0, .pushes = 0 } },

            // Evaluated match operands are popped on both success and failure.
            .MatchEval,
            .MatchClaimKey,
            .MatchClaimObject,
            .MatchCountLoad,
            .MatchRangeBound,
            .MatchRepeatChunk,
            .MatchRepeatValue,
            .MatchSpanVal,
            .MatchSubtractEval,
            .MatchAddEval,
            .MatchMergeEval,
            .MatchDivideEval,
            => .{ .fixed = .{ .pops = 1, .pushes = 0 } },

            // Seed the shared failure block at the same depth as the window body.
            .MatchWindowEnter,
            .MatchRepeatNext,
            .MatchClaimDoneCount,
            => .{ .branch = .{
                .fallthrough = .{ .pops = 0, .pushes = 0 },
                .jump = .{ .pops = 0, .pushes = 0 },
            } },

            .InsertAtIndex,
            .Merge,
            .MergeAsString,
            .ParseRange,
            .RepeatValue,
            .TakeLeft,
            => .{ .fixed = .{ .pops = 2, .pushes = 1 } },

            .InsertKeyVal => .{ .fixed = .{ .pops = 3, .pushes = 1 } },

            .Swap => .{ .fixed = .{ .pops = 2, .pushes = 2 } },

            .CallFunction,
            .CallTailFunction,
            => .call,

            .Jump,
            .JumpBack,
            => .{ .branch = .{
                .fallthrough = null,
                .jump = .{ .pops = 0, .pushes = 0 },
            } },

            .JumpIfFailure,
            .JumpIfZero,
            => .{ .branch = .{
                .fallthrough = .{ .pops = 1, .pushes = 1 },
                .jump = .{ .pops = 1, .pushes = 1 },
            } },

            .Or => .{ .branch = .{
                .fallthrough = .{ .pops = 1, .pushes = 0 },
                .jump = .{ .pops = 1, .pushes = 1 },
            } },

            .ConditionalThen => .{ .branch = .{
                .fallthrough = .{ .pops = 1, .pushes = 0 },
                .jump = .{ .pops = 1, .pushes = 0 },
            } },

            .TakeRight => .{ .branch = .{
                .fallthrough = .{ .pops = 1, .pushes = 0 },
                .jump = .{ .pops = 1, .pushes = 1 },
            } },

            .Crash,
            .End,
            => .terminal,

            .NativeCode => .unknown,
        };
    }

    /// Reference-count effects refine value-stack effects. Consumed operands transfer
    /// or lose their handles; borrowed operands keep them; conditional consumption
    /// applies only on fallthrough. Results may own a fresh, retained, or transferred
    /// handle. fresh_or_transferred is resolved by pointer equality at runtime.
    /// Frame, capture, container, and scratch-register handles are managed in dispatch.
    pub const RcEffect = struct {
        operands: Operands,
        result: Result,

        pub const Operands = enum {
            none,
            consumed,
            borrowed,
            consumed_on_fallthrough,

            pub fn canConsume(self: Operands) bool {
                return switch (self) {
                    .consumed,
                    .consumed_on_fallthrough,
                    => true,
                    .none, .borrowed => false,
                };
            }
        };

        pub const Result = enum {
            none,
            fresh,
            derived,
            transferred,
            fresh_or_transferred,
        };
    };

    /// Returns null for NativeCode, whose effect is opaque to the tables.
    pub fn rcEffect(self: OpCode) ?RcEffect {
        return switch (self) {
            // SetClosureCaptures retains frame-local handles in dispatch.
            .PopInputMark,
            .ResetInput,
            .SetClosureCaptures,
            .SetInputMark,
            // Releases reclaim register handles directly.
            .MatchWindowEnter,
            .MatchRelease,
            .MatchRefail,
            // Reserved registers start as the immortal placeholder.
            .MatchReserve,
            => .{ .operands = .none, .result = .none },

            .CallFunctionLocal,
            .CallTailFunctionLocal,
            .GetLocal,
            => .{ .operands = .none, .result = .derived },

            // Last reads transfer the local handle to the stack and null its slot.
            .GetLocalMove,
            => .{ .operands = .none, .result = .transferred },

            .CallFunctionConstant,
            .CallFunctionConstant2,
            .CallFunctionConstant3,
            .CallTailFunctionConstant,
            .CallTailFunctionConstant2,
            .CallTailFunctionConstant3,
            .GetConstant,
            .GetConstant2,
            .GetConstant3,
            .PushEmptyArray,
            .PushEmptyObject,
            => .{ .operands = .none, .result = .derived },

            // Mutable constants push a fresh copy. With fast paths disabled, the
            // immortal original is safe to share despite this effect classification.
            .GetConstantMutable,
            .GetConstantMutable2,
            .GetConstantMutable3,
            => .{ .operands = .none, .result = .fresh },

            .ParseChar,
            .ParseCodepoint,
            .ParseCodepointRange,
            .ParseIntegerRange,
            .ParseNumberStringChar,
            .PushString,
            .PushString2,
            .PushString3,
            .PushString4,
            .PushVar,
            .PushVar2,
            .PushVar3,
            .PushVar4,
            .PushEmptyString,
            .PushFail,
            .PushFalse,
            .PushNegInteger,
            .PushNull,
            .PushInteger,
            .PushNumberStringNegOne,
            .PushNumberStringOne,
            .PushNumberStringThree,
            .PushNumberStringTwo,
            .PushNumberStringZero,
            .PushTrue,
            .PushUnderscoreVar,
            => .{ .operands = .none, .result = .fresh },

            .AssertFunctionArity,
            .AssertParamTypes,
            .AssertParamTypes4,
            .CaptureLocal,
            .JumpIfFailure,
            .JumpIfZero,
            .ValidateRepeatPattern,
            => .{ .operands = .borrowed, .result = .none },

            .SetLocal => .{ .operands = .consumed, .result = .none },

            .BindLocal => .{ .operands = .borrowed, .result = .none },

            // Scratch copies retain into their destination; fresh projections
            // transfer their creator handle. Previous register handles are released.
            .MatchBind,
            .MatchBindOrCmp,
            .MatchBound,
            .MatchCast,
            // Claim arrays and projected members own handles managed in dispatch.
            .MatchClaimAdd,
            .MatchClaimCount,
            .MatchClaimDoneCount,
            .MatchClaimRest,
            .MatchClaimScan,
            .MatchClaimSeed,
            .MatchCmp,
            .MatchCount,
            .MatchElem,
            .MatchKey,
            .MatchMergeBool,
            .MatchMergeNum,
            .MatchNullIfUnbound,
            .MatchObjectRest,
            .MatchRepeatInit,
            .MatchRepeatNext,
            .MatchRepeatRange,
            .MatchRepeatRangeDivide,
            .MatchScrutinee,
            .MatchIterInit,
            .MatchSlice,
            .MatchSpanChunk,
            .MatchSpanInit,
            .MatchSpanRest,
            .MatchStrChar,
            .MatchStrEnd,
            .MatchStrLit,
            .MatchSubScrutinee,
            .MatchType,
            => .{ .operands = .borrowed, .result = .none },

            .MatchFail => .{ .operands = .consumed, .result = .none },

            .MatchClaimKey,
            .MatchClaimObject,
            .MatchEval,
            .MatchRangeBound,
            // Release the repeat operand; transfer a fresh chunk into its register.
            .MatchRepeatChunk,
            .MatchRepeatValue,
            .MatchSpanVal,
            .MatchSubtractEval,
            .MatchAddEval,
            // Release evaluated parts and transfer the residual into its register.
            .MatchMergeEval,
            .MatchDivideEval,
            .MatchCountLoad,
            => .{ .operands = .consumed, .result = .none },

            .Swap => .{ .operands = .borrowed, .result = .none },

            // Arguments become callee locals; End transfers the result back.
            .CallFunction,
            .CallTailFunction,
            => .{ .operands = .borrowed, .result = .none },

            .Decrement,
            .Increment,
            .NegateNumber,
            .NegateParser,
            .ParseLowerBoundedRange,
            .ParseRange,
            .ParseUpperBoundedRange,
            => .{ .operands = .consumed, .result = .fresh },

            .CreateClosure => .{ .operands = .consumed, .result = .fresh },

            .Drop => .{ .operands = .consumed, .result = .none },

            // Operand handles move into the result (or die when the copy
            // path duplicates children instead).
            .InsertAtIndex,
            .InsertKeyVal,
            .Merge,
            .MergeAsString,
            .RepeatValue,
            => .{ .operands = .consumed, .result = .fresh_or_transferred },

            .TakeLeft => .{ .operands = .consumed, .result = .transferred },

            .Jump,
            .JumpBack,
            => .{ .operands = .none, .result = .none },

            .Or,
            .TakeRight,
            => .{ .operands = .consumed_on_fallthrough, .result = .none },

            .ConditionalThen => .{ .operands = .consumed, .result = .none },

            .Crash => .{ .operands = .consumed, .result = .none },

            .End => .{ .operands = .consumed, .result = .transferred },

            .NativeCode => null,
        };
    }

    /// Whether the op's last operand is a forward offset to the innermost open
    /// window's failure block. Includes MatchRefail; loop-completion success
    /// branches are excluded.
    pub fn failsToWindow(self: OpCode) bool {
        return switch (self) {
            .MatchType,
            .MatchCount,
            .MatchCmp,
            .MatchBindOrCmp,
            .MatchCast,
            .MatchKey,
            .MatchMergeBool,
            .MatchStrEnd,
            .MatchMergeNum,
            .MatchClaimScan,
            .MatchClaimKey,
            .MatchClaimObject,
            .MatchClaimCount,
            .MatchCountLoad,
            .MatchBound,
            .MatchRepeatRange,
            .MatchRepeatRangeDivide,
            .MatchRepeatInit,
            .MatchStrLit,
            .MatchSpanVal,
            .MatchSpanChunk,
            .MatchStrChar,
            .MatchEval,
            .MatchRangeBound,
            .MatchRepeatValue,
            .MatchRepeatChunk,
            .MatchSubtractEval,
            .MatchAddEval,
            .MatchMergeEval,
            .MatchDivideEval,
            .MatchRefail,
            => true,

            .AssertFunctionArity,
            .AssertParamTypes,
            .AssertParamTypes4,
            .BindLocal,
            .CallFunction,
            .CallFunctionConstant,
            .CallFunctionConstant2,
            .CallFunctionConstant3,
            .CallFunctionLocal,
            .CallTailFunction,
            .CallTailFunctionConstant,
            .CallTailFunctionConstant2,
            .CallTailFunctionConstant3,
            .CallTailFunctionLocal,
            .CaptureLocal,
            .ConditionalThen,
            .Crash,
            .CreateClosure,
            .Decrement,
            .Drop,
            .End,
            .GetConstant,
            .GetConstant2,
            .GetConstant3,
            .GetConstantMutable,
            .GetConstantMutable2,
            .GetConstantMutable3,
            .GetLocal,
            .GetLocalMove,
            .Increment,
            .InsertAtIndex,
            .InsertKeyVal,
            .Jump,
            .JumpBack,
            .JumpIfFailure,
            .JumpIfZero,
            .MatchBind,
            .MatchClaimAdd,
            .MatchClaimDoneCount,
            .MatchClaimRest,
            .MatchClaimSeed,
            .MatchElem,
            .MatchFail,
            .MatchNullIfUnbound,
            .MatchObjectRest,
            .MatchRepeatNext,
            .MatchScrutinee,
            .MatchIterInit,
            .MatchSlice,
            .MatchSpanInit,
            .MatchSpanRest,
            .MatchReserve,
            .MatchSubScrutinee,
            .MatchWindowEnter,
            .MatchRelease,
            .Merge,
            .MergeAsString,
            .NativeCode,
            .NegateNumber,
            .NegateParser,
            .Or,
            .ParseChar,
            .ParseCodepoint,
            .ParseCodepointRange,
            .ParseIntegerRange,
            .ParseLowerBoundedRange,
            .ParseNumberStringChar,
            .ParseRange,
            .ParseUpperBoundedRange,
            .PopInputMark,
            .PushString,
            .PushString2,
            .PushString3,
            .PushString4,
            .PushVar,
            .PushVar2,
            .PushVar3,
            .PushVar4,
            .PushEmptyArray,
            .PushEmptyObject,
            .PushEmptyString,
            .PushFail,
            .PushFalse,
            .PushNegInteger,
            .PushNull,
            .PushInteger,
            .PushNumberStringNegOne,
            .PushNumberStringOne,
            .PushNumberStringThree,
            .PushNumberStringTwo,
            .PushNumberStringZero,
            .PushUnderscoreVar,
            .RepeatValue,
            .ResetInput,
            .SetClosureCaptures,
            .SetInputMark,
            .SetLocal,
            .Swap,
            .TakeLeft,
            .TakeRight,
            .PushTrue,
            .ValidateRepeatPattern,
            => false,
        };
    }

    pub fn disassemble(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        return switch (self) {
            .Crash,
            .Decrement,
            .Drop,
            .End,
            .Increment,
            .Merge,
            .MergeAsString,
            .NegateNumber,
            .NegateParser,
            .ParseCodepoint,
            .ParseLowerBoundedRange,
            .ParseRange,
            .ParseUpperBoundedRange,
            .PopInputMark,
            .PushEmptyArray,
            .PushEmptyObject,
            .PushEmptyString,
            .PushFail,
            .PushFalse,
            .PushNull,
            .PushNumberStringNegOne,
            .PushNumberStringOne,
            .PushNumberStringThree,
            .PushNumberStringTwo,
            .PushNumberStringZero,
            .PushTrue,
            .PushUnderscoreVar,
            .RepeatValue,
            .ResetInput,
            .SetClosureCaptures,
            .SetInputMark,
            .Swap,
            .TakeLeft,
            .ValidateRepeatPattern,
            .MatchFail,
            => self.simpleInstruction(writer, offset),
            .MatchRelease => self.matchReleaseInstruction(chunk, writer, offset),
            .MatchRefail => self.matchRefailInstruction(chunk, writer, offset),
            .MatchScrutinee => self.registerInstruction(chunk, writer, offset),
            .MatchIterInit => self.registerInstruction(chunk, writer, offset),
            .MatchClaimAdd => self.matchRepeatInstruction(chunk, writer, offset),
            .MatchClaimScan => self.matchClaimScanInstruction(chunk, writer, offset),
            .MatchClaimKey => self.matchClaimKeyInstruction(chunk, writer, offset),
            .MatchClaimSeed => self.matchClaimSeedInstruction(chunk, vm, module, writer, offset),
            .MatchClaimCount => self.matchClaimCountInstruction(chunk, writer, offset),
            .MatchClaimObject => self.matchClaimObjectInstruction(chunk, writer, offset),
            .MatchClaimRest => self.matchClaimRestInstruction(chunk, writer, offset),
            .MatchClaimDoneCount => self.matchClaimDoneCountInstruction(chunk, writer, offset),
            .MatchCountLoad => self.matchCountLoadInstruction(chunk, writer, offset),
            .MatchBind, .MatchBindOrCmp => self.matchBindInstruction(chunk, writer, offset),
            .MatchNullIfUnbound => self.localInstruction(chunk, writer, offset),
            .MatchSubScrutinee => self.matchSubScrutineeInstruction(chunk, writer, offset),
            .MatchElem => self.matchElemInstruction(chunk, writer, offset),
            .MatchRepeatInit => self.matchRepeatInitInstruction(chunk, writer, offset),
            .MatchRepeatNext => self.matchRepeatNextInstruction(chunk, writer, offset),
            .MatchSlice => self.matchSliceInstruction(chunk, writer, offset),
            .MatchSpanChunk => self.matchSpanChunkInstruction(chunk, writer, offset),
            .MatchSpanInit => self.matchSpanInitInstruction(chunk, writer, offset),
            .MatchSpanRest => self.matchSpanRestInstruction(chunk, writer, offset),
            .MatchStrLit => self.matchStrLitInstruction(chunk, vm, module, writer, offset),
            .MatchSpanVal => self.matchSpanValInstruction(chunk, writer, offset),
            .MatchStrChar => self.matchStrCharInstruction(chunk, writer, offset),
            .MatchCmp => self.matchCmpInstruction(chunk, vm, module, writer, offset),
            .MatchCast => self.matchCastInstruction(chunk, writer, offset),
            .MatchType => self.matchTypeInstruction(chunk, writer, offset),
            .MatchCount => self.matchCountInstruction(chunk, writer, offset),
            .MatchEval => self.matchEvalInstruction(chunk, writer, offset),
            .MatchSubtractEval => self.matchArithmeticEvalInstruction(chunk, writer, offset, "-"),
            .MatchAddEval => self.matchArithmeticEvalInstruction(chunk, writer, offset, "+"),
            .MatchMergeEval => self.matchMergeEvalInstruction(chunk, writer, offset),
            .MatchDivideEval => self.matchArithmeticEvalInstruction(chunk, writer, offset, "/"),
            .MatchRepeatChunk,
            .MatchRepeatValue,
            => self.matchRepeatInstruction(chunk, writer, offset),
            .MatchRepeatRange,
            .MatchRepeatRangeDivide,
            => self.matchRepeatRangeInstruction(chunk, vm, module, writer, offset),
            .MatchBound => self.matchBoundInstruction(chunk, vm, module, writer, offset),
            .MatchRangeBound => self.matchRangeBoundInstruction(chunk, writer, offset),
            .MatchStrEnd => self.matchStrEndInstruction(chunk, vm, module, writer, offset),
            .MatchKey => self.matchKeyInstruction(chunk, vm, module, writer, offset),
            .MatchMergeBool => self.matchMergeBoolInstruction(chunk, vm, module, writer, offset),
            .MatchMergeNum => self.matchMergeNumInstruction(chunk, vm, module, writer, offset),
            .MatchObjectRest => self.matchObjectRestInstruction(chunk, vm, module, writer, offset),
            .CallFunctionConstant,
            .CallTailFunctionConstant,
            .GetConstant,
            .GetConstantMutable,
            .NativeCode,
            => self.constantInstruction(chunk, vm, module, writer, offset),
            .CallFunctionConstant2,
            .CallTailFunctionConstant2,
            .GetConstant2,
            .GetConstantMutable2,
            => self.constant2Instruction(chunk, vm, module, writer, offset),
            .CallFunctionConstant3,
            .CallTailFunctionConstant3,
            .GetConstant3,
            .GetConstantMutable3,
            => self.constant3Instruction(chunk, vm, module, writer, offset),
            .BindLocal,
            .CallFunctionLocal,
            .CallTailFunctionLocal,
            .CaptureLocal,
            .GetLocal,
            .GetLocalMove,
            .SetLocal,
            => self.localInstruction(chunk, writer, offset),
            .AssertFunctionArity,
            .CallFunction,
            .CallTailFunction,
            .CreateClosure,
            .InsertAtIndex,
            .InsertKeyVal,
            .MatchReserve,
            .MatchWindowEnter,
            => self.byteInstruction(chunk, writer, offset),
            .ParseChar,
            => self.charInstruction(chunk, writer, offset),
            .PushString,
            => self.stringInstruction(chunk, vm, writer, offset, 1),
            .PushVar,
            => self.varInstruction(chunk, vm, writer, offset, 1),
            .PushString2,
            => self.stringInstruction(chunk, vm, writer, offset, 2),
            .PushVar2,
            => self.varInstruction(chunk, vm, writer, offset, 2),
            .PushString3,
            => self.stringInstruction(chunk, vm, writer, offset, 3),
            .PushVar3,
            => self.varInstruction(chunk, vm, writer, offset, 3),
            .PushString4,
            => self.stringInstruction(chunk, vm, writer, offset, 4),
            .PushVar4,
            => self.varInstruction(chunk, vm, writer, offset, 4),
            .PushInteger,
            => self.pushNumberInstruction(chunk, writer, offset),
            .PushNegInteger,
            => self.pushNegNumberInstruction(chunk, writer, offset),
            .ParseNumberStringChar,
            => self.numberStringInstruction(chunk, writer, offset),
            .ParseCodepointRange,
            => self.codepointRangeInstruction(chunk, writer, offset),
            .ParseIntegerRange,
            => self.integerRangeInstruction(chunk, writer, offset),
            .ConditionalThen,
            .Jump,
            .JumpIfFailure,
            .JumpIfZero,
            .Or,
            .TakeRight,
            => self.jumpInstruction(chunk, writer, offset),
            .JumpBack,
            => self.jumpBackInstruction(chunk, writer, offset),
            .AssertParamTypes,
            => self.paramTypesInstruction(chunk, writer, offset),
            .AssertParamTypes4,
            => self.paramTypes4Instruction(chunk, writer, offset),
        };
    }

    fn simpleInstruction(self: OpCode, writer: *Writer, offset: usize) !usize {
        try writer.print("{s}\n", .{@tagName(self)});
        return offset + 1;
    }

    fn matchRefailInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        try writer.print("{s}", .{@tagName(self)});
        return self.endMatchInstruction(chunk, writer, offset + 1);
    }

    fn endMatchInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, operands_end: usize) !usize {
        if (!self.failsToWindow()) {
            try writer.writeAll("\n");
            return operands_end;
        }
        const jump = (@as(u16, @intCast(chunk.read(operands_end))) << 8) | chunk.read(operands_end + 1);
        const next = operands_end + 2;
        try writer.print(" fail->{}\n", .{next + jump});
        return next;
    }

    fn constantInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const constantIdx = chunk.read(offset + 1);
        var constantElem = module.getConstant(constantIdx);
        try writer.print("{s} {}: ", .{ @tagName(self), constantIdx });
        try constantElem.print(vm, writer);
        try writer.print("\n", .{});
        return offset + 2;
    }

    fn constant2Instruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        var constantIdx = @as(usize, @intCast(chunk.read(offset + 1))) << 8;
        constantIdx |= chunk.read(offset + 2);
        var constantElem = module.getConstant(constantIdx);
        try writer.print("{s} {}: ", .{ @tagName(self), constantIdx });
        try constantElem.print(vm, writer);
        try writer.print("\n", .{});
        return offset + 3;
    }

    fn constant3Instruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        var constantIdx = @as(usize, @intCast(chunk.read(offset + 1))) << 16;
        constantIdx |= @as(usize, @intCast(chunk.read(offset + 2))) << 8;
        constantIdx |= chunk.read(offset + 3);
        var constantElem = module.getConstant(constantIdx);
        try writer.print("{s} {}: ", .{ @tagName(self), constantIdx });
        try constantElem.print(vm, writer);
        try writer.print("\n", .{});
        return offset + 4;
    }

    fn codepointRangeInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte1 = chunk.read(offset + 1);
        const byte2 = chunk.read(offset + 2);
        try writer.print("{s} '{c}'..'{c}'\n", .{ @tagName(self), byte1, byte2 });
        return offset + 3;
    }

    fn integerRangeInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte1 = chunk.read(offset + 1);
        const byte2 = chunk.read(offset + 2);
        try writer.print("{s} {d}..{d}\n", .{ @tagName(self), byte1, byte2 });
        return offset + 3;
    }

    fn registerInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const register = chunk.read(offset + 1);
        try writer.print("{s} r{}\n", .{ @tagName(self), register });
        return offset + 2;
    }

    fn matchReleaseInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const start = chunk.read(offset + 1);
        const count = chunk.read(offset + 2);
        try writer.print("{s} r{} {}\n", .{ @tagName(self), start, count });
        return offset + 3;
    }

    fn matchBindInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const local = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        try writer.print("{s} l{} r{}", .{ @tagName(self), local, src });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }

    // Copies a register from the enclosing window (^r) into this window's
    // destination register.
    fn matchSubScrutineeInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        try writer.print("{s} r{} ^r{}\n", .{ @tagName(self), dst, src });
        return offset + 3;
    }

    fn matchElemInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const index = chunk.read(offset + 3);
        const from: MatchEnd = @enumFromInt(chunk.read(offset + 4));
        switch (from) {
            .front => try writer.print("{s} r{} r{}[{}]\n", .{ @tagName(self), dst, src, index }),
            .back => try writer.print("{s} r{} r{}[^{}]\n", .{ @tagName(self), dst, src, index }),
        }
        return offset + 5;
    }

    fn matchObjectRestInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const constantIdx = (@as(usize, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        var keys = module.getConstant(constantIdx);
        try writer.print("{s} r{} r{} \\ ", .{ @tagName(self), dst, src });
        try keys.print(vm, writer);
        try writer.print("\n", .{});
        return offset + 5;
    }

    fn matchSliceInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const front = chunk.read(offset + 3);
        const back = chunk.read(offset + 4);
        try writer.print("{s} r{} r{}[{}..^{}]\n", .{ @tagName(self), dst, src, front, back });
        return offset + 5;
    }

    fn matchSpanChunkInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const cursor = chunk.read(offset + 3);
        const opp = chunk.read(offset + 4);
        const back = chunk.read(offset + 5);
        const len = chunk.read(offset + 6);
        try writer.print("{s} r{} r{}[{}]@cursor=r{} opp=r{} {s}", .{ @tagName(self), dst, src, len, cursor, opp, strCursorDir(back) });
        return self.endMatchInstruction(chunk, writer, offset + 7);
    }

    fn matchSpanInitInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const front = chunk.read(offset + 2);
        const end = chunk.read(offset + 3);
        try writer.print("{s} r{} front=r{} end=r{}\n", .{ @tagName(self), src, front, end });
        return offset + 4;
    }

    fn matchSpanRestInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const front = chunk.read(offset + 3);
        const end = chunk.read(offset + 4);
        try writer.print("{s} r{} r{}[r{}..r{}]\n", .{ @tagName(self), dst, src, front, end });
        return offset + 5;
    }

    fn strCursorDir(byte: u8) []const u8 {
        return switch (@as(MatchEnd, @enumFromInt(byte))) {
            .front => "front",
            .back => "back",
        };
    }

    fn matchStrLitInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const cursor = chunk.read(offset + 2);
        const opp = chunk.read(offset + 3);
        const back = chunk.read(offset + 4);
        const constant_idx = (@as(u16, @intCast(chunk.read(offset + 5))) << 8) | chunk.read(offset + 6);
        var constant = module.getConstant(constant_idx);
        try writer.print("{s} r{} cursor=r{} opp=r{} {s} ", .{ @tagName(self), src, cursor, opp, strCursorDir(back) });
        try constant.print(vm, writer);
        return self.endMatchInstruction(chunk, writer, offset + 7);
    }

    fn matchSpanValInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const cursor = chunk.read(offset + 2);
        const opp = chunk.read(offset + 3);
        const back = chunk.read(offset + 4);
        try writer.print("{s} r{} cursor=r{} opp=r{} {s}", .{ @tagName(self), src, cursor, opp, strCursorDir(back) });
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchStrCharInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const cursor = chunk.read(offset + 3);
        const opp = chunk.read(offset + 4);
        const back = chunk.read(offset + 5);
        try writer.print("{s} r{} r{} cursor=r{} opp=r{} {s}", .{ @tagName(self), dst, src, cursor, opp, strCursorDir(back) });
        return self.endMatchInstruction(chunk, writer, offset + 6);
    }

    fn matchCastInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const ty: []const u8 = switch (@as(MatchCastKind, @enumFromInt(chunk.read(offset + 3)))) {
            .number => "num",
            .boolean => "bool",
            .json => "json",
        };
        try writer.print("{s} r{} <- {s} r{}", .{ @tagName(self), dst, ty, src });
        return self.endMatchInstruction(chunk, writer, offset + 4);
    }

    fn matchCmpInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const reg = chunk.read(offset + 1);
        const kind = chunk.read(offset + 2);
        const arg = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        try writer.print("{s} r{} == ", .{ @tagName(self), reg });
        switch (@as(MatchCmpKind, @enumFromInt(kind))) {
            .constant => {
                var constant = module.getConstant(arg);
                try constant.print(vm, writer);
            },
            .slot => try writer.print("l{}", .{arg}),
            .reg => try writer.print("r{}", .{arg}),
        }
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchTypeInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const register = chunk.read(offset + 1);
        const ty: []const u8 = switch (@as(MatchTypeClass, @enumFromInt(chunk.read(offset + 2)))) {
            .array => "array",
            .object => "object",
            .string => "string",
            .range_value => "num_or_codepoint",
        };
        try writer.print("{s} r{} {s}", .{ @tagName(self), register, ty });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }

    fn matchCountInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const register = chunk.read(offset + 1);
        const count = chunk.read(offset + 2);
        const cmp: []const u8 = switch (@as(MatchCountMode, @enumFromInt(chunk.read(offset + 3)))) {
            .equal => "==",
            .at_least => ">=",
        };
        try writer.print("{s} r{} {s}{}", .{ @tagName(self), register, cmp, count });
        return self.endMatchInstruction(chunk, writer, offset + 4);
    }

    fn matchEvalInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const register = chunk.read(offset + 1);
        try writer.print("{s} r{}", .{ @tagName(self), register });
        return self.endMatchInstruction(chunk, writer, offset + 2);
    }

    fn matchArithmeticEvalInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize, operator: []const u8) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        try writer.print("{s} r{} <- r{} {s} <pop>", .{ @tagName(self), dst, src, operator });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }

    fn matchMergeEvalInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const from: MatchEnd = @enumFromInt(chunk.read(offset + 3));
        switch (from) {
            .front => try writer.print("{s} r{} <- r{} - <pop>", .{ @tagName(self), dst, src }),
            .back => try writer.print("{s} r{} <- r{} - <pop> (back)", .{ @tagName(self), dst, src }),
        }
        return self.endMatchInstruction(chunk, writer, offset + 4);
    }

    fn matchRepeatInitInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const len = chunk.read(offset + 2);
        const count_dst = chunk.read(offset + 3);
        const base = chunk.read(offset + 4);
        try writer.print("{s} r{} /{} n=r{} base=r{}", .{ @tagName(self), src, len, count_dst, base });
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchRepeatNextInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const base = chunk.read(offset + 2);
        const len = chunk.read(offset + 3);
        const chunk_dst = chunk.read(offset + 4);
        const jump = (@as(u16, @intCast(chunk.read(offset + 5))) << 8) | chunk.read(offset + 6);
        const target = offset + 7 + jump;
        try writer.print("{s} r{} base=r{}+{} chunk=r{} done->{}\n", .{ @tagName(self), src, base, len, chunk_dst, target });
        return offset + 7;
    }

    fn matchRepeatInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const dst = chunk.read(offset + 2);
        try writer.print("{s} r{} r{}", .{ @tagName(self), src, dst });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }

    fn matchRepeatRangeInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const dst = chunk.read(offset + 2);
        const lower_kind = chunk.read(offset + 3);
        const lower_arg = (@as(u16, @intCast(chunk.read(offset + 4))) << 8) | chunk.read(offset + 5);
        const upper_kind = chunk.read(offset + 6);
        const upper_arg = (@as(u16, @intCast(chunk.read(offset + 7))) << 8) | chunk.read(offset + 8);
        try writer.print("{s} r{} r{} ", .{ @tagName(self), src, dst });
        try printRangeLimit(vm, module, writer, lower_kind, lower_arg);
        try writer.writeAll("..");
        try printRangeLimit(vm, module, writer, upper_kind, upper_arg);
        return self.endMatchInstruction(chunk, writer, offset + 9);
    }

    fn matchClaimScanInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const key_dst = chunk.read(offset + 1);
        const val_dst = chunk.read(offset + 2);
        const src = chunk.read(offset + 3);
        const cursor = chunk.read(offset + 4);
        const claim = chunk.read(offset + 5);
        try writer.print("{s} key=r{} val=r{} src=r{} cursor=r{} claims=r{}", .{
            @tagName(self), key_dst, val_dst, src, cursor, claim,
        });
        return self.endMatchInstruction(chunk, writer, offset + 6);
    }

    fn matchClaimKeyInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const key_dst = chunk.read(offset + 1);
        const val_dst = chunk.read(offset + 2);
        const src = chunk.read(offset + 3);
        const claim = chunk.read(offset + 4);
        try writer.print("{s} key=r{} val=r{} src=r{} claims=r{}", .{
            @tagName(self), key_dst, val_dst, src, claim,
        });
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchClaimDoneCountInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const claim = chunk.read(offset + 1);
        const count = chunk.read(offset + 2);
        const jump = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        const target = offset + 5 + jump;
        try writer.print("{s} claims=r{} count=r{} done->{}\n", .{ @tagName(self), claim, count, target });
        return offset + 5;
    }

    fn matchClaimSeedInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const constantIdx = (@as(usize, @intCast(chunk.read(offset + 2))) << 8) | chunk.read(offset + 3);
        var keys = module.getConstant(constantIdx);
        try writer.print("{s} r{} <- ", .{ @tagName(self), dst });
        try keys.print(vm, writer);
        try writer.print("\n", .{});
        return offset + 4;
    }

    fn matchClaimCountInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const src = chunk.read(offset + 1);
        const pair_len = chunk.read(offset + 2);
        const seed = chunk.read(offset + 3);
        const count_dst = chunk.read(offset + 4);
        try writer.print("{s} n=r{} <- (members(r{}) - {}) / {}", .{ @tagName(self), count_dst, src, seed, pair_len });
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchClaimObjectInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const claim = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        try writer.print("{s} claims=r{} <- members(<pop>) in r{}", .{ @tagName(self), claim, src });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }
    fn matchClaimRestInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const claim = chunk.read(offset + 3);
        try writer.print("{s} r{} <- r{} \\ claims=r{}\n", .{ @tagName(self), dst, src, claim });
        return offset + 4;
    }

    fn matchCountLoadInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const pair_len = chunk.read(offset + 2);
        const claim = chunk.read(offset + 3);
        try writer.print("{s} r{} <- len(r{}) + <pop> * {}", .{ @tagName(self), dst, claim, pair_len });
        return self.endMatchInstruction(chunk, writer, offset + 4);
    }

    fn matchBoundInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const reg = chunk.read(offset + 1);
        const side = chunk.read(offset + 2);
        const kind = chunk.read(offset + 3);
        const arg = (@as(u16, @intCast(chunk.read(offset + 4))) << 8) | chunk.read(offset + 5);
        try writer.print("{s} r{} {s} ", .{ @tagName(self), reg, boundSideName(side) });
        try printRangeLimit(vm, module, writer, kind, arg);
        return self.endMatchInstruction(chunk, writer, offset + 6);
    }

    fn boundSideName(byte: u8) []const u8 {
        return switch (@as(MatchBoundSide, @enumFromInt(byte))) {
            .lower => "lo",
            .upper => "hi",
        };
    }

    fn printRangeLimit(vm: VM, module: Module, writer: *Writer, kind: u8, arg: u16) !void {
        switch (@as(RangeLimitKind, @enumFromInt(kind))) {
            .none => {},
            .const_elem => {
                var constant = module.getConstant(arg);
                try constant.print(vm, writer);
            },
            .read => try writer.print("s{}", .{arg}),
        }
    }

    fn matchRangeBoundInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const slot = chunk.read(offset + 1);
        const side = chunk.read(offset + 2);
        try writer.print("{s} r{} {s}", .{ @tagName(self), slot, boundSideName(side) });
        return self.endMatchInstruction(chunk, writer, offset + 3);
    }

    fn matchStrEndInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const register = chunk.read(offset + 1);
        const end: []const u8 = switch (@as(MatchEnd, @enumFromInt(chunk.read(offset + 2)))) {
            .front => "prefix",
            .back => "suffix",
        };
        const constant_idx = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        var constant = module.getConstant(constant_idx);
        try writer.print("{s} r{} {s} ", .{ @tagName(self), register, end });
        try constant.print(vm, writer);
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchKeyInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const constant_idx = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        var constant = module.getConstant(constant_idx);
        try writer.print("{s} r{} r{}[", .{ @tagName(self), dst, src });
        try constant.print(vm, writer);
        try writer.writeAll("]");
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchMergeBoolInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const constant_idx = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        var constant = module.getConstant(constant_idx);
        try writer.print("{s} r{} r{} claim ", .{ @tagName(self), dst, src });
        try constant.print(vm, writer);
        return self.endMatchInstruction(chunk, writer, offset + 5);
    }

    fn matchMergeNumInstruction(self: OpCode, chunk: *Chunk, vm: VM, module: Module, writer: *Writer, offset: usize) !usize {
        const dst = chunk.read(offset + 1);
        const src = chunk.read(offset + 2);
        const constant_idx = (@as(u16, @intCast(chunk.read(offset + 3))) << 8) | chunk.read(offset + 4);
        const negate = chunk.read(offset + 5) != 0;
        var constant = module.getConstant(constant_idx);
        try writer.print("{s} r{} r{} - ", .{ @tagName(self), dst, src });
        try constant.print(vm, writer);
        if (negate) try writer.writeAll(" neg");
        return self.endMatchInstruction(chunk, writer, offset + 6);
    }

    fn byteInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte = chunk.read(offset + 1);
        try writer.print("{s} {}\n", .{ @tagName(self), byte });
        return offset + 2;
    }

    fn localInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const local = chunk.read(offset + 1);
        try writer.print("{s} l{}\n", .{ @tagName(self), local });
        return offset + 2;
    }

    fn charInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte = chunk.read(offset + 1);
        try writer.print("{s} '{c}'\n", .{ @tagName(self), byte });
        return offset + 2;
    }

    fn pushNumberInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte = chunk.read(offset + 1);
        try writer.print("{s} {}\n", .{ @tagName(self), @as(f64, @floatFromInt(byte)) });
        return offset + 2;
    }

    fn stringInstruction(self: OpCode, chunk: *Chunk, vm: VM, writer: *Writer, offset: usize, width: usize) !usize {
        var sid: u32 = 0;
        for (1..width + 1) |i| {
            sid = (sid << 8) | chunk.read(offset + i);
        }
        const str = vm.strings.get(@enumFromInt(sid));
        try writer.print("{s} \"{s}\"\n", .{ @tagName(self), str });
        return offset + 1 + width;
    }

    fn varInstruction(self: OpCode, chunk: *Chunk, vm: VM, writer: *Writer, offset: usize, width: usize) !usize {
        var sid: u32 = 0;
        for (1..width + 1) |i| {
            sid = (sid << 8) | chunk.read(offset + i);
        }
        const str = vm.strings.get(@enumFromInt(sid));
        try writer.print("{s} {s}\n", .{ @tagName(self), str });
        return offset + 1 + width;
    }

    fn pushNegNumberInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte = chunk.read(offset + 1);
        try writer.print("{s} {}\n", .{ @tagName(self), -@as(f64, @floatFromInt(byte)) });
        return offset + 2;
    }

    fn numberStringInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const byte = chunk.read(offset + 1);
        try writer.print("{s} {c}\n", .{ @tagName(self), byte });
        return offset + 2;
    }

    fn jumpInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        var jump = @as(u16, @intCast(chunk.read(offset + 1))) << 8;
        jump |= chunk.read(offset + 2);
        const target = @as(isize, @intCast(offset)) + 3 + jump;
        try writer.print("{s} {} -> {}\n", .{ @tagName(self), offset, target });
        return offset + 3;
    }

    fn jumpBackInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        var jump = @as(u16, @intCast(chunk.read(offset + 1))) << 8;
        jump |= chunk.read(offset + 2);
        const target = @as(isize, @intCast(offset)) + 3 - jump;
        try writer.print("{s} {} -> {}\n", .{ @tagName(self), offset, target });
        return offset + 3;
    }

    fn paramTypesInstruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const param_types = chunk.read(offset + 1);
        try writer.print("{s} {b:0>8}\n", .{ @tagName(self), param_types });
        return offset + 2;
    }

    fn paramTypes4Instruction(self: OpCode, chunk: *Chunk, writer: *Writer, offset: usize) !usize {
        const param_types = (@as(u32, @intCast(chunk.read(offset + 1))) << 24) |
            (@as(u32, @intCast(chunk.read(offset + 2))) << 16) |
            (@as(u32, @intCast(chunk.read(offset + 3))) << 8) |
            chunk.read(offset + 4);
        try writer.print("{s} {b:0>32}\n", .{ @tagName(self), param_types });
        return offset + 5;
    }
};
