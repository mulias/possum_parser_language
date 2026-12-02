const std = @import("std");
const builtin = @import("builtin");
const Ast = @import("frontend/parsed_ast.zig").Ast;
const formatter = @import("frontend/formatter.zig");
const Region = @import("region.zig").Region;
const VM = @import("runtime.zig").VM;
const Elem = @import("runtime.zig").Elem;
const writers = @import("testing.zig").writers;

const allocator = std.testing.allocator;
const repro_io = std.Io.Threaded.global_single_threaded.io();
const Smith = std.testing.Smith;
const Node = *Ast.RNode;
const Nodes = std.ArrayList(Node);
const region = Region.new(0, 0);

test "vm-patterns" {
    try std.testing.fuzz({}, fuzzMatch, .{
        .corpus = &.{
            &seed(&.{ 0, 7, 6, 1, 5 }), // Object rest with an array rest inside it.
            &seed(&.{ 1, 4, 3 }), // Repeat four chunks.
            &seed(&.{ 2, 5, 3 }), // Search with nonempty input.
        },
    });
}

test "vm-patterns instruction limit" {
    var vm = VM.create();
    try vm.init(allocator, writers, .{ .includeStdlib = false, .io = std.testing.io });
    defer vm.deinit();

    vm.input = "x";
    try vm.compile("budget-test", "\"x\"");
    try std.testing.expectError(error.InstructionLimitExceeded, vm.runBounded(1));
    try std.testing.expectEqual(1, vm.inputOffset);
    try vm.runBounded(1);
    try std.testing.expect(vm.peek(0).isSuccess());
}

test "vm-robustness" {
    try std.testing.fuzz({}, fuzzRobustness, .{
        .corpus = &.{
            &seed(&.{ 0, 4 }), // Nonnumeric repeat count.
            &seed(&.{ 1, 7 }), // Nonstring computed key.
            &seed(&.{ 2, 5 }), // Null range bound.
            &seed(&.{3}), // Failure returned by a callee during a match.
            &seed(&.{ 4, 1 }), // Reject the first search candidate and accept the next.
            &seed(&.{ 5, 0, 0, 1 }), // Backtrack over consumed input.
            &seed(&.{ 6, 4 }), // Stringify a value in a template hole.
        },
    });
}

fn fuzzRobustness(_: void, smith: *Smith) !void {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    const Family = enum { repeat_count, computed_key, range_bound, callee, search, backtrack, template };
    const families = std.enums.values(Family);
    const family = families[smith.index(families.len)];
    const values = [_]struct {
        source: []const u8,
        kind: enum { number, string, other },
    }{
        .{ .source = "-1", .kind = .number },
        .{ .source = "0", .kind = .number },
        .{ .source = "1.5", .kind = .number },
        .{ .source = "2", .kind = .number },
        .{ .source = "\"a\"", .kind = .string },
        .{ .source = "null", .kind = .other },
        .{ .source = "false", .kind = .other },
        .{ .source = "[]", .kind = .other },
        .{ .source = "{\"a\": [1]}", .kind = .other },
    };
    var value = values[smith.index(values.len)];
    const depth = smith.valueRangeAtMost(u8, 0, 2);
    for (0..depth) |_| {
        value.source = if (smith.value(bool))
            try std.fmt.allocPrint(alloc, "{{\"nested\": {s}}}", .{value.source})
        else
            try std.fmt.allocPrint(alloc, "[{s}, null]", .{value.source});
        value.kind = .other;
    }
    var expected: Expected = .normal;
    var input: []const u8 = "";
    const source = switch (family) {
        .repeat_count => blk: {
            if (value.kind != .number) expected = .{ .runtime_error = "Repeat count must be a number" };
            break :blk try std.fmt.allocPrint(alloc,
                \\F(X) = X
                \\"" $ ([1, 1] -> (A * F({s})))
            , .{value.source});
        },
        .computed_key => blk: {
            if (value.kind != .string) expected = .{ .runtime_error = "Object key must be a string" };
            break :blk try std.fmt.allocPrint(alloc,
                \\F(X) = X
                \\"" $ ({{"a": [7, 8]}} -> {{F({s}): [A, _]}})
            , .{value.source});
        },
        .range_bound => try std.fmt.allocPrint(alloc,
            \\F(X) = X
            \\"" $ (3 -> 1..F({s}))
        , .{value.source}),
        .callee => blk: {
            const arg = if (smith.value(bool)) try std.fmt.allocPrint(alloc, "[{s}]", .{value.source}) else "[]";
            break :blk try std.fmt.allocPrint(alloc,
                \\F(X) = (X -> [Y]) $ Y
                \\"" $ ([0, 1] -> [A, F({s})])
            , .{arg});
        },
        .search => try std.fmt.allocPrint(alloc,
            \\"" $ ({{"a": [7, 0], "b": [8, {s}]}} -> {{K: [A, 1], _: [_, 0]}})
        , .{if (smith.value(bool)) "2" else "1"}),
        .backtrack => blk: {
            const inputs = [_][]const u8{ "", "ab", "ac", "abc" };
            input = inputs[smith.index(inputs.len)];
            break :blk
            \\("ab" -> "ac") | ("a" > "b")
            ;
        },
        .template => blk: {
            const arg = if (smith.value(bool)) "[]" else try std.fmt.allocPrint(alloc, "[{s}]", .{value.source});
            break :blk try std.fmt.allocPrint(alloc,
                \\F(X) = (X -> [Y]) $ Y
                \\"" $ ("a1" -> "a%(F({s}))")
            , .{arg});
        },
    };
    try runCase(alloc, source, input, expected);
}

fn seed(comptime choices: []const u8) [choices.len * 8]u8 {
    // Smith reads each integer choice as a little-endian u64 in the corpus.
    var bytes = [_]u8{0} ** (choices.len * 8);
    for (choices, 0..) |choice, i| bytes[i * 8] = choice;
    return bytes;
}

fn fuzzMatch(_: void, smith: *Smith) !void {
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    var ast = Ast.init(&arena);
    var gen = Generator{ .smith = smith, .ast = &ast };
    const case = switch (smith.index(3)) {
        0 => try gen.treeCase(),
        1 => try gen.repeatCase(),
        else => try gen.searchCase(),
    };

    const inputs = [_][]const u8{ "", "a", "ab", "123" };
    const input = inputs[smith.index(inputs.len)];
    var results: Nodes = .empty;
    for (gen.bindings.items, 0..) |_, i| {
        try results.append(arena.allocator(), try gen.name(i));
    }
    const match = try gen.infix(.Destructure, case.value, case.pattern);
    const result = try ast.createConditional(match, try gen.array(results.items), try gen.node(.Null), region);
    try ast.pushRoot(try gen.infix(.Return, try gen.node(.{ .String = input }), result));

    const expected = try gen.array(gen.bindings.items);
    try runPatternCase(&ast, input, expected);
    match.node.InfixNode.left = case.mismatch.?;
    try runPatternCase(&ast, input, try gen.node(.Null));
}

// These cases are intentionally small, with no recursion in generated calls.
// Each mismatch changes a tested literal, a container type, or an equality.
const Generator = struct {
    smith: *Smith,
    ast: *Ast,
    bindings: Nodes = .empty,

    const Pair = struct {
        value: Node,
        pattern: Node,
        mismatch: ?Node = null,
    };
    const Shape = enum { array, object };
    const keys = [_][]const u8{ "a", "b", "c", "d" };

    fn alloc(g: Generator) std.mem.Allocator {
        return g.ast.arena.allocator();
    }

    fn node(g: Generator, value: Ast.Node) !Node {
        return g.ast.create(value, region);
    }

    fn infix(g: Generator, op: Ast.InfixType, left: Node, right: Node) !Node {
        return g.ast.createInfix(op, left, right, region);
    }

    fn array(g: Generator, items: []const Node) !Node {
        return g.ast.createArray(try g.nodeList(items), region);
    }

    fn identifier(g: Generator, ident: []const u8, kind: @FieldType(Ast.IdentifierNode, "kind")) !Node {
        return g.node(.{ .Identifier = .{
            .name = ident,
            .kind = kind,
            .builtin = false,
            .underscored = false,
        } });
    }

    fn name(g: Generator, index: usize) !Node {
        return g.identifier(try std.fmt.allocPrint(g.alloc(), "V{d}", .{index}), .Value);
    }

    fn bind(g: *Generator, value: Node) !Node {
        const ident = try g.name(g.bindings.items.len);
        try g.bindings.append(g.alloc(), value);
        return ident;
    }

    fn number(g: Generator, value: u8) !Node {
        return g.node(.{ .NumberFloat = @floatFromInt(value) });
    }

    fn literal(g: Generator) !Node {
        return switch (g.smith.index(4)) {
            0 => g.number(g.smith.valueRangeAtMost(u8, 0, 9)),
            1 => g.node(.{ .String = keys[g.smith.index(keys.len)] }),
            2 => g.node(.True),
            else => g.node(.Null),
        };
    }

    fn pair(g: *Generator, depth: u8) std.mem.Allocator.Error!Pair {
        return switch (g.smith.index(if (depth > 0) 7 else 3)) {
            0 => .{
                .value = try g.number(g.smith.valueRangeAtMost(u8, 0, 9)),
                .pattern = try g.identifier("_", .Underscore),
            },
            1 => blk: {
                const value = try g.literal();
                break :blk .{ .value = value, .pattern = try g.bind(value) };
            },
            2 => blk: {
                const value = try g.literal();
                const wrong = try g.node(if (value.node == .Null) .True else .Null);
                break :blk .{ .value = value, .pattern = value, .mismatch = wrong };
            },
            3 => g.container(.array, depth - 1, false),
            4 => g.container(.object, depth - 1, false),
            5 => g.container(.array, depth - 1, true),
            else => g.container(.object, depth - 1, true),
        };
    }

    fn collection(g: Generator, shape: Shape, items: []const Node, first_key: usize) !Node {
        if (shape == .array) return g.array(items);
        var pairs: std.ArrayList(Ast.ObjectPair) = .empty;
        for (items, keys[first_key..][0..items.len]) |value, key| {
            try pairs.append(g.alloc(), .{ .key = try g.node(.{ .String = key }), .value = value });
        }
        return g.ast.createObject(pairs, region);
    }

    fn container(g: *Generator, shape: Shape, depth: u8, has_rest: bool) !Pair {
        const len: usize = g.smith.valueRangeAtMost(u8, 1, 3);
        var values: [keys.len]Node = undefined;
        var patterns: [keys.len]Node = undefined;
        var wrong_child: ?struct { index: usize, value: Node } = null;
        for (0..len) |i| {
            const child = try g.pair(depth);
            values[i] = child.value;
            patterns[i] = child.pattern;
            if (child.mismatch) |wrong| wrong_child = .{ .index = i, .value = wrong };
        }

        var pattern = try g.collection(shape, patterns[0..len], 0);
        if (has_rest) {
            values[len] = try g.literal();
            const rest = try g.collection(shape, values[len .. len + 1], len);
            pattern = try g.infix(.Merge, pattern, try g.bind(rest));
        }
        const contents = values[0 .. len + @intFromBool(has_rest)];
        const value = try g.collection(shape, contents, 0);
        const mismatch = if (wrong_child) |child| blk: {
            contents[child.index] = child.value;
            break :blk try g.collection(shape, contents, 0);
        } else try g.node(.Null);

        return .{ .value = value, .pattern = pattern, .mismatch = mismatch };
    }

    fn treeCase(g: *Generator) !Pair {
        // An evaluated call opens a callee pattern while the caller's
        // pattern is active. The result is still just the supplied value.
        const param = try g.identifier("X", .Value);
        const local = try g.identifier("Y", .Value);
        const callee = try g.identifier("Identity", .Value);
        const head = try g.ast.createFunction(callee, try g.nodeList(&.{param}), region);
        const body = try g.infix(.Destructure, try g.array(&.{param}), try g.array(&.{local}));
        try g.ast.pushRoot(try g.ast.createDeclareGlobal(head, try g.infix(.Return, body, local), region));

        const n = g.smith.valueRangeAtMost(u8, 0, 9);
        const value = try g.number(n);
        const binding = try g.bind(value);
        const child = try g.pair(3);
        const call = try g.ast.createFunction(callee, try g.nodeList(&.{binding}), region);
        return .{
            .value = try g.array(&.{ value, child.value, value, value }),
            .pattern = try g.array(&.{ binding, child.pattern, binding, call }),
            .mismatch = if (child.mismatch != null and g.smith.value(bool))
                try g.array(&.{ value, child.mismatch.?, value, value })
            else
                try g.array(&.{ value, child.value, try g.number(n + 1), value }),
        };
    }

    fn nodeList(g: Generator, items: []const Node) !Nodes {
        var nodes: Nodes = .empty;
        try nodes.appendSlice(g.alloc(), items);
        return nodes;
    }

    fn repeatCase(g: *Generator) !Pair {
        const n = g.smith.valueRangeAtMost(u8, 0, 9);
        const count = g.smith.valueRangeAtMost(u8, 2, 4);
        const value = try g.number(n);
        const literal_value = try g.literal();
        const chunk = try g.array(&.{ try g.bind(value), literal_value });
        var items: [8]Node = undefined;
        for (0..count) |i| {
            items[2 * i] = value;
            items[2 * i + 1] = literal_value;
        }
        const elems = items[0 .. 2 * @as(usize, count)];
        const good = try g.array(elems);
        // Later chunks compare against the first chunk's binding.
        elems[elems.len - 2] = try g.number(n + 1);
        return .{
            .value = good,
            .pattern = try g.infix(.Repeat, chunk, try g.bind(try g.number(count))),
            .mismatch = try g.array(elems),
        };
    }

    fn searchCase(g: *Generator) !Pair {
        // The first key fits the template but fails the value test. Only
        // the second key can satisfy that pair and bind the suffix.
        const first = try g.node(.{ .String = "ab" });
        const second = try g.node(.{ .String = "ac" });
        const prefix = try g.node(.{ .String = "a" });
        const suffix = try g.bind(try g.node(.{ .String = "c" }));
        const template = try g.ast.createStringTemplate(try g.nodeList(&.{ prefix, suffix }), region);
        const n = g.smith.valueRangeAtMost(u8, 0, 9);
        const wrong = try g.number(n);
        const right = try g.number(n + 1);
        return .{
            .value = try g.object(&.{ .{ .key = first, .value = wrong }, .{ .key = second, .value = right } }),
            .pattern = try g.object(&.{
                .{ .key = template, .value = right },
                .{ .key = try g.identifier("_", .Underscore), .value = wrong },
            }),
            .mismatch = try g.object(&.{ .{ .key = first, .value = wrong }, .{ .key = second, .value = wrong } }),
        };
    }

    fn object(g: Generator, pairs: []const Ast.ObjectPair) !Node {
        var items: std.ArrayList(Ast.ObjectPair) = .empty;
        try items.appendSlice(g.alloc(), pairs);
        return g.ast.createObject(items, region);
    }
};

const Mode = enum { normal, stress_gc, copying };
const Expected = union(enum) {
    value: Node,
    normal, // Both success and ordinary match failure are valid.
    runtime_error: []const u8,
};

const Outcome = struct {
    status: enum { success, mismatch, runtime_error },
    input_offset: usize,
};

fn runPatternCase(ast: *Ast, input: []const u8, expected: Node) !void {
    var source_buf: std.Io.Writer.Allocating = .init(allocator);
    defer source_buf.deinit();
    try formatter.format(ast, &source_buf.writer);
    try runCase(ast.arena.allocator(), source_buf.written(), input, .{ .value = expected });
}

fn runCase(arena: std.mem.Allocator, source: []const u8, input: []const u8, expected: Expected) !void {
    // Leave both files behind on a panic or failed assertion. Zig saves the
    // generator bytes separately, and these files can be run with the CLI.
    const repro: ?Reproducer = if (builtin.fuzz) try Reproducer.write(arena, source, input) else null;
    var baseline: ?Outcome = null;
    for (std.enums.values(Mode)) |mode| {
        const outcome = checkCase(source, input, expected, mode, baseline) catch |err| {
            std.debug.print("VM fuzz case ({t}, input '{s}') failed with {s}:\n{s}\n", .{ mode, input, @errorName(err), source });
            return err;
        };
        if (baseline == null) baseline = outcome;
    }
    if (repro) |files| try files.remove();
}

fn checkCase(source: []const u8, input: []const u8, expected: Expected, mode: Mode, baseline: ?Outcome) !Outcome {
    var errors: std.Io.Writer.Allocating = .init(allocator);
    defer errors.deinit();
    var vm_writers = writers;
    vm_writers.err = &errors.writer;
    var vm = VM.create();
    try vm.init(allocator, vm_writers, .{
        .includeStdlib = false,
        .io = std.testing.io,
        .gc_mode = if (mode == .stress_gc) .StressTest else .GC,
        .rc_fast_paths = mode != .copying,
    });
    defer vm.deinit();
    errdefer if (errors.written().len != 0) std.debug.print("{s}", .{errors.written()});

    vm.input = input;
    try vm.compile("vm-fuzz", source);
    const status = try runAndCheck(&vm, input.len, expected, &errors);
    const outcome = Outcome{ .status = status, .input_offset = vm.inputOffset };
    if (baseline) |want| try std.testing.expectEqual(want, outcome);
    return outcome;
}

fn runAndCheck(vm: *VM, input_len: usize, expected: Expected, errors: *std.Io.Writer.Allocating) !@FieldType(Outcome, "status") {
    vm.runBounded(4096) catch |err| {
        if (err != error.RuntimeError or expected != .runtime_error) return err;
        var lines = std.mem.tokenizeScalar(u8, errors.written(), '\n');
        const line = lines.next() orelse return error.MissingRuntimeDiagnostic;
        const message = std.mem.cutPrefix(u8, line, "Runtime Error: ") orelse return error.MissingRuntimeDiagnostic;
        try std.testing.expectEqualStrings(expected.runtime_error, message);
        return .runtime_error;
    };
    if (expected == .runtime_error) return error.ExpectedRuntimeError;
    try std.testing.expect(vm.inputOffset <= input_len);
    try std.testing.expectEqual(1, vm.stack.items.len);
    try std.testing.expectEqual(0, vm.frames.items.len);
    try std.testing.expectEqual(0, vm.inputMarks.items.len);
    try std.testing.expectEqual(0, vm.temp_dyns.items.len);
    try std.testing.expectEqual(0, vm.match_regs.items.len);
    try std.testing.expectEqual(0, vm.window_bases.items.len);
    const result = vm.peek(0);
    if (expected == .value) {
        try std.testing.expectEqual(input_len, vm.inputOffset);
        try expectValue(vm, result, expected.value);
    }
    return if (result.isFailure()) .mismatch else .success;
}

// Compare the result directly to the literals picked by the generator.
// Object order and number representation do not affect equality here.
fn expectValue(vm: *VM, actual: Elem, expected: Node) anyerror!void {
    switch (expected.node) {
        .Null => try std.testing.expect(actual.isConst(.Null)),
        .True => try std.testing.expect(actual.isConst(.True)),
        .String => |str| try std.testing.expectEqualStrings(str, (try actual.stringBytes(vm)) orelse return error.ExpectedString),
        .NumberFloat => |number| {
            try std.testing.expect(actual.isNumber());
            const got = if (actual.isType(.NumberString))
                try std.fmt.parseFloat(f64, actual.asNumberString().toBytes(vm.strings))
            else
                actual.asFloat();
            try std.testing.expectEqual(number, got);
        },
        .Array => |elems| {
            try std.testing.expect(actual.isDynType(.Array));
            const got = actual.asDyn().asArray().elems.items;
            try std.testing.expectEqual(elems.items.len, got.len);
            for (got, elems.items) |item, want| try expectValue(vm, item, want);
        },
        .Object => |pairs| {
            try std.testing.expect(actual.isDynType(.Object));
            const members = actual.asDyn().asObject().members;
            try std.testing.expectEqual(pairs.items.len, members.count());
            for (pairs.items) |pair| {
                const key = vm.strings.findId(pair.key.node.String) orelse return error.ExpectedObjectKey;
                try expectValue(vm, members.get(key) orelse return error.ExpectedObjectKey, pair.value);
            }
        },
        else => unreachable,
    }
}

const Reproducer = struct {
    program: []const u8,
    input: []const u8,

    fn write(arena: std.mem.Allocator, source: []const u8, input: []const u8) !Reproducer {
        var id: u64 = undefined;
        repro_io.random(std.mem.asBytes(&id));
        const files = Reproducer{
            .program = try std.fmt.allocPrint(arena, "fuzz-failures/vm-{x}.possum", .{id}),
            .input = try std.fmt.allocPrint(arena, "fuzz-failures/vm-{x}.input", .{id}),
        };
        const cwd = std.Io.Dir.cwd();
        try cwd.createDirPath(repro_io, "fuzz-failures");
        try cwd.writeFile(repro_io, .{ .sub_path = files.input, .data = input });
        try cwd.writeFile(repro_io, .{ .sub_path = files.program, .data = source });
        return files;
    }

    fn remove(files: Reproducer) !void {
        const cwd = std.Io.Dir.cwd();
        try cwd.deleteFile(repro_io, files.program);
        try cwd.deleteFile(repro_io, files.input);
    }
};
