//! Goal representation from creation through folding, binding, and lowering.
//! main_name identifies main in the dependency graph; main_order places it among
//! source-ordered lambdas. main_region retains the whole expression for diagnostics.
//! Imports are recorded in source order, including generated private inline aliases.

const std = @import("std");
const ArrayList = std.ArrayListUnmanaged;
const StringTable = @import("string_table.zig").FrontendStringTable;
const PathTable = @import("path_table.zig").PathTable;
const Region = @import("../region.zig").Region;
const Pattern = @import("pattern_tree.zig");

goals: ArrayList(RNode) = .empty,
constraint_sets: ArrayList(ConstraintSet) = .empty,
declarations: ArrayList(Declaration) = .empty,
main: ?NodeId = null,
main_name: ?PathTable.Id = null,
main_region: ?Region = null,
main_order: u64 = 0,
imports: ArrayList(Import) = .empty,

/// A disk or embedded-module import. Dumps expose public exports as bare names;
/// aliases qualify them, optionally under a selector. Private dumps are not re-exported.
pub const Import = struct {
    path: Path,
    target: Target,
    region: Region,

    pub const Path = union(enum) {
        file: []const u8,
        stdlib: []const u8,
    };

    pub const Target = union(enum) {
        dump: Dump,
        alias: Alias,
    };

    pub const Dump = struct {
        private: bool,
    };

    pub const Alias = struct {
        name: PathTable.Id,
        selector: ?PathTable.Id,
    };
};

pub const Goal = @This();
pub const NodeId = u32;
pub const SetId = u32;

/// Pipeline stages the goal ast moves through; printing is parameterized
/// by the stage reached before the dump.
pub const Stage = enum { created, folded, bound, lowered };

pub const RNode = struct {
    region: Region,
    node: GoalNode,
};

/// A named goal body. param_types uses set bits for value parameters and clear
/// bits for parser parameters; value declarations set every parameter bit.
pub const Declaration = struct {
    name: PathTable.Id,
    underscored: bool,
    params: ArrayList(PathTable.Id) = .empty,
    param_types: u32 = 0,
    body: NodeId,
    region: Region,
    ident_region: Region,
};

pub fn aliasTargetName(self: *const Goal, decl: *const Declaration) ?PathTable.Id {
    if (decl.params.items.len != 0) return null;
    return self.bareIdentName(decl.body);
}

fn bareIdentName(self: *const Goal, id: NodeId) ?PathTable.Id {
    return switch (self.goals.items[id].node) {
        .ident => |ident| ident.name,
        .call => |call| if (call.args.len == 0) self.bareIdentName(call.callee) else null,
        else => null,
    };
}

/// Whether evaluating the goal may bind a local. Lambdas are separate frames.
pub fn containsBind(self: *const Goal, id: NodeId) bool {
    return switch (self.goals.items[id].node) {
        .true, .false, .null, .string, .number_string, .number_float, .ident, .lambda => false,
        .match => true,
        .repeat => |repeat| repeat.count_test != null or self.containsBind(repeat.body),
        .call => |call| self.containsBind(call.callee) or for (call.args) |arg| {
            if (self.containsBind(arg)) break true;
        } else false,
        .seq => |seq| for (seq.goals.items) |goal| {
            if (self.containsBind(goal)) break true;
        } else false,
        .merge => |merge| self.containsBind(merge.left) or self.containsBind(merge.right),
        .mult => |mult| self.containsBind(mult.left) or self.containsBind(mult.right),
        .neg, .to_string => |inner| self.containsBind(inner),
        .range => |range| (if (range.lower) |lower| self.containsBind(lower) else false) or
            (if (range.upper) |upper| self.containsBind(upper) else false),
        .array => |elems| for (elems.items) |elem| {
            if (self.containsBind(elem)) break true;
        } else false,
        .object => |pairs| for (pairs.items) |pair| {
            if (self.containsBind(pair.key) or self.containsBind(pair.value)) break true;
        } else false,
        .alt => |arms| for (arms.items) |arm| {
            if (arm.guard) |guard| if (self.containsBind(guard)) break true;
            if (arm.body) |body| if (self.containsBind(body)) break true;
        } else false,
    };
}

pub const GoalType = enum {
    alt,
    seq,
    call,
    match,
    ident,
    neg,
    merge,
    mult,
    to_string,
    number_string,
    number_float,
    array,
    object,
    repeat,
    range,
    string,
    true,
    false,
    null,
    lambda,
};

/// Goal expressions: call invokes, ident evaluates, and lambda defers execution.
/// mult repeats a value by merging; repeat runs a parser. to_string preserves
/// strings and JSON-encodes other values for template interpolation.
pub const GoalNode = union(GoalType) {
    alt: ArrayList(AltArm),
    seq: Seq,
    call: Call,
    match: Match,
    ident: Ident,
    neg: NodeId,
    merge: Merge,
    mult: Mult,
    to_string: NodeId,
    number_string: NumberString,
    number_float: f64,
    array: ArrayList(NodeId),
    object: ArrayList(ObjectPair),
    repeat: Repeat,
    range: Range,
    string: []const u8,
    true,
    false,
    null,
    lambda: Lambda,
};

pub const AltArm = struct {
    guard: ?NodeId,
    body: ?NodeId,
};

/// Run every goal in order, propagating failure, then yield goals[result]. Goals
/// after the selected result still run and may fail.
pub const Seq = struct {
    goals: ArrayList(NodeId),
    result: u32,
};

/// An invocation. value_args uses set bits for value arguments and clear bits for
/// parser arguments, matching the declaration's parameter-kind bitset.
pub const Call = struct {
    callee: NodeId,
    args: []NodeId,
    value_args: u32,
};

/// An identifier's surface kind and binding result. Binding resolves names to
/// frame slots or module globals; placeholders never read a value.
pub const Ident = struct {
    name: PathTable.Id,
    builtin: bool,
    underscored: bool,
    kind: Kind,
    resolution: Resolution = .unresolved,

    pub const Kind = enum { parser, value };

    pub const Resolution = union(enum) {
        unresolved,
        local: u8,
        global,
        placeholder,
    };
};

/// A local occurrence's frame slot and diagnostic name. Lambda captures occupy
/// the first slots.
pub const LocalSlot = struct {
    slot: u8,
    name: PathTable.Id,
};

/// A destructure pattern retained through folding, then decomposed into places and
/// arms. Arms share interned places; place 0 is the scrutinee.
pub const Match = struct {
    scrutinee: NodeId,
    pattern: *Pattern.RNode,
    places: ArrayList(PlaceDef),
    arms: ArrayList(MatchArm),
};

/// Index in the owning places list; place 0 is the root.
pub const PlaceId = u32;

/// A compile-time projection from the root value at place 0. Element indices count
/// from either end; slices exclude front/back lengths. Object rests exclude claimed
/// keys. Search and solve results belong to nested ConstraintSets instead.
pub const PlaceDef = union(enum) {
    scrutinee,
    elem: struct { src: PlaceId, index: u8 },
    elem_back: struct { src: PlaceId, index: u8 },
    slice: struct { src: PlaceId, front: u8, back: u8 },
    key: struct { src: PlaceId, sid: StringTable.Id },
    members_rest: struct { src: PlaceId },
};

pub const MatchArm = struct {
    constraints: ArrayList(Constraint),
    region: Region,
    object_keys: []const ObjectKeys = &.{},
    /// Slots an empty repeat may leave unbound; null once the arm has matched.
    null_after: []const u8 = &.{},
};

/// Constraints on one synthetic scrutinee at place 0, used for repeat counts and
/// composite sub-patterns. Match arms instead share their match's places.
/// Object-key lists are populated after binding.
pub const ConstraintSet = struct {
    places: ArrayList(PlaceDef),
    constraints: ArrayList(Constraint),
    region: Region,
    object_keys: []const ObjectKeys = &.{},
};

/// Constant object keys in constraint order, grouped by place. Claims seed from
/// these lists; rests without claim arrays subtract them directly.
pub const ObjectKeys = struct {
    place: PlaceId,
    keys: []const StringTable.Id,

    /// The keys on place; empty when the scope names none.
    pub fn of(object_keys: []const ObjectKeys, place: PlaceId) []const StringTable.Id {
        for (object_keys) |group| {
            if (group.place == place) return group.keys;
        }
        return &.{};
    }
};

pub const ValueType = enum {
    array,
    object,
    string,
    number,
    boolean,
    null,
};

/// A merge, template, or repeat operand. Binding analysis replaces local with bind,
/// read, or global. Placeholders absorb residuals; expr compares an evaluated value;
/// sub matches a structural pattern rooted at this part's portion of the value.
pub const Part = union(enum) {
    placeholder,
    local: PathTable.Id,
    bind: LocalSlot,
    read: LocalSlot,
    global: PathTable.Id,
    expr: NodeId,
    sub: SetId,
};

/// A range bound or repeat cap. Binding classifies locals as reads or binders;
/// unbound caps are cleared. Compound solve limits bind bare locals, while expr
/// limits evaluate using bound reads.
pub const Limit = union(enum) {
    none,
    local: PathTable.Id,
    bind: LocalSlot,
    read: LocalSlot,
    global: PathTable.Id,
    expr: NodeId,
    solve: NodeId,
};

/// A test or solve at a projected place. Lowering selects execution after binding.
/// Merge types are structural when known, otherwise inferred at runtime. Object
/// repeat claims consume disjoint member groups; exact claims require full coverage.
pub const Constraint = struct {
    kind: Kind,
    region: Region,
    lowering: Lowering = .unclassified,
    /// Slots an empty repeat may leave unbound that this constraint reads;
    /// null before it runs when still unbound.
    null_before: []const u8 = &.{},

    /// Constraint execution order is chosen by analysis; only relative eval_eq order
    /// follows source order. Binding classifies local occurrences, and lowering chooses
    /// execution steps. Lengths count array elements or string bytes. Composite solves
    /// allow at most one unbound part; repeat count factors multiply. Object searches
    /// commit to the first matching unclaimed member. A repeat that matches no
    /// chunk leaves the slots in empty_unbound unbound; a maybe_bound bind
    /// compares when the slot already holds a value.
    pub const Kind = union(enum) {
        is_type: struct { place: PlaceId, ty: ValueType },
        len_eq: struct { place: PlaceId, len: u8 },
        len_min: struct { place: PlaceId, len: u8 },
        str_prefix: struct { place: PlaceId, literal: []const u8 },
        str_suffix: struct { place: PlaceId, literal: []const u8 },
        keys_exact: struct { place: PlaceId, count: u8 },
        keys_min: struct { place: PlaceId, count: u8 },
        has_key: struct { place: PlaceId, sid: StringTable.Id },
        eq_const: struct { place: PlaceId, value: NodeId },
        in_range: struct { place: PlaceId, lower: Limit, upper: Limit },
        local: struct { place: PlaceId, name: PathTable.Id },
        bind: struct { place: PlaceId, slot: u8, name: PathTable.Id, maybe_bound: bool = false },
        eq_slot: struct { place: PlaceId, slot: u8, name: PathTable.Id },
        eq_global: struct { place: PlaceId, name: PathTable.Id },
        eval_eq: struct { place: PlaceId, expr: NodeId },
        negated: struct { place: PlaceId, count: u32, part: Part },
        solve_merge: struct {
            place: PlaceId,
            parts: ArrayList(Part),
            solvable_index: ?u32,
            ty: ?ValueType,
        },
        match_template: struct { place: PlaceId, segments: ArrayList(Segment) },
        solve_repeat: struct {
            place: PlaceId,
            pattern: Part,
            count_factors: ArrayList(Part),
            solvable_index: ?u32,
            empty_unbound: []const u8 = &.{},
        },
        search_key: struct { place: PlaceId, key: SetId, value: SetId, value_first: bool = false },
        claim_members: ClaimMembers,
    };

    pub const ClaimMembers = struct {
        place: PlaceId,
        pattern: Part,
        count_factors: ArrayList(Part),
        solvable_index: ?u32,
        exact: bool,
        empty_unbound: []const u8 = &.{},
    };
};

pub const Segment = union(enum) {
    literal: []const u8,
    part: Part,
};

/// Whether a pattern goal folds to a constant runtime value.
pub fn constPatternNode(self: *const Goal, id: NodeId) bool {
    return switch (self.goals.items[id].node) {
        .string, .number_float, .number_string, .true, .false, .null => true,
        .neg => |inner| self.constPatternNode(inner),
        else => false,
    };
}

pub fn constNumberNode(self: *const Goal, id: NodeId) bool {
    return switch (self.goals.items[id].node) {
        .number_float, .number_string => true,
        .neg => |inner| self.constNumberNode(inner),
        else => false,
    };
}

pub fn constStringNode(self: *const Goal, id: NodeId) bool {
    return self.goals.items[id].node == .string;
}

pub fn constBoolNode(self: *const Goal, id: NodeId) ?bool {
    return switch (self.goals.items[id].node) {
        .true => true,
        .false => false,
        else => null,
    };
}

/// Return the segments of a single root template constraint, or null. These
/// segments can be spliced into an enclosing template or string merge.
pub fn templateSubTemplate(self: *const Goal, set_id: SetId) ?[]const Segment {
    const set = &self.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return null;
    return switch (set.constraints.items[0].kind) {
        .match_template => |c| if (c.place == 0) c.segments.items else null,
        else => null,
    };
}

/// The set's constraint when it is the only one and it tests the set's
/// root value (place 0); null otherwise.
pub fn soleRootConstraint(self: *const Goal, set_id: SetId) ?*const Constraint {
    const set = &self.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return null;
    const constraint = &set.constraints.items[0];
    const place = switch (constraint.kind) {
        inline else => |c| c.place,
    };
    return if (place == 0) constraint else null;
}

/// Return the primary place tested or bound by a repeat-chunk constraint,
/// or null for unsupported kinds.
pub fn constraintPrimaryPlace(kind: Constraint.Kind) ?PlaceId {
    return switch (kind) {
        .is_type => |c| c.place,
        .len_eq => |c| c.place,
        .keys_exact => |c| c.place,
        .has_key => |c| c.place,
        .str_prefix => |c| c.place,
        .str_suffix => |c| c.place,
        .bind => |c| c.place,
        .eq_slot => |c| c.place,
        .eq_const => |c| c.place,
        .eq_global => |c| c.place,
        .in_range => |c| c.place,
        else => null,
    };
}

/// Execution strategy chosen after binding and consumed by match-step emission.
pub const Lowering = union(enum) {
    unclassified,
    step,
    template: TemplateLowering,
    merge: MergeLowering,
    repeat: RepeatLowering,
    claim: ClaimLowering,
    search: SearchKey,
    unsupported,
};

/// Search strategy: probe a known key, or scan unclaimed members and bind,
/// structurally match, or ignore each candidate key.
pub const SearchKey = union(enum) {
    probe: KeyProbe,
    scan_bind: u8,
    scan_match,
    scan_any,
};

/// Where a probed search key's value comes from.
pub const KeyProbe = union(enum) {
    slot: u8,
    global: PathTable.Id,
    expr: NodeId,
};

/// Object-repeat claim strategy. Each group claims pair_len members. Exact
/// all-placeholder chunks need no loop. A null count denotes an inexact repeat
/// with a known count product; other counts solve from the member surplus.
pub const ClaimLowering = struct {
    pair_len: u8,
    all_placeholder: bool,
    count: ?RepeatCountLowering,
};

pub const MergeLowering = union(enum) {
    number: NumMergeStep,
    boolean: BoolMergeStep,
    array_span: []const ArrayMergePart,
    object_claim: []const ObjectMergePart,
    eval,
    string_cursor: []const TemplateSeg,
};

pub const MergeStep = union(enum) {
    number: NumMergeStep,
    boolean: BoolMergeStep,
};

/// Numeric residual strategy. Terms are added or subtracted after folded constants;
/// negate reverses the residual sign before matching the leftover.
pub const NumMergeStep = struct {
    part_index: usize,
    negate: bool,
    leftover: Leftover,
    terms: []const Term,

    /// A known part evaluated at match time: a read, a global, or an expression.
    pub const Term = struct {
        part: Part,
        negate: bool,
    };

    /// The numeric residual's consumer. A sub-pattern receives it in a child window.
    pub const Leftover = union(enum) {
        bind: u8,
        read: u8,
        placeholder,
        sub: SetId,
    };
};

/// Boolean residual strategy. static_true is the OR of all literal parts except
/// the leftover.
pub const BoolMergeStep = struct {
    part_index: usize,
    leftover: Leftover,
    static_true: bool,

    /// The part that takes the residual, binding or comparing a slot.
    pub const Leftover = union(enum) {
        bind: u8,
        read: u8,
        placeholder,
    };
};

/// Array-part cursor strategy: compare a runtime value, slice a fixed-length chunk
/// for a child window, or give the residual span to a bind or placeholder.
pub const ArrayMergePart = union(enum) {
    value,
    chunk: u8,
    solvable,
};

/// Object-part claim strategy: claim a runtime object, a constrained group, or a
/// known number of repeated groups. The solvable part takes the unclaimed rest.
pub const ObjectMergePart = union(enum) {
    value,
    group,
    repeat: struct { chunk: SetId, pair_len: u8, count_factors: []const Part, empty_unbound: []const u8 },
    solvable,
};

/// Repeat strategy. Array chunks need a loop only when they constrain elements
/// beyond the root type and length; object searches claim disjoint member groups.
pub const RepeatLowering = union(enum) {
    value: RepeatCountLowering,
    chunk,
    range: struct { limits: RangeLimits, count: RepeatCountLowering },
    array: struct { len: u8, needs_loop: bool, count: RepeatCountLowering },
    object: struct { len: u8, count: RepeatCountLowering },
    object_search: struct { pair_len: u8, count: RepeatCountLowering },
    identity,
};

pub const RangeLimits = struct { lower: Limit, upper: Limit };

/// Count-solving strategy. A single factor tests directly; a product divides out
/// evaluable scalars, then binds or range-checks the residual.
pub const RepeatCountLowering = union(enum) {
    single,
    product: ?RangeFactor,
};

pub const RangeFactor = struct {
    index: u32,
    limits: RangeLimits,
};

/// Static templates surround one bind/placeholder with at most 255 literal bytes.
/// Other supported shapes use cursor segments.
pub const TemplateLowering = union(enum) {
    static,
    cursor: []const TemplateSeg,
};

/// A template or string-merge cursor segment. Constants fold into adjacent literals;
/// values stringify before comparison; character ranges decode one codepoint.
/// Nested templates are flattened into this list.
pub const TemplateSeg = union(enum) {
    literal: []const u8,
    constant: NodeId,
    value: Part,
    char_range: RangeLimits,
    solvable: TemplateSolvable,
};

/// Consume a template's residual byte range. Raw and repeat patterns use the
/// substring directly; ranges and merges cast to their type; structural patterns
/// parse JSON before matching in a child window.
pub const TemplateSolvable = union(enum) {
    raw: Part,
    range_cast: RangeLimits,
    merge_cast: struct { set: SetId, step: MergeStep },
    repeat: SetId,
    structural: SetId,
};

pub const Merge = struct {
    left: NodeId,
    right: NodeId,
};

pub const Mult = struct {
    left: NodeId,
    right: NodeId,
};

pub const ObjectPair = struct {
    key: NodeId,
    value: NodeId,
};

pub const Lambda = struct {
    parent_name: ?PathTable.Id,
    name: PathTable.Id,
    body: NodeId,
    captures: ArrayList(StringTable.Id) = .empty,
};

/// Greedy parser repetition with an optional cap and an iteration-count pattern.
/// Decomposition derives cap and count_test; binding clears caps with unbound reads.
/// The count test enforces exactness, minimums, and count bindings.
pub const Repeat = struct {
    body: NodeId,
    count_pattern: *Pattern.RNode,
    cap: Limit,
    count_test: ?SetId,
};

pub const Range = struct {
    lower: ?NodeId,
    upper: ?NodeId,
};

pub const NumberString = struct {
    number: []const u8,
    negated: bool,

    pub fn toFloat(self: NumberString) error{InvalidCharacter}!f64 {
        const f = try std.fmt.parseFloat(f64, self.number);
        return if (self.negated) -f else f;
    }

    pub fn negate(self: NumberString) NumberString {
        return .{
            .number = self.number,
            .negated = !self.negated,
        };
    }
};
