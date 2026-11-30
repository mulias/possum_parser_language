const std = @import("std");
const ArrayList = std.ArrayListUnmanaged;
const StringTable = @import("string_table.zig").FrontendStringTable;
const PathTable = @import("path_table.zig").PathTable;
const Region = @import("../region.zig").Region;
const Pattern = @import("pattern_tree.zig");

goals: ArrayList(RNode) = .empty,
// Nested constraint scopes referenced by SetId: composite constraint
// sub-patterns and repeat count tests.
constraint_sets: ArrayList(ConstraintSet) = .empty,
declarations: ArrayList(Declaration) = .empty,
main: ?NodeId = null,
// The generated name of main's anonymous-function node in the dependency
// graph; binding analysis resolves main's locals against it.
main_name: ?PathTable.Id = null,
// The source region of main's bare expression, for main's function elem
// and diagnostics. The body node's own region can be narrower (a template
// interpolation, say), so the whole-expression region is kept separately.
main_region: ?Region = null,
// The number of anonymous functions created before main was finalized.
// main is inserted into the dependency graph at this point in
// anonymous-function creation order, matching where its body's lambdas and
// any later declarations' lambdas fall.
main_order: u64 = 0,
// Module imports, in source-traversal order: top-level dumps and alias
// declarations, plus the private aliases synthesized for inline import
// expressions. The frontend wires each into the dependency resolver; the
// list is consumed building the graph and ignored afterward.
imports: ArrayList(Import) = .empty,

pub const Import = struct {
    path: Path,
    target: Target,
    region: Region,

    pub const Path = union(enum) {
        // A disk path from a string literal.
        file: []const u8,
        // A logical embedded-module name like "stdlib/json".
        stdlib: []const u8,
    };

    pub const Target = union(enum) {
        // Unqualified: every public export of the module is visible bare.
        // A private dump ('_!') is not re-exported to importing modules.
        dump: Dump,
        // Qualified: names prefixed with the alias resolve among the
        // module's public exports, optionally re-rooted on a selector.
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

// Pipeline stages the goal ast moves through; printing is parameterized
// by the stage reached before the dump.
pub const Stage = enum { created, folded, bound, lowered };

pub const RNode = struct {
    region: Region,
    node: GoalNode,
};

pub const Declaration = struct {
    name: PathTable.Id,
    underscored: bool,
    params: ArrayList(PathTable.Id) = .empty,
    // Per-parameter parser/value kinds, matching the backend
    // Function.ParamTypes bitset: bit i set means params[i] is a value, unset
    // a parser. Value declarations have every param bit set.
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

// `call` is the only invoking construct: functions are applied, literal
// parser elems parse themselves. A bare `ident` always evaluates to its
// value, never invokes — the inverse of the surface reading, where a bare
// parser name in operand position runs. `lambda` is the only deferring
// construct.
pub const GoalNode = union(GoalType) {
    alt: ArrayList(AltArm),
    seq: Seq,
    call: Call,
    match: Match,
    ident: Ident,
    neg: NodeId,
    merge: Merge,
    // Value multiplication `V1 * V2`: merge the left value with itself
    // right times, per Elem.repeat. Parser repetition stays `repeat`.
    mult: Mult,
    // Stringify the result: identity on strings, JSON encoding otherwise.
    // String templates desugar to merge chains of literal segments and
    // to_string-wrapped interpolations; there is no template goal node.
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

// Run goals in order; any failure propagates. The result is
// goals.items[result]: take-right and `$` use the last index, take-left
// index 0. Goals after the result position still run (and can still fail)
// before the seq yields.
pub const Seq = struct {
    goals: ArrayList(NodeId),
    result: u32,
};

pub const Call = struct {
    callee: NodeId,
    args: []NodeId,
    // Bit i set means args[i] is a value, unset a parser, matching the
    // Function.ParamTypes bitset the backend asserts against. Args past
    // bit 31 are unrepresentable; the compiler rejects such calls.
    value_args: u32,
};

pub const Ident = struct {
    name: PathTable.Id,
    builtin: bool,
    underscored: bool,
    // The surface kind of the identifier's position: a parser name is
    // invoked and never becomes a local, a value name evaluates and an
    // unresolved one becomes a frame local. The dependency resolver keys
    // its parser-vs-value resolution on this.
    kind: Kind,
    // Filled by binding analysis: an eval-position ident is a frame-local
    // read or a module-level constant/function reference. No resolution
    // survives the bound stage except placeholder (`_` never reads).
    resolution: Resolution = .unresolved,

    pub const Kind = enum { parser, value };

    pub const Resolution = union(enum) {
        unresolved,
        local: u8,
        global,
        placeholder,
    };
};

// A classified local-variable occurrence: the frame slot (index into the
// owning function's locals, captures first for lambdas) plus the name for
// printing and diagnostics.
pub const LocalSlot = struct {
    slot: u8,
    name: PathTable.Id,
};

pub const Match = struct {
    scrutinee: NodeId,
    // The destructure pattern, carried from build through the fold. The
    // lowering sweep decomposes it into places and arms; before that pass
    // places and arms are empty.
    pattern: *Pattern.RNode,
    // Interned per match and shared by all arms, so cross-arm factoring is
    // place-id comparison.
    places: ArrayList(PlaceDef),
    arms: ArrayList(MatchArm),
};

pub const PlaceId = u32; // index into the owning places list; 0 = root

// A compile-time address for a value statically reachable from the root.
// Values discovered by search or produced by solving are not places; they
// live in the nested ConstraintSet of the composite that discovers them.
// Evaluation results are not places either: eval_eq compares in place.
pub const PlaceDef = union(enum) {
    // The tested value: a match scrutinee or a ConstraintSet's root.
    scrutinee,
    // `First` in `[First, ...Rest]`. Index is u8: the match-step ops
    // encode it in one byte, and goal creation rejects larger patterns.
    elem: struct { src: PlaceId, index: u8 },
    // `Last` in `[...Front, Last]`
    elem_back: struct { src: PlaceId, index: u8 },
    // `Middle` in `[First, ...Middle, Last]`
    slice: struct { src: PlaceId, front: u8, back: u8 },
    // "foo" in `{"foo": Bar}`
    key: struct { src: PlaceId, sid: StringTable.Id },
    // `Rest` in `{"foo": Bar, ...Rest}`: the object minus the members
    // the arm's has_key constraints on src claim.
    members_rest: struct { src: PlaceId },
};

pub const MatchArm = struct {
    constraints: ArrayList(Constraint),
    guard: ?NodeId, // residual guard after head-test extraction
    body: ?NodeId, // null: result is the scrutinee value
    region: Region,
    // Chosen by the lowering pass once the ast is bound.
    object_keys: []const ObjectKeys = &.{},
};

// A constraint scope rooted at one tested value: place 0 is the value
// under test. Used wherever a pattern applies to a synthetic scrutinee
// (repeat counts, composite sub-patterns). Match does not use this: its
// places list lives at the match level because arms share it.
pub const ConstraintSet = struct {
    places: ArrayList(PlaceDef),
    constraints: ArrayList(Constraint),
    region: Region,
    // Chosen by the lowering pass once the ast is bound.
    object_keys: []const ObjectKeys = &.{},
};

// The const keys a scope's has_key constraints name on one object place,
// in constraint order. A claim array seeds from them and an object rest
// without a claim array subtracts them.
pub const ObjectKeys = struct {
    place: PlaceId,
    keys: []const StringTable.Id,

    // The keys on place; empty when the scope names none.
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

// One part of a solvable composite: a merge part, a template
// interpolation, or a repeat operand.
pub const Part = union(enum) {
    // `_`: constrains nothing, absorbs the leftover.
    placeholder,
    // A bare variable; binding analysis decides binder vs read. As a
    // merge part, an unbound local is the solvable rest. Does not
    // survive the bound stage.
    local: PathTable.Id,
    // Classified by binding analysis: an unbound local the match solves
    // for and binds.
    bind: LocalSlot,
    // Classified by binding analysis: a bound local compared by value.
    read: LocalSlot,
    // Classified by binding analysis: a module-level constant compared
    // by value.
    global: PathTable.Id,
    // A constant or evaluable expression goal, compared by value.
    expr: NodeId,
    // A structural sub-pattern; the set is rooted at the part's portion
    // of the composite value.
    sub: SetId,
};

pub const Limit = union(enum) {
    none,
    // A bare local: bound compares, unbound binds the matched value and
    // imposes no limit. Does not survive the bound stage.
    local: PathTable.Id,
    // Classified by binding analysis: an unbound range limit binds the
    // matched value. Never appears as a repeat cap (unbound caps clear).
    bind: LocalSlot,
    // Classified by binding analysis: a bound local compared by value.
    read: LocalSlot,
    // Classified by binding analysis: a module-level constant.
    global: PathTable.Id,
    // Evaluated at match time; every read must be bound.
    expr: NodeId,
    // Classified by binding analysis: a compound limit with a bare local
    // that binds, to be solved from the matched value.
    solve: NodeId,
};

pub const Constraint = struct {
    kind: Kind,
    region: Region,
    // Chosen by the lowering pass once the ast is bound.
    lowering: Lowering = .unclassified,

    // Semantically a set: execution order is an analysis result, not an
    // IR property. Only eval_eq order relative to other eval_eq
    // constraints is preserved from source.
    pub const Kind = union(enum) {
        // shape tests. len_eq/len_min measure array elements or string
        // bytes, directed by the place's is_type. str_prefix/str_suffix
        // compare literal bytes at a string place's ends without
        // materializing a substring. len/count are u8: the match-step ops
        // encode them in one byte, and goal creation rejects larger
        // patterns.
        is_type: struct { place: PlaceId, ty: ValueType },
        len_eq: struct { place: PlaceId, len: u8 },
        len_min: struct { place: PlaceId, len: u8 },
        str_prefix: struct { place: PlaceId, literal: []const u8 },
        str_suffix: struct { place: PlaceId, literal: []const u8 },
        keys_exact: struct { place: PlaceId, count: u8 },
        keys_min: struct { place: PlaceId, count: u8 },
        has_key: struct { place: PlaceId, sid: StringTable.Id },
        // point tests
        eq_const: struct { place: PlaceId, value: NodeId },
        in_range: struct { place: PlaceId, lower: Limit, upper: Limit },
        // A variable occurrence. Binding analysis classifies each as
        // binder, bound read, or global reference (a zero-arity function
        // global evaluates per match, mirroring the solver's const_fn).
        // Does not survive the bound stage.
        local: struct { place: PlaceId, name: PathTable.Id },
        // Classified occurrences: bind writes the place's value into the
        // slot; eq_slot compares against the bound slot; eq_global
        // compares against the resolved module-level constant.
        bind: struct { place: PlaceId, slot: u8, name: PathTable.Id },
        eq_slot: struct { place: PlaceId, slot: u8, name: PathTable.Id },
        eq_global: struct { place: PlaceId, name: PathTable.Id },
        // Evaluate expr (a call or evaluable expression goal) and compare
        // the result against the place.
        eval_eq: struct { place: PlaceId, expr: NodeId },
        // Numeric negation applied count times before matching part.
        negated: struct { place: PlaceId, count: u32, part: Part },
        // composites: nested constraint scopes, never factored.
        // solvable_index is filled by binding analysis; a second
        // solvable part is the one-unbound-part compile error.
        solve_merge: struct {
            place: PlaceId,
            parts: ArrayList(Part),
            solvable_index: ?u32,
            // The merge's static type: the first structurally typed part
            // names it at creation, and conflicting static part types are
            // creation-time errors. Null = no structural part, resolved
            // from part values at match time.
            ty: ?ValueType,
        },
        match_template: struct { place: PlaceId, segments: ArrayList(Segment) },
        // The pattern is repeated the product of count_factors times. A
        // nested `*` chain flattens into the factor list, so the counts
        // multiply. solvable_index is filled by binding analysis; a second
        // solvable (unbound) factor is the one-unbound-part compile error,
        // as for solve_merge.
        solve_repeat: struct {
            place: PlaceId,
            pattern: Part,
            count_factors: ArrayList(Part),
            solvable_index: ?u32,
        },
        // Search the object's unmatched members for one whose key and
        // value match the nested scopes; commit to the first success.
        search_key: struct { place: PlaceId, key: SetId, value: SetId },
        // An object merge's repeat part (`{...(chunk * count), ...Rest}`):
        // claim count-many disjoint groups of the object's members, each
        // matching the chunk sub-pattern, into a claim array. The remaining
        // members feed a members_rest place. count_factors multiply like
        // solve_repeat's; solvable_index (filled by binding analysis) names
        // the one unbound factor the count solve binds. exact is true when
        // no rest part follows: the member count is then determined by
        // divisibility and coverage rather than a keys_exact test.
        claim_members: ClaimMembers,
    };

    pub const ClaimMembers = struct {
        place: PlaceId,
        pattern: Part,
        count_factors: ArrayList(Part),
        solvable_index: ?u32,
        exact: bool,
    };
};

pub const Segment = union(enum) {
    literal: []const u8,
    part: Part,
};

// A goal node that the compiler folds to a constant elem.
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

// A sub-pattern that is itself a template — a single match_template on
// place 0 — whose segments splice inline into the enclosing template
// or string merge.
pub fn templateSubTemplate(self: *const Goal, set_id: SetId) ?[]const Segment {
    const set = &self.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return null;
    return switch (set.constraints.items[0].kind) {
        .match_template => |c| if (c.place == 0) c.segments.items else null,
        else => null,
    };
}

// The set's constraint when it is the only one and it tests the set's
// root value (place 0); null otherwise.
pub fn soleRootConstraint(self: *const Goal, set_id: SetId) ?*const Constraint {
    const set = &self.constraint_sets.items[set_id];
    if (set.constraints.items.len != 1) return null;
    const constraint = &set.constraints.items[0];
    const place = switch (constraint.kind) {
        inline else => |c| c.place,
    };
    return if (place == 0) constraint else null;
}

// The place a constraint primarily tests or binds, across the kinds a
// repeat chunk admits (repeatArrayLen); null for kinds it never
// contains.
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

// How one constraint of a match window lowers to steps. Chosen by the
// frontend lowering pass (goal_lowering.zig) and read by the compiler's
// window layout and emitters.
pub const Lowering = union(enum) {
    // Not yet chosen.
    unclassified,
    step,
    template: TemplateLowering,
    merge: MergeLowering,
    repeat: RepeatLowering,
    claim: ClaimLowering,
    search: SearchKey,
    unsupported,
};

// How a search pair (search_key) selects the member its value matches,
// read from the key sub-pattern.
pub const SearchKey = union(enum) {
    // A known key probes its member directly: the key is pushed, then
    // MatchClaimKey looks it up.
    probe: KeyProbe,
    // An unknown key scans for the first unclaimed member, then binds the
    // key to this slot, matches it against the key sub-pattern in a child
    // window, or accepts any key.
    scan_bind: u8,
    scan_match,
    scan_any,
};

// Where a probed search key's value comes from.
pub const KeyProbe = union(enum) {
    slot: u8,
    global: PathTable.Id,
    expr: NodeId,
};

// An object merge's repeat part (claim_members): each group claims
// pair_len members.
pub const ClaimLowering = struct {
    pair_len: u8,
    // An all-placeholder chunk ({_: _}) constrains no member, so the
    // exact shape needs no group loop.
    all_placeholder: bool,
    // The exact (no-rest) shape solves its count from the member
    // surplus; null for the inexact shape, whose count is a known
    // product.
    count: ?RepeatCountLowering,
};

pub const MergeLowering = union(enum) {
    number: NumMergeStep,
    boolean: BoolMergeStep,
    // One role per merge part, in part order.
    array_span: []const ArrayMergePart,
    object_claim: []const ObjectMergePart,
    eval,
    string_cursor: []const TemplateSeg,
};

pub const MergeStep = union(enum) {
    number: NumMergeStep,
    boolean: BoolMergeStep,
};

pub const NumMergeStep = struct {
    part_index: usize,
    negate: bool,
    leftover: Leftover,
    // A non-leftover part evaluates at match time (a bound read,
    // global, or call) rather than folding to a compile-time constant,
    // so the residual subtracts it with a MatchSubtractEval step.
    has_runtime_part: bool,

    // The part that takes the residual. bind/read/placeholder take it
    // into a slot; sub feeds it as the scrutinee of a nested structural
    // sub-pattern (a repeat or range) matched in a child window.
    pub const Leftover = union(enum) {
        bind: u8,
        read: u8,
        placeholder,
        sub: SetId,
    };
};

pub const BoolMergeStep = struct {
    part_index: usize,
    leftover: Leftover,
    // The logical OR of every literal-bool part but the leftover.
    static_true: bool,

    // The part that takes the residual, binding or comparing a slot.
    pub const Leftover = union(enum) {
        bind: u8,
        read: u8,
        placeholder,
    };
};

// How an array-merge part matches on the span cursor.
pub const ArrayMergePart = union(enum) {
    // A runtime array value compared element-wise at the cursor.
    value,
    // A fixed-length structural array of this many elements, sliced at
    // the cursor and matched in a child window. An empty one slices
    // nothing.
    chunk: u8,
    // The bind or placeholder taking the residual span.
    solvable,
};

// How an object-merge part claims members.
pub const ObjectMergePart = union(enum) {
    // A runtime object value claimed whole.
    value,
    // A constrained-pair object claimed by one repeat group.
    group,
    // An object repeat claiming count-many groups of its chunk. The count
    // is a known product of the factors.
    repeat: struct { chunk: SetId, pair_len: u8, count_factors: []const Part },
    // The bind or placeholder taking the unclaimed rest.
    solvable,
};

pub const RepeatLowering = union(enum) {
    value: RepeatCountLowering,
    chunk,
    range: struct { limits: RangeLimits, count: RepeatCountLowering },
    // `needs_loop`: the chunk constrains more than the root array's type
    // and length, so each chunk is matched in a loop.
    array: struct { len: u8, needs_loop: bool, count: RepeatCountLowering },
    object: struct { len: u8, count: RepeatCountLowering },
    object_search: struct { pair_len: u8, count: RepeatCountLowering },
    identity,
};

pub const RangeLimits = struct { lower: Limit, upper: Limit };

// How a repeat's count factors solve against the derived count.
pub const RepeatCountLowering = union(enum) {
    // A lone factor tested against the derived count by its own steps.
    single,
    // A product: the evaluable scalars divide the derived count and the
    // unbound solvable, if any, binds the residual. A range factor solves
    // or bound-checks the residual after the scalars divide out.
    product: ?RangeFactor,
};

pub const RangeFactor = struct {
    index: u32,
    limits: RangeLimits,
};

pub const TemplateLowering = union(enum) {
    // Path A: literals around exactly one bind/placeholder, ≤255
    // literal bytes — the static prefix/suffix/slice layout, no cursor
    // registers.
    static,
    // Path B: cursor registers chomp each segment; handles const-fold,
    // value, range, no-solvable, and structural-cast shapes.
    cursor: []const TemplateSeg,
};

// One cursor-path segment of a template or string merge. A template
// sub-pattern's segments splice inline (concatenation is associative), so
// the list holds no nested templates.
pub const TemplateSeg = union(enum) {
    literal: []const u8,
    // A constant expression: the compiler folds it into the adjacent
    // literal bytes.
    constant: NodeId,
    // A bound read, global, or evaluable call: evaluated, stringified, and
    // byte-compared (MatchSpanVal). Never the solvable.
    value: Part,
    // A character range sub-pattern: MatchStrChar + range test. Never the
    // solvable.
    char_range: RangeLimits,
    solvable: TemplateSolvable,
};

// How a template's one solvable segment takes its byte range.
pub const TemplateSolvable = union(enum) {
    // A bare binder or placeholder: the raw substring.
    raw: Part,
    // A numeric range: cast to a number, then range-tested.
    range_cast: RangeLimits,
    // A number or boolean merge: cast to its type, then the merge
    // residual runs against it.
    merge_cast: struct { set: SetId, step: MergeStep },
    // A repeat: the substring is matched in a child window, no cast.
    repeat: SetId,
    // An array or object: the substring parses as JSON and matches in a
    // child window.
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

// Greedy loop up to an optional cap, then an ordinary pattern test of the
// iteration count. Exactness, minimums, and count binding all live in
// count_test; cap only bounds how many attempts run. Populated at
// creation whenever the count pattern implies one (exact counts, bare
// locals, upper range limits, evaluable expressions); binding analysis
// keeps a cap whose reads are all bound and clears it otherwise.
pub const Repeat = struct {
    body: NodeId,
    // The count pattern, carried from build through the fold. The lowering
    // sweep derives cap and count_test from it; before that pass cap is
    // .none and count_test is null.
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
