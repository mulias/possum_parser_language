const ArrayList = std.ArrayListUnmanaged;
const AutoHashMap = std.AutoHashMapUnmanaged;
const runtime = @import("../runtime.zig");
const ChunkError = runtime.ChunkError;
const Elem = runtime.Elem;
const Frontend = @import("../frontend.zig");
const Ast = Frontend.Ast;
const GlobalKey = Frontend.GlobalKey;
const DependencyGraphNode = Frontend.DependencyGraphNode;
const Ir = @import("ir.zig").Ir;
const Reg = Ir.Reg;
const liveness = @import("liveness.zig");
const Module = runtime.Module;
const name_resolver = @import("name_resolver.zig");
const NameResolver = name_resolver.NameResolver;
const OpCode = runtime.OpCode;
const RangeLimitKind = runtime.RangeLimitKind;
const MatchCastKind = runtime.MatchCastKind;
const MatchEnd = runtime.MatchEnd;
const MatchTypeClass = runtime.MatchTypeClass;
const MatchBoundSide = runtime.MatchBoundSide;
const Region = @import("../region.zig").Region;
const FrontendStrings = Frontend.StringTable;
const RuntimeStrings = runtime.StringTable;
const VM = runtime.VM;
const Writer = std.Io.Writer;
const Writers = @import("../writer.zig").Writers;
const builtin = @import("builtin");
const builtins = @import("builtin.zig");
const parsing = @import("../parsing.zig");
const std = @import("std");

/// Compile resolved goals to bytecode. Recursive constant-container classification
/// falls back to a function when a declaration is already being classified.
pub const Compiler = struct {
    vm: *VM,
    frontend: *Frontend,
    functions: ArrayList(*Elem.DynElem.Function) = .empty,
    decl_nodes: ArrayList(DeclNode) = .empty,
    irs: ArrayList(Ir) = .empty,
    match_registers: ArrayList(MatchRegisters) = .empty,
    writers: Writers,
    printBytecode: bool = false,
    global_map: name_resolver.GlobalMap = .{},
    constant_map: AutoHashMap(ConstantMapKey, usize) = .{},
    classifying: AutoHashMap(GlobalKey, void) = .{},
    main: ?*Elem.DynElem.Function = null,

    const ConstantMapKey = struct {
        module_id: u32,
        elem_bits: u64,
    };

    const DeclNode = *Frontend.DependencyGraphNode;

    // A function's match registers: the most in use at once, the pattern
    // scopes open while emitting, and the prologue's reservation.
    const MatchRegisters = struct {
        first: u16 = 0,
        count: u8 = 0,
        open_scopes: u8 = 0,
        reserve_index: ?Ir.Index = null,
    };

    // How a parameterless declaration resolves: to an inlined value, to
    // another named declaration (an alias chain), or to a function with its
    // own bytecode. Computed once by classifyDecl and reused.
    const DeclKind = union(enum) {
        alias_value: Elem,
        alias_ident,
        function,
    };

    const Error = error{
        NegatedNonNumber,
        InvalidAst,
        MaxFunctionArgs,
        MaxFunctionLocals,
        OutOfMemory,
        TooManyConstants,
        ShortOverflow,
        UndefinedVariable,
        FunctionCallTooManyArgs,
        FunctionCallTooFewArgs,
        RangeNotSingleCodepoint,
        RangeCodepointsUnordered,
        RangeIntegersUnordered,
        RangeInvalidNumberFormat,
    } || Writer.Error;

    pub fn init(vm: *VM) !Compiler {
        return Compiler{
            .vm = vm,
            .frontend = try Frontend.init(vm),
            .writers = vm.writers,
            .printBytecode = vm.config.printCompiledBytecode,
            .constant_map = .{},
        };
    }

    // Copy a referenced frontend string into the runtime string table.
    fn internForRuntime(self: *Compiler, sid: FrontendStrings.Id) !RuntimeStrings.Id {
        return self.vm.strings.insert(self.frontend.strings.get(sid));
    }

    fn internPathForRuntime(self: *Compiler, name: Frontend.PathTable.Id) !RuntimeStrings.Id {
        return self.internForRuntime(self.frontend.paths.flat(name));
    }

    pub fn deinit(self: *Compiler) void {
        self.frontend.deinit();
        self.constant_map.deinit(self.vm.allocator);
        self.classifying.deinit(self.vm.allocator);
        self.global_map.deinit(self.vm.allocator);
        self.functions.deinit(self.vm.allocator);
        self.decl_nodes.deinit(self.vm.allocator);
        for (self.irs.items) |*function_ir| function_ir.deinit(self.vm.allocator);
        self.irs.deinit(self.vm.allocator);
        self.match_registers.deinit(self.vm.allocator);
    }

    pub fn addTargetModule(self: *Compiler, module: Module, opts: Frontend.AddModuleOpts) !void {
        try self.frontend.addTargetModule(module, opts);
    }

    pub fn addModule(self: *Compiler, module: Module, opts: Frontend.AddModuleOpts) !void {
        try self.frontend.addModule(module, opts);
    }

    /// Register builtin dependencies without creating their function values.
    pub fn addBuiltinsModule(self: *Compiler, module: Module) !void {
        for (builtins.functions) |bf| {
            try self.frontend.addPrecompiled(module.id, bf.name);
        }
    }

    pub fn addModuleDump(self: *Compiler, module_id: Module.Id, target_module: Module.Id, private: bool) !void {
        try self.frontend.addModuleDump(module_id, target_module, private);
    }

    pub fn addImplicitDump(self: *Compiler, module_id: Module.Id) !void {
        try self.frontend.addImplicitDump(module_id);
    }

    pub fn addModuleAlias(
        self: *Compiler,
        module_id: Module.Id,
        alias: []const u8,
        target_module: Module.Id,
        selector: ?[]const u8,
        region: Region,
    ) !void {
        try self.frontend.addModuleAlias(module_id, alias, target_module, selector, region);
    }

    pub fn compile(self: *Compiler) !void {
        try self.frontend.finalize();

        if (self.frontend.target_module_id) |target_module_id| {
            try self.compileModule(target_module_id);

            if (self.frontend.main) |main_name| {
                try self.compileMainParser(target_module_id, main_name);
            }

            if (self.printBytecode) try self.printCompiled();
        } else {
            @panic("Internal Error: Can't compile without target module");
        }
    }

    fn compileModule(self: *Compiler, module_id: Module.Id) !void {
        var iter = self.frontend.dependenciesIterator();

        while (iter.next()) |entry| {
            const key = entry.key_ptr.*;
            const node = entry.value_ptr.*;
            if (key.module_id == module_id and node.* == .declaration) {
                try self.compileDeclaration(key);
            }
        }
    }

    fn printCompiled(self: Compiler) !void {
        var iter = self.frontend.dependenciesIterator();

        while (iter.next()) |entry| {
            const key = entry.key_ptr.*;
            if (self.findGlobal(key.module_id, key.name)) |elem| {
                if (elem.isDynType(.Function)) {
                    try elem.asDyn().asFunction().disassemble(self.vm.*, self.writers.debug);
                }
            }
        }
    }

    fn compileMainParser(self: *Compiler, module_id: Module.Id, main_name: Frontend.PathTable.Id) !void {
        const main_node = self.frontend.getNode(.{ .module_id = module_id, .name = main_name });

        for (main_node.dependencies()) |edge| {
            try self.compileDeclaration(edge.target);
        }

        const function = try self.declareAnonFunction(.{ .module_id = module_id, .name = main_name });

        try self.emitAnonFunctionBody(module_id, main_node, function, main_node.anonymous_function.region);

        self.main = function;
    }

    // Shared bytecode shape for an anonymous function, including `main`.
    fn emitAnonFunctionBody(
        self: *Compiler,
        module_id: Module.Id,
        node: *DependencyGraphNode,
        function: *Elem.DynElem.Function,
        region: Region,
    ) !void {
        const name = node.anonymous_function.name;
        const ast = self.goalAst(module_id);
        const goal_body = goalFunctionBody(ast, name) orelse
            @panic("Internal Error: no goal body for anonymous function");
        const captures = goalLambdaCaptures(ast, name);
        return self.emitGoalFunctionBody(module_id, node, function, ast, goal_body, captures, region);
    }

    fn isFullyCompiled(self: *Compiler, decl_key: GlobalKey) bool {
        const elem = self.findGlobal(decl_key.module_id, decl_key.name) orelse return false;
        return !elem.isDynType(.Function) or !elem.asDyn().asFunction().hasEmptyBytecode();
    }

    fn compileDeclaration(self: *Compiler, decl_key: GlobalKey) !void {
        if (self.isFullyCompiled(decl_key)) return;

        const node = self.frontend.getNode(decl_key);
        const dependencies = node.dependencies();

        for (dependencies) |edge| {
            try self.ensureDeclared(edge.target);
        }

        switch (node.*) {
            .precompiled => try self.createBuiltin(decl_key),
            .declaration => {
                const ast = self.goalAst(decl_key.module_id);
                const goal_decl = goalDeclaration(ast, decl_key.name);
                const kind = try self.classifyDecl(decl_key, ast, goal_decl);

                if (self.findGlobal(decl_key.module_id, decl_key.name) == null) {
                    try self.declareFromKind(decl_key, goal_decl, kind);
                }

                // Aliases share their target's function elem, whose bytecode is
                // filled in when the target's own declaration is compiled; only
                // a function declaration is compiled here.
                switch (kind) {
                    .function => {
                        if (self.findGlobal(decl_key.module_id, decl_key.name)) |elem| {
                            if (elem.isDynType(.Function) and elem.asDyn().asFunction().hasEmptyBytecode()) {
                                try self.compileFunction(node, decl_key);
                            }
                        }
                    },
                    .alias_value, .alias_ident => {},
                }
            },
            .anonymous_function => |*anon| {
                const function = try self.declareAnonFunction(decl_key);
                if (function.hasEmptyBytecode()) {
                    try self.emitAnonFunctionBody(
                        decl_key.module_id,
                        node,
                        function,
                        anon.region,
                    );
                }
            },
        }

        for (dependencies) |edge| {
            try self.compileDeclaration(edge.target);
        }
    }

    fn ensureDeclared(self: *Compiler, dep_key: GlobalKey) Error!void {
        if (self.findGlobal(dep_key.module_id, dep_key.name) != null) {
            return;
        }

        switch (self.frontend.getNode(dep_key).*) {
            .precompiled => try self.createBuiltin(dep_key),
            .declaration => {
                const ast = self.goalAst(dep_key.module_id);
                const goal_decl = goalDeclaration(ast, dep_key.name);
                try self.declareFromKind(dep_key, goal_decl, try self.classifyDecl(dep_key, ast, goal_decl));
            },
            .anonymous_function => {
                _ = try self.declareAnonFunction(dep_key);
            },
        }
    }

    fn declareAnonFunction(self: *Compiler, key: GlobalKey) !*Elem.DynElem.Function {
        if (self.findGlobal(key.module_id, key.name)) |elem| {
            return elem.asDyn().asFunction();
        }

        const anon = self.frontend.getNode(key).anonymous_function;

        const function = try Elem.DynElem.Function.create(self.vm, .{
            .module_id = key.module_id,
            .name = try self.internPathForRuntime(key.name),
            .arity = 0,
            .region = anon.region,
            .is_anonymous = true,
        });

        try self.addGlobal(key.module_id, key.name, function.dyn.elem());

        return function;
    }

    fn createBuiltin(self: *Compiler, key: GlobalKey) !void {
        if (self.findGlobal(key.module_id, key.name) != null) return;

        const name = self.frontend.pathString(key.name);
        const module = self.vm.getModule(key.module_id);
        const maybe_function = try builtins.create(self.vm, module, name);
        const function = maybe_function orelse
            @panic("Internal Error: precompiled node has no builtin implementation");
        try self.addGlobal(key.module_id, key.name, function.dyn.elem());
    }

    // A parameterless alias body inlines to a value elem; a bare-identifier
    // body is an alias to another declaration; everything else is a function.
    fn classifyDecl(self: *Compiler, key: GlobalKey, ast: *const Ast, decl: *const Ast.Declaration) !DeclKind {
        try self.classifying.put(self.vm.allocator, key, {});
        defer _ = self.classifying.remove(key);
        if (try self.getAliasBody(self.frontend.getNode(key), ast, decl)) |elem| {
            return .{ .alias_value = elem };
        }
        if (ast.aliasTargetName(decl) != null) {
            return .alias_ident;
        }
        return .function;
    }

    fn declareFromKind(self: *Compiler, key: GlobalKey, decl: *const Ast.Declaration, kind: DeclKind) Error!void {
        switch (kind) {
            .alias_value => |alias_elem| try self.addGlobal(key.module_id, key.name, alias_elem),
            .alias_ident => switch (self.frontend.aliasResolution(key).?) {
                .terminal => |terminal| {
                    try self.ensureDeclared(terminal);
                    try self.addGlobal(key.module_id, key.name, self.getGlobal(terminal));
                },
                .undefined => |u| {
                    const link_decl = self.frontend.getNode(u.key).declaration.decl;
                    try self.printError(u.key.module_id, link_decl.region, "undefined variable '{s}'", .{self.frontend.pathString(u.name)});
                    return Error.UndefinedVariable;
                },
            },
            .function => try self.declareFunction(key.module_id, decl),
        }
    }

    fn declareFunction(self: *Compiler, module_id: Module.Id, decl: *const Ast.Declaration) !void {
        const function_name = decl.name;

        var function = try Elem.DynElem.Function.create(self.vm, .{
            .module_id = module_id,
            .name = try self.internPathForRuntime(function_name),
            .arity = 0,
            .region = decl.region,
            .is_anonymous = false,
        });

        try self.addGlobal(module_id, function_name, function.dyn.elem());

        if (decl.params.items.len > std.math.maxInt(u5)) {
            try self.printError(
                module_id,
                decl.ident_region,
                "Can't have more than {} parameters.",
                .{std.math.maxInt(u5)},
            );
            return Error.MaxFunctionLocals;
        }

        function.arity = @intCast(decl.params.items.len);
        function.param_types.bitset = decl.param_types;
    }

    fn compileFunction(self: *Compiler, node: *DependencyGraphNode, decl_key: GlobalKey) !void {
        const module_id = decl_key.module_id;
        const globalVal = self.getGlobal(decl_key);

        const function = globalVal.asDyn().asFunction();

        try self.functions.append(self.vm.allocator, function);
        try self.pushDeclNode(node);
        try self.beginFunctionIr();

        const ast = self.goalAst(module_id);
        const goal_decl = goalDeclaration(ast, decl_key.name);

        try self.pushLocalPlaceholders(module_id, function.arity, goal_decl.region);
        try self.pushMatchReserve(goal_decl.region);

        try self.writeGoal(module_id, ast, goal_decl.body);

        try self.finishFunctionIr(module_id);

        _ = self.functions.pop();
        _ = self.decl_nodes.pop();
    }

    // Reserve slots for non-parameter locals; parameters already occupy argument slots.
    fn pushLocalPlaceholders(self: *Compiler, module_id: Module.Id, param_count: usize, region: Region) !void {
        const decl_node = self.currentDeclNode();
        const locals = decl_node.locals();

        if (locals.len <= param_count) {
            return;
        }

        for (locals[param_count..]) |sid| {
            const bytes = self.frontend.strings.get(sid);
            const underscored = bytes.len > 0 and bytes[0] == '_';
            try self.writeConstant(module_id, Elem.valueVar(try self.internForRuntime(sid), underscored), region);
        }
    }

    // Reserve match registers above the locals; finishFunctionIr patches the count.
    // Parameters are the first locals, so the registers start past the arguments.
    fn pushMatchReserve(self: *Compiler, region: Region) !void {
        const first = self.currentDeclNode().locals().len;
        std.debug.assert(first >= self.currentFunction().arity);
        const index = try self.ir().push(self.vm.allocator, .{ .match_reserve = .{ .count = 0 } }, region);
        const registers = self.matchRegisters();
        registers.first = @intCast(first);
        registers.reserve_index = index;
    }

    fn writeConstant(self: *Compiler, module_id: Module.Id, elem: Elem, region: Region) !void {
        switch (elem.getType()) {
            .Const => switch (elem.asConst()) {
                .True => return try self.emitOp(.PushTrue, region),
                .False => return try self.emitOp(.PushFalse, region),
                .Null => return try self.emitOp(.PushNull, region),
                .Failure => {},
            },
            .Dyn => {
                // Containers are still empty while their constants are built. Known-empty
                // containers must use PushEmptyArray or PushEmptyObject explicitly.
            },
            .InputSubstring => {},
            .NumberString => {
                const ns = elem.asNumberString();
                const bytes = ns.toBytes(self.vm.strings);

                if (std.mem.eql(u8, bytes, "-1")) {
                    return try self.emitOp(.PushNumberStringNegOne, region);
                } else if (bytes.len == 1) {
                    switch (bytes[0]) {
                        '0' => return try self.emitOp(.PushNumberStringZero, region),
                        '1' => return try self.emitOp(.PushNumberStringOne, region),
                        '2' => return try self.emitOp(.PushNumberStringTwo, region),
                        '3' => return try self.emitOp(.PushNumberStringThree, region),
                        else => {},
                    }
                }
            },
            .ValueVar => {
                const value_var = elem.asValueVar();
                const bytes = self.vm.strings.get(value_var.sid);
                if (bytes.len == 1 and bytes[0] == '_') {
                    return try self.emitOp(.PushUnderscoreVar, region);
                } else if (!value_var.placeholder) {
                    return try self.emitPushVar(value_var.sid, region);
                }
            },
            .String => {
                const sid = elem.asString();
                const bytes = self.vm.strings.get(sid);
                if (bytes.len == 0) {
                    return try self.emitOp(.PushEmptyString, region);
                }
                return try self.emitPushString(sid, region);
            },
            .NumberFloat => {
                const n = elem.asFloat();
                if (n == @floor(n)) {
                    if (0 <= n and n <= 255) {
                        const byte: u8 = @intFromFloat(n);
                        return try self.emitUnaryOp(.PushInteger, byte, region);
                    } else if (-255 <= n and n <= -1) {
                        const byte_val: u8 = @intFromFloat(-n);
                        return try self.emitUnaryOp(.PushNegInteger, byte_val, region);
                    }
                }
            },
        }

        const constId = try self.makeConstant(module_id, elem);
        return try self.emitConstant(constId, region);
    }

    fn writeCallFunctionConstant(self: *Compiler, module_id: Module.Id, elem: Elem, region: Region) !void {
        const constId = try self.makeConstant(module_id, elem);
        return try self.emitCallFunctionConstant(constId, region);
    }

    // A bare global reference in a pattern invokes the function with no
    // arguments, so only a zero-arity function has a value to compare.
    fn requireZeroArity(self: *Compiler, module_id: Module.Id, function: *const Elem.DynElem.Function, region: Region) Error!void {
        if (function.arity != 0) {
            const name = self.vm.strings.get(function.name);
            try self.printError(module_id, region, "Function '{s}' expects {d} arguments but got 0", .{ name, function.arity });
            return Error.FunctionCallTooFewArgs;
        }
    }

    // Push a global value for a match step. Zero-arity function globals are invoked
    // per match; other globals push their constant value.
    fn emitGlobalValuePush(self: *Compiler, module_id: Module.Id, name: Frontend.PathTable.Id, region: Region) Error!void {
        const global = self.resolveGlobal(module_id, name) orelse {
            try self.printError(module_id, region, "undefined variable '{s}'", .{self.frontend.pathString(name)});
            return Error.UndefinedVariable;
        };
        if (global.isDynType(.Function)) {
            try self.requireZeroArity(module_id, global.asDyn().asFunction(), region);
            try self.writeCallFunctionConstant(module_id, global, region);
        } else {
            try self.writeConstant(module_id, global, region);
        }
    }

    fn numberStringNodeToElem(self: *Compiler, number: []const u8, negated: bool) !Elem {
        const elem = try Elem.numberStringFromBytes(number, self.vm);
        if (negated) {
            return elem.asNumberString().negate().elem();
        } else {
            return elem;
        }
    }

    // A parameterless declaration whose body is a constant literal inlines to
    // that value elem. Parser-position literals are wrapped in an invoking
    // call in the goal ast; value-position literals stand bare.
    fn getAliasBody(self: *Compiler, node: *const Frontend.DependencyGraphNode, ast: *const Ast, decl: *const Ast.Declaration) !?Elem {
        if (decl.params.items.len != 0) return null;
        return self.goalLiteralElem(node, ast, decl.body);
    }

    fn goalLiteralElem(self: *Compiler, node: *const Frontend.DependencyGraphNode, ast: *const Ast, id: Ast.NodeId) Error!?Elem {
        return switch (ast.goals.items[id].node) {
            .true => Elem.boolean(true),
            .false => Elem.boolean(false),
            .null => Elem.nullConst,
            .number_float => |f| Elem.numberFloat(f),
            .number_string => |ns| try self.numberStringNodeToElem(ns.number, ns.negated),
            .string => |s| Elem.string(try self.vm.strings.insert(s)),
            .call => |call| if (call.args.len == 0)
                try self.goalLiteralElem(node, ast, call.callee)
            else
                null,
            // A declaration already being classified forms a container cycle; leave it
            // unresolved so it compiles as a function.
            .ident => |ident| blk: {
                if (ident.resolution != .global) break :blk null;
                const target = node.dependencyNamed(ident.name) orelse break :blk null;
                if (self.classifying.contains(target)) break :blk null;
                try self.ensureDeclared(target);
                const global = self.findGlobal(target.module_id, target.name) orelse break :blk null;
                if (global.isDynType(.Function)) break :blk null;
                break :blk global;
            },
            // Empty containers need a fresh value on each use; non-empty literal
            // containers can share a constant.
            .array => |elems| blk: {
                if (elems.items.len == 0) break :blk null;
                var array = try Elem.DynElem.Array.create(self.vm, elems.items.len);
                try self.vm.pushTempDyn(&array.dyn);
                defer self.vm.dropTempDyn();
                for (elems.items) |elem_id| {
                    const child = (try self.goalLiteralElem(node, ast, elem_id)) orelse break :blk null;
                    if (child.isType(.Dyn)) try self.vm.pushTempDyn(child.asDyn());
                    defer if (child.isType(.Dyn)) self.vm.dropTempDyn();
                    try array.append(self.vm, child);
                }
                break :blk array.dyn.elem();
            },
            .object => |pairs| blk: {
                if (pairs.items.len == 0) break :blk null;
                var object = try Elem.DynElem.Object.create(self.vm, pairs.items.len);
                try self.vm.pushTempDyn(&object.dyn);
                defer self.vm.dropTempDyn();
                for (pairs.items) |pair| {
                    const key = (try self.goalLiteralElem(node, ast, pair.key)) orelse break :blk null;
                    if (!key.isType(.String)) break :blk null;
                    const value = (try self.goalLiteralElem(node, ast, pair.value)) orelse break :blk null;
                    if (value.isType(.Dyn)) try self.vm.pushTempDyn(value.asDyn());
                    defer if (value.isType(.Dyn)) self.vm.dropTempDyn();
                    try object.put(self.vm, key.asString(), value);
                }
                break :blk object.dyn.elem();
            },
            else => null,
        };
    }

    fn placeholderVar(self: *Compiler) !Elem {
        const sid = try self.vm.strings.insert("_");
        return Elem.valueVar(sid, true);
    }

    fn ir(self: *Compiler) *Ir {
        return &self.irs.items[self.irs.items.len - 1];
    }

    fn matchRegisters(self: *Compiler) *MatchRegisters {
        return &self.match_registers.items[self.match_registers.items.len - 1];
    }

    fn beginFunctionIr(self: *Compiler) !void {
        try self.irs.append(self.vm.allocator, Ir{});
        try self.match_registers.append(self.vm.allocator, .{});
    }

    fn finishFunctionIr(self: *Compiler, module_id: Module.Id) !void {
        try self.emitEnd();

        var function_ir = self.irs.pop().?;
        defer function_ir.deinit(self.vm.allocator);
        const match_registers = self.match_registers.pop().?;
        std.debug.assert(match_registers.open_scopes == 0);
        function_ir.patchReserveCount(match_registers.reserve_index.?, match_registers.count);

        function_ir.markTailCalls();

        // Invalid IR indicates a compiler bug.
        if (comptime builtin.mode == .Debug) {
            const entry_depth = @as(u32, self.currentFunction().arity) + 1;
            function_ir.verify(self.vm.allocator, entry_depth) catch |err| switch (err) {
                error.OutOfMemory => return error.OutOfMemory,
                else => std.debug.panic(
                    "IR verification of function '{s}' failed: {s} at instruction {d}",
                    .{
                        self.vm.strings.get(self.currentFunction().name),
                        @errorName(err),
                        function_ir.verify_failure.?,
                    },
                ),
            };
        }

        try self.rewriteLastReadsAsMoves(&function_ir);

        const chunk = &self.currentFunction().chunk;
        function_ir.writeTo(self.vm.allocator, chunk) catch |err| switch (err) {
            ChunkError.ShortOverflow => {
                const region = function_ir.overflow_region orelse chunk.source_region;
                try self.printError(module_id, region, "Too much code to jump over.", .{});
                return err;
            },
            else => |other_error| return other_error,
        };
    }

    // Move locals at their last read on every path, transferring the slot reference
    // to the stack so uniquely owned values remain eligible for in-place mutation.
    fn rewriteLastReadsAsMoves(self: *Compiler, function_ir: *Ir) !void {
        var last_reads = try liveness.Liveness.analyze(self.vm.allocator, function_ir);
        defer last_reads.deinit(self.vm.allocator);

        for (function_ir.instructions.items, 0..) |*insn, i| {
            switch (insn.operand) {
                .byte => |*b| {
                    const move_op: OpCode = switch (b.op) {
                        .GetLocal => .GetLocalMove,
                        else => continue,
                    };
                    if (last_reads.diesAt(@intCast(i), b.byte)) b.op = move_op;
                },
                else => {},
            }
        }
    }

    fn resolver(self: *const Compiler) NameResolver {
        return .{
            .scope = self.currentDeclNode(),
            .global_map = &self.global_map,
        };
    }

    fn findGlobal(self: *const Compiler, module_id: Module.Id, name: Frontend.PathTable.Id) ?Elem {
        return self.global_map.get(.{ .module_id = module_id, .name = name });
    }

    fn getGlobal(self: *Compiler, key: GlobalKey) Elem {
        return self.global_map.get(key).?;
    }

    // Resolve a source identifier in the current function scope. Anonymous functions
    // cannot be referenced by name.
    fn resolveGlobal(self: *Compiler, module_id: Module.Id, name: Frontend.PathTable.Id) ?Elem {
        return self.resolver().resolveGlobal(module_id, name);
    }

    fn currentDeclNode(self: *const Compiler) DeclNode {
        return self.decl_nodes.items[self.decl_nodes.items.len - 1];
    }

    fn pushDeclNode(self: *Compiler, node: *DependencyGraphNode) !void {
        try self.decl_nodes.append(self.vm.allocator, node);
    }

    fn addGlobal(self: *Compiler, module_id: Module.Id, name: Frontend.PathTable.Id, elem: Elem) !void {
        try self.global_map.put(
            self.vm.allocator,
            .{ .module_id = module_id, .name = name },
            elem,
        );
    }

    fn getConstant(self: *Compiler, module_id: Module.Id, elem: Elem) ?usize {
        return self.constant_map.get(.{ .module_id = module_id, .elem_bits = elem.bits });
    }

    fn currentFunction(self: *Compiler) *Elem.DynElem.Function {
        return self.functions.items[self.functions.items.len - 1];
    }

    fn putConstant(self: *Compiler, module_id: Module.Id, elem: Elem, const_id: usize) !void {
        try self.constant_map.put(
            self.vm.allocator,
            .{ .module_id = module_id, .elem_bits = elem.bits },
            const_id,
        );
    }

    fn emitJump(self: *Compiler, op: OpCode, region: Region) !Ir.Index {
        return self.ir().push(self.vm.allocator, .{ .jump = .{ .op = op, .target = Ir.unpatched_jump } }, region);
    }

    fn patchJump(self: *Compiler, index: Ir.Index) void {
        self.ir().patchJumpTarget(index);
    }

    fn emitJumpBack(self: *Compiler, op: OpCode, target: Ir.Index, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .jump_back = .{ .op = op, .target = target } }, region);
    }

    fn emitOp(self: *Compiler, op: OpCode, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .none = op }, region);
    }

    fn emitEnd(self: *Compiler) !void {
        const r = self.ir().lastByteRegion();
        try self.emitOp(.End, Region.new(r.end, r.end));
    }

    fn emitUnaryOp(self: *Compiler, op: OpCode, byte: u8, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .byte = .{ .op = op, .byte = byte } }, region);
    }

    fn emitBytePair(self: *Compiler, op: OpCode, byte1: u8, region1: Region, byte2: u8, region2: Region, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .byte_pair = .{
            .op = op,
            .byte1 = byte1,
            .region1 = region1,
            .byte2 = byte2,
            .region2 = region2,
        } }, region);
    }

    fn emitLongOp(self: *Compiler, op: OpCode, value: u32, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .long = .{ .op = op, .value = value } }, region);
    }

    fn makeConstant(self: *Compiler, module_id: Module.Id, elem: Elem) !u24 {
        if (self.getConstant(module_id, elem)) |idx| {
            return @as(u24, @intCast(idx));
        }
        const module = self.vm.getModule(module_id);
        const idx = try module.addConstant(self.vm.allocator, elem);
        if (idx > 0xFFFFFF) {
            try self.writers.err.print("Too many constants in module.", .{});
            return Error.TooManyConstants;
        }
        try self.putConstant(module_id, elem, idx);
        return @as(u24, @intCast(idx));
    }

    fn emitConstant(self: *Compiler, idx: u24, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .get_constant = idx }, region);
    }

    fn emitPushString(self: *Compiler, sid: RuntimeStrings.Id, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .push_string = sid }, region);
    }

    fn emitPushVar(self: *Compiler, sid: RuntimeStrings.Id, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .push_var = sid }, region);
    }

    fn emitCallFunctionConstant(self: *Compiler, idx: u24, region: Region) !void {
        _ = try self.ir().push(self.vm.allocator, .{ .call_function_constant = idx }, region);
    }

    fn printError(self: *Compiler, module_id: Module.Id, region: Region, comptime message: []const u8, args: anytype) !void {
        const module = self.vm.getModule(module_id);

        try self.writers.err.print("\nProgram Error: ", .{});
        try self.writers.err.print(message, args);
        try self.writers.err.print("\n\n", .{});

        try self.writers.err.print("{s}:", .{module.name});
        try region.printLineRelative(module.source, self.writers.err);
        try self.writers.err.print(":\n", .{});

        try module.highlight(region, self.writers.err);
        try self.writers.err.print("\n", .{});
    }

    fn goalAst(self: *Compiler, module_id: Module.Id) *const Ast {
        const goal = self.frontend.goals.get(module_id) orelse
            @panic("Internal Error: no goal ast for module");
        return &goal.ast;
    }

    fn goalDeclaration(ast: *const Ast, name: Frontend.PathTable.Id) *const Ast.Declaration {
        for (ast.declarations.items) |*decl| {
            if (decl.name == name) return decl;
        }
        @panic("Internal Error: no goal declaration for name");
    }

    fn goalFunctionBody(ast: *const Ast, name: Frontend.PathTable.Id) ?Ast.NodeId {
        if (ast.main_name == name) return ast.main;
        for (ast.declarations.items) |decl| {
            if (decl.name == name) return decl.body;
        }
        for (ast.goals.items) |rnode| {
            switch (rnode.node) {
                .lambda => |lambda| if (lambda.name == name) return lambda.body,
                else => {},
            }
        }
        return null;
    }

    fn goalLambdaCaptures(ast: *const Ast, name: Frontend.PathTable.Id) usize {
        for (ast.goals.items) |rnode| {
            switch (rnode.node) {
                .lambda => |lambda| if (lambda.name == name) return lambda.captures.items.len,
                else => {},
            }
        }
        return 0;
    }

    fn emitGoalFunctionBody(
        self: *Compiler,
        module_id: Module.Id,
        node: *DependencyGraphNode,
        function: *Elem.DynElem.Function,
        ast: *const Ast,
        body: Ast.NodeId,
        captures_count: usize,
        region: Region,
    ) !void {
        try self.functions.append(self.vm.allocator, function);
        try self.pushDeclNode(node);
        try self.beginFunctionIr();

        try self.pushLocalPlaceholders(module_id, function.arity, region);
        try self.pushMatchReserve(region);

        if (captures_count > 0) {
            try self.emitOp(.SetClosureCaptures, region);
        }

        try self.writeGoal(module_id, ast, body);
        try self.finishFunctionIr(module_id);

        _ = self.functions.pop();
        _ = self.decl_nodes.pop();
    }

    fn writeGoal(self: *Compiler, module_id: Module.Id, ast: *const Ast, id: Ast.NodeId) Error!void {
        const rnode = ast.goals.items[id];
        const region = rnode.region;
        switch (rnode.node) {
            .true => try self.writeConstant(module_id, Elem.boolean(true), region),
            .false => try self.writeConstant(module_id, Elem.boolean(false), region),
            .null => try self.writeConstant(module_id, Elem.nullConst, region),
            .string => |s| try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert(s)), region),
            .number_string => |ns| try self.writeConstant(module_id, try self.numberStringNodeToElem(ns.number, ns.negated), region),
            .number_float => |f| try self.writeConstant(module_id, Elem.numberFloat(f), region),
            .ident => |ident| try self.writeGoalIdentValue(module_id, ident, true, region),
            .call => |call| try self.writeGoalCall(module_id, ast, call, region),
            .lambda => |*lambda| try self.writeGoalLambda(module_id, lambda, region),
            .seq => |seq| try self.writeGoalSeq(module_id, ast, seq, region),
            .alt => |arms| try self.writeGoalAlt(module_id, ast, arms.items, region),
            .merge => |merge| {
                try self.writeGoal(module_id, ast, merge.left);
                const jumpIndex = try self.emitJump(.JumpIfFailure, region);
                try self.writeGoal(module_id, ast, merge.right);
                try self.emitOp(.Merge, region);
                self.patchJump(jumpIndex);
            },
            .mult => |mult| {
                try self.writeGoal(module_id, ast, mult.left);
                const jumpIndex = if (ast.containsBind(mult.left)) try self.emitJump(.JumpIfFailure, region) else null;
                try self.writeGoal(module_id, ast, mult.right);
                try self.emitOp(.RepeatValue, region);
                if (jumpIndex) |index| self.patchJump(index);
            },
            .neg => |inner| {
                // Parser negation changes the parser literal; value negation changes its result.
                const inner_node = ast.goals.items[inner].node;
                if (inner_node == .call) {
                    const callee = ast.goals.items[inner_node.call.callee];
                    const negatable = switch (callee.node) {
                        .number_string => true,
                        .ident => |i| !self.frontend.nameIsValueCase(i.name),
                        else => false,
                    };
                    if (negatable) {
                        try self.writeGoalNegatedParser(module_id, ast, inner_node.call.callee, region);
                        try self.emitUnaryOp(.CallFunction, 0, region);
                        return;
                    }
                }
                try self.writeGoal(module_id, ast, inner);
                try self.emitOp(.NegateNumber, region);
            },
            .to_string => |inner| {
                try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert("")), region);
                try self.writeGoal(module_id, ast, inner);
                try self.emitOp(.MergeAsString, region);
            },
            .array => |elems| try self.writeGoalArray(module_id, ast, elems.items, region),
            .object => |pairs| try self.writeGoalObject(module_id, ast, pairs.items, region),
            .repeat => |*repeat| try self.writeGoalRepeat(module_id, ast, repeat, region),
            .range => @panic("Internal Error: bare range goal outside call position"),
            .match => |*match| try self.writeGoalMatch(module_id, ast, match),
        }
    }

    // Evaluate an identifier. When invoke_functions is false, pass function globals
    // as values instead of invoking zero-arity value functions.
    fn writeGoalIdentValue(self: *Compiler, module_id: Module.Id, ident: Ast.Ident, invoke_functions: bool, region: Region) Error!void {
        switch (ident.resolution) {
            .local => |slot| try self.emitUnaryOp(.GetLocal, slot, region),
            .placeholder => try self.emitOp(.PushUnderscoreVar, region),
            .global => {
                const global = self.resolveGlobal(module_id, ident.name) orelse {
                    try self.printError(module_id, region, "undefined variable '{s}'", .{self.frontend.pathString(ident.name)});
                    return Error.UndefinedVariable;
                };
                if (invoke_functions and global.isDynType(.Function) and global.asDyn().asFunction().arity == 0) {
                    try self.writeCallFunctionConstant(module_id, global, region);
                } else {
                    try self.writeConstant(module_id, global, region);
                }
            },
            .unresolved => @panic("Internal Error: unresolved ident survived binding"),
        }
    }

    fn writeGoalCall(self: *Compiler, module_id: Module.Id, ast: *const Ast, call: Ast.Call, region: Region) Error!void {
        const callee = ast.goals.items[call.callee];
        switch (callee.node) {
            .ident => |ident| try self.writeGoalFunctionCall(module_id, ast, ident, call, region, callee.region),
            .string => |string| {
                std.debug.assert(call.args.len == 0);
                if (string.len == 0) {
                    try self.emitOp(.PushEmptyString, region);
                } else if (string.len == 1) {
                    try self.emitUnaryOp(.ParseChar, string[0], region);
                } else {
                    const sid = try self.vm.strings.insert(string);
                    try self.writeCallFunctionConstant(module_id, Elem.string(sid), region);
                }
            },
            .number_string => |ns| {
                std.debug.assert(call.args.len == 0);
                if (ns.number.len == 1 and !ns.negated) {
                    try self.emitUnaryOp(.ParseNumberStringChar, ns.number[0], region);
                } else {
                    const elem = try self.numberStringNodeToElem(ns.number, ns.negated);
                    try self.writeCallFunctionConstant(module_id, elem, region);
                }
            },
            .range => |range| try self.writeGoalRangeParser(module_id, ast, range, region),
            .neg => |inner| {
                try self.writeGoalNegatedParser(module_id, ast, inner, region);
                try self.emitUnaryOp(.CallFunction, 0, region);
            },
            else => {
                try self.writeGoal(module_id, ast, call.callee);
                try self.emitUnaryOp(.CallFunction, @intCast(call.args.len), region);
            },
        }
    }

    fn writeGoalNegatedParser(self: *Compiler, module_id: Module.Id, ast: *const Ast, inner: Ast.NodeId, region: Region) Error!void {
        const rnode = ast.goals.items[inner];
        switch (rnode.node) {
            .number_string => |ns| {
                const elem = try self.numberStringNodeToElem(ns.number, !ns.negated);
                try self.writeConstant(module_id, elem, rnode.region);
            },
            .ident => |ident| {
                try self.writeGoalIdentValue(module_id, ident, false, region);
                try self.emitOp(.NegateParser, region);
            },
            else => {
                try self.printError(module_id, region, "Negated parser must be a number or named number parser", .{});
                return Error.InvalidAst;
            },
        }
    }

    fn writeGoalFunctionCall(
        self: *Compiler,
        module_id: Module.Id,
        ast: *const Ast,
        ident: Ast.Ident,
        call: Ast.Call,
        call_region: Region,
        callee_region: Region,
    ) Error!void {
        const args = call.args;
        var function_elem: ?*Elem.DynElem.Function = null;

        switch (ident.resolution) {
            .local => |slot| {
                if (args.len == 0) {
                    try self.emitUnaryOp(.CallFunctionLocal, slot, call_region);
                    return;
                }
                try self.emitUnaryOp(.GetLocal, slot, callee_region);
            },
            .global => {
                const global = self.resolveGlobal(module_id, ident.name) orelse {
                    if (args.len == 0) {
                        try self.printError(module_id, callee_region, "undefined variable '{s}'", .{self.frontend.pathString(ident.name)});
                    } else {
                        try self.printError(module_id, callee_region, "Undefined function '{s}'", .{self.frontend.pathString(ident.name)});
                    }
                    return Error.UndefinedVariable;
                };
                if (args.len == 0) {
                    // Container aliases yield their value; scalar parser aliases must still parse.
                    if (global.isDynType(.Array) or global.isDynType(.Object)) {
                        try self.writeConstant(module_id, global, call_region);
                    } else {
                        try self.writeCallFunctionConstant(module_id, global, call_region);
                    }
                    return;
                }
                if (!global.isDynType(.Function)) {
                    try self.printError(module_id, callee_region, "Only named functions can be called", .{});
                    return Error.InvalidAst;
                }
                function_elem = global.asDyn().asFunction();
                try self.writeConstant(module_id, global, callee_region);
            },
            .placeholder, .unresolved => @panic("Internal Error: uncallable ident resolution"),
        }

        if (function_elem) |f| {
            if (f.arity != args.len) {
                const name = self.vm.strings.get(f.name);
                try self.printError(module_id, call_region, "Function '{s}' expects {d} arguments but got {d}", .{ name, f.arity, args.len });
                return if (f.arity < args.len) Error.FunctionCallTooManyArgs else Error.FunctionCallTooFewArgs;
            }
        } else if (!self.frontend.nameIsValueCase(ident.name)) {
            // Parser-named local callees require runtime arity and parameter-kind checks.
            if (args.len > std.math.maxInt(u5)) {
                try self.printError(module_id, call_region, "Can't have more than {} arguments.", .{std.math.maxInt(u5)});
                return Error.MaxFunctionArgs;
            }
            try self.emitUnaryOp(.AssertFunctionArity, @intCast(args.len), call_region);

            if (args.len < 8) {
                try self.emitUnaryOp(.AssertParamTypes, @intCast(call.value_args & 0x7F), call_region);
            } else {
                try self.emitLongOp(.AssertParamTypes4, call.value_args, call_region);
            }
        }

        for (args) |arg| {
            try self.writeGoalArg(module_id, ast, arg);
        }

        try self.emitUnaryOp(.CallFunction, @intCast(args.len), call_region);
    }

    // Parser arguments pass function values; value arguments evaluate eagerly.
    fn writeGoalArg(self: *Compiler, module_id: Module.Id, ast: *const Ast, id: Ast.NodeId) Error!void {
        const rnode = ast.goals.items[id];
        switch (rnode.node) {
            .ident => |ident| {
                const invoke = self.frontend.nameIsValueCase(ident.name);
                try self.writeGoalIdentValue(module_id, ident, invoke, rnode.region);
            },
            else => try self.writeGoal(module_id, ast, id),
        }
    }

    fn writeGoalLambda(self: *Compiler, module_id: Module.Id, lambda: *const Ast.Lambda, region: Region) Error!void {
        const key = GlobalKey{ .module_id = module_id, .name = lambda.name };
        const function = try self.declareAnonFunction(key);

        const constId = try self.makeConstant(module_id, function.dyn.elem());
        try self.emitConstant(constId, region);

        const captures = lambda.captures.items;
        if (captures.len == 0) return;

        const anon_node = self.frontend.getNode(key);
        const local_count: u8 = @intCast(anon_node.anonymous_function.locals.items.len);
        try self.emitUnaryOp(.CreateClosure, local_count, region);

        // Capture slots precede other locals and must follow capture order.
        const lambda_locals = anon_node.locals();
        for (lambda_locals[0..captures.len]) |sid| {
            const fromSlot = self.resolver().localSlotSid(sid) orelse
                @panic("Internal Error: capture source slot missing");
            try self.emitUnaryOp(.CaptureLocal, @intCast(fromSlot), region);
        }
    }

    fn writeGoalSeq(self: *Compiler, module_id: Module.Id, ast: *const Ast, seq: Ast.Seq, region: Region) Error!void {
        const goals = seq.goals.items;
        var end_jumps = ArrayList(Ir.Index).empty;
        defer end_jumps.deinit(self.vm.allocator);

        for (goals[0..seq.result]) |g| {
            // An empty-string parser always succeeds without consuming input.
            const g_node = ast.goals.items[g].node;
            if (g_node == .call) {
                const callee = ast.goals.items[g_node.call.callee].node;
                if (callee == .string and callee.string.len == 0) continue;
            }
            try self.writeGoal(module_id, ast, g);
            try end_jumps.append(self.vm.allocator, try self.emitJump(.TakeRight, region));
        }
        try self.writeGoal(module_id, ast, goals[seq.result]);
        for (goals[seq.result + 1 ..]) |g| {
            const jumpIndex = try self.emitJump(.JumpIfFailure, region);
            try self.writeGoal(module_id, ast, g);
            try self.emitOp(.TakeLeft, region);
            self.patchJump(jumpIndex);
        }
        for (end_jumps.items) |jumpIndex| self.patchJump(jumpIndex);
    }

    fn writeGoalAlt(self: *Compiler, module_id: Module.Id, ast: *const Ast, arms: []const Ast.AltArm, region: Region) Error!void {
        var end_jumps = ArrayList(Ir.Index).empty;
        defer end_jumps.deinit(self.vm.allocator);

        for (arms, 0..) |arm, i| {
            const last = i == arms.len - 1;
            if (arm.guard) |guard| {
                try self.emitOp(.SetInputMark, region);
                try self.writeGoal(module_id, ast, guard);
                if (arm.body) |body| {
                    const next = try self.emitJump(.ConditionalThen, region);
                    try self.writeGoal(module_id, ast, body);
                    if (!last) {
                        try end_jumps.append(self.vm.allocator, try self.emitJump(.Jump, region));
                        self.patchJump(next);
                    } else {
                        // A guarded last arm has no fallthrough arm: the
                        // failed guard is the alt's failure.
                        try end_jumps.append(self.vm.allocator, try self.emitJump(.Jump, region));
                        self.patchJump(next);
                        try self.emitOp(.PushFail, region);
                    }
                } else {
                    try end_jumps.append(self.vm.allocator, try self.emitJump(.Or, region));
                    if (last) try self.emitOp(.PushFail, region);
                }
            } else {
                // A body-only arm commits the alt: success or failure, no
                // later arm runs.
                try self.writeGoal(module_id, ast, arm.body.?);
                if (!last) {
                    try end_jumps.append(self.vm.allocator, try self.emitJump(.Jump, region));
                }
            }
        }
        for (end_jumps.items) |jumpIndex| self.patchJump(jumpIndex);
    }

    fn goalValueToElem(self: *Compiler, ast: *const Ast, id: Ast.NodeId) !?Elem {
        return switch (ast.goals.items[id].node) {
            .false => Elem.boolean(false),
            .true => Elem.boolean(true),
            .null => Elem.nullConst,
            .number_float => |f| Elem.numberFloat(f),
            .number_string => |ns| try self.numberStringNodeToElem(ns.number, ns.negated),
            .string => |s| Elem.string(try self.vm.strings.insert(s)),
            .array => |elems| if (elems.items.len == 0) blk: {
                var empty = try Elem.DynElem.Array.create(self.vm, 0);
                break :blk empty.dyn.elem();
            } else null,
            .object => |pairs| if (pairs.items.len == 0) blk: {
                var empty = try Elem.DynElem.Object.create(self.vm, 0);
                break :blk empty.dyn.elem();
            } else null,
            else => null,
        };
    }

    fn writeGoalArray(self: *Compiler, module_id: Module.Id, ast: *const Ast, elems: []const Ast.NodeId, region: Region) Error!void {
        if (elems.len == 0) {
            return try self.emitOp(.PushEmptyArray, region);
        }

        var array = try Elem.DynElem.Array.create(self.vm, elems.len);
        const constant_index = self.ir().nextIndex();
        try self.writeConstant(module_id, array.dyn.elem(), region);

        var end_jumps = ArrayList(Ir.Index).empty;
        defer end_jumps.deinit(self.vm.allocator);

        var mutated = false;
        for (elems, 0..) |elem_id, index| {
            var literal = try self.goalValueToElem(ast, elem_id);
            if (literal == null) {
                const node = ast.goals.items[elem_id].node;
                if (node == .ident and node.ident.resolution == .global) {
                    if (self.resolveGlobal(module_id, node.ident.name)) |global| {
                        if (!global.isDynType(.Function)) literal = global;
                    }
                }
            }
            if (literal) |elem| {
                try array.append(self.vm, elem);
            } else {
                try self.writeGoal(module_id, ast, elem_id);
                try self.emitUnaryOp(.InsertAtIndex, @intCast(index), ast.goals.items[elem_id].region);
                if (ast.containsBind(elem_id)) {
                    try end_jumps.append(self.vm.allocator, try self.emitJump(.JumpIfFailure, region));
                }
                try array.append(self.vm, try self.placeholderVar());
                mutated = true;
            }
        }
        for (end_jumps.items) |jumpIndex| self.patchJump(jumpIndex);
        if (mutated) self.ir().patchConstantMutable(constant_index);
    }

    fn writeGoalObject(self: *Compiler, module_id: Module.Id, ast: *const Ast, pairs: []const Ast.ObjectPair, region: Region) Error!void {
        if (pairs.len == 0) {
            return try self.emitOp(.PushEmptyObject, region);
        }

        var object = try Elem.DynElem.Object.create(self.vm, 0);
        const constant_index = self.ir().nextIndex();
        try self.writeConstant(module_id, object.dyn.elem(), region);

        var end_jumps = ArrayList(Ir.Index).empty;
        defer end_jumps.deinit(self.vm.allocator);

        var mutated = false;
        for (pairs, 0..) |pair, index| {
            const key_literal = try self.goalValueToElem(ast, pair.key);
            const value_literal = try self.goalValueToElem(ast, pair.value);
            if (key_literal != null and value_literal != null and key_literal.?.isType(.String)) {
                if (key_literal.?.isType(.Dyn)) try self.vm.pushTempDyn(key_literal.?.asDyn());
                defer if (key_literal.?.isType(.Dyn)) self.vm.dropTempDyn();
                if (value_literal.?.isType(.Dyn)) try self.vm.pushTempDyn(value_literal.?.asDyn());
                defer if (value_literal.?.isType(.Dyn)) self.vm.dropTempDyn();

                try object.put(self.vm, key_literal.?.asString(), value_literal.?);
            } else {
                std.debug.assert(index <= 255);
                const pos: u8 = @intCast(index);
                try object.putReservedId(self.vm, pos, try self.placeholderVar());
                const key_binds = ast.containsBind(pair.key);
                try self.writeGoal(module_id, ast, pair.key);
                if (key_binds) {
                    const skip_value = try self.emitJump(.JumpIfFailure, region);
                    try self.writeGoal(module_id, ast, pair.value);
                    const insert = try self.emitJump(.Jump, region);
                    self.patchJump(skip_value);
                    try self.emitOp(.PushNull, region);
                    self.patchJump(insert);
                } else {
                    try self.writeGoal(module_id, ast, pair.value);
                }
                try self.emitUnaryOp(.InsertKeyVal, pos, ast.goals.items[pair.key].region);
                if (key_binds or ast.containsBind(pair.value)) {
                    try end_jumps.append(self.vm.allocator, try self.emitJump(.JumpIfFailure, region));
                }
                mutated = true;
            }
        }
        for (end_jumps.items) |jumpIndex| self.patchJump(jumpIndex);
        if (mutated) self.ir().patchConstantMutable(constant_index);
    }

    fn writeGoalRangeParser(self: *Compiler, module_id: Module.Id, ast: *const Ast, range: Ast.Range, region: Region) Error!void {
        if (range.lower != null and range.upper != null) {
            try self.writeGoalBoundedRange(module_id, ast, range.lower.?, range.upper.?, region);
        } else if (range.lower) |lower| {
            try self.writeGoalHalfRange(module_id, ast, lower, .ParseLowerBoundedRange, 0, 0x10ffff, region);
        } else {
            try self.writeGoalHalfRange(module_id, ast, range.upper.?, .ParseUpperBoundedRange, 0x10ffff, 0x10ffff, region);
        }
    }

    fn writeGoalBoundedRange(self: *Compiler, module_id: Module.Id, ast: *const Ast, low: Ast.NodeId, high: Ast.NodeId, region: Region) Error!void {
        const low_node = ast.goals.items[low].node;
        const high_node = ast.goals.items[high].node;

        if (low_node == .string and high_node == .string) {
            const low_codepoint = parsing.utf8Decode(low_node.string) orelse {
                try self.printError(module_id, ast.goals.items[low].region, "Character range bound must be a single codepoint", .{});
                return Error.RangeNotSingleCodepoint;
            };
            const high_codepoint = parsing.utf8Decode(high_node.string) orelse {
                try self.printError(module_id, ast.goals.items[high].region, "Character range bound must be a single codepoint", .{});
                return Error.RangeNotSingleCodepoint;
            };
            if (low_codepoint > high_codepoint) {
                try self.printError(module_id, region, "Range upper bound codepoint is less than the lower bound", .{});
                return Error.RangeCodepointsUnordered;
            } else if (low_codepoint == 0 and high_codepoint == 0x10ffff) {
                try self.emitOp(.ParseCodepoint, region);
            } else if (low_codepoint <= 255 and high_codepoint <= 255) {
                try self.emitBytePair(
                    .ParseCodepointRange,
                    @intCast(low_codepoint),
                    ast.goals.items[low].region,
                    @intCast(high_codepoint),
                    ast.goals.items[high].region,
                    region,
                );
            } else {
                try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert(low_node.string)), ast.goals.items[low].region);
                try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert(high_node.string)), ast.goals.items[high].region);
                try self.emitOp(.ParseRange, region);
            }
            return;
        }

        if (low_node == .number_string and high_node == .number_string) {
            const low_elem = try self.numberStringNodeToElem(low_node.number_string.number, low_node.number_string.negated);
            const high_elem = try self.numberStringNodeToElem(high_node.number_string.number, high_node.number_string.negated);
            const low_num = low_elem.asNumberString().toNumberFloat(self.vm.strings);
            const high_num = high_elem.asNumberString().toNumberFloat(self.vm.strings);
            if (!low_num.isInteger(self.vm.strings) or !high_num.isInteger(self.vm.strings)) {
                try self.printError(module_id, region, "Range bound must be an integer", .{});
                return Error.RangeInvalidNumberFormat;
            }
            const low_int = try low_num.asInteger(self.vm.strings);
            const high_int = try high_num.asInteger(self.vm.strings);
            if (low_int > high_int) {
                try self.printError(module_id, region, "Range upper bound is less than the lower bound", .{});
                return Error.RangeIntegersUnordered;
            } else if (0 <= low_int and low_int <= 255 and 0 <= high_int and high_int <= 255) {
                try self.emitBytePair(
                    .ParseIntegerRange,
                    @intCast(low_int),
                    ast.goals.items[low].region,
                    @intCast(high_int),
                    ast.goals.items[high].region,
                    region,
                );
            } else {
                try self.writeConstant(module_id, low_num, ast.goals.items[low].region);
                try self.writeConstant(module_id, high_num, ast.goals.items[high].region);
                try self.emitOp(.ParseRange, region);
            }
            return;
        }

        try self.writeGoalRangeBound(module_id, ast, low, region);
        try self.writeGoalRangeBound(module_id, ast, high, region);
        try self.emitOp(.ParseRange, region);
    }

    fn writeGoalRangeBound(self: *Compiler, module_id: Module.Id, ast: *const Ast, id: Ast.NodeId, region: Region) Error!void {
        const rnode = ast.goals.items[id];
        switch (rnode.node) {
            .string => |s| {
                _ = parsing.utf8Decode(s) orelse {
                    try self.printError(module_id, rnode.region, "Character range bound must be a single codepoint", .{});
                    return Error.RangeNotSingleCodepoint;
                };
                try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert(s)), rnode.region);
            },
            .number_string => |ns| {
                const elem = try self.numberStringNodeToElem(ns.number, ns.negated);
                const num = elem.asNumberString().toNumberFloat(self.vm.strings);
                if (!num.isInteger(self.vm.strings)) {
                    try self.printError(module_id, rnode.region, "Range bound must be an integer", .{});
                    return Error.RangeInvalidNumberFormat;
                }
                try self.writeConstant(module_id, num, rnode.region);
            },
            .ident => |ident| try self.writeGoalIdentValue(module_id, ident, false, rnode.region),
            .neg => |inner| try self.writeGoalNegatedParser(module_id, ast, inner, region),
            else => {
                try self.printError(module_id, rnode.region, "Range bound must be an integer or codepoint", .{});
                return Error.InvalidAst;
            },
        }
    }

    fn writeGoalHalfRange(self: *Compiler, module_id: Module.Id, ast: *const Ast, bound: Ast.NodeId, op: OpCode, full_low: u21, full_high: u21, region: Region) Error!void {
        const rnode = ast.goals.items[bound];
        switch (rnode.node) {
            .string => |s| {
                const codepoint = parsing.utf8Decode(s) orelse {
                    try self.printError(module_id, rnode.region, "Character range bound must be a single codepoint", .{});
                    return Error.RangeNotSingleCodepoint;
                };
                const full = if (op == .ParseLowerBoundedRange) codepoint == full_low else codepoint == full_high;
                if (full) {
                    try self.emitOp(.ParseCodepoint, region);
                } else {
                    try self.writeConstant(module_id, Elem.string(try self.vm.strings.insert(s)), rnode.region);
                    try self.emitOp(op, region);
                }
            },
            .number_string => |ns| {
                const elem = try self.numberStringNodeToElem(ns.number, ns.negated);
                const num = elem.asNumberString().toNumberFloat(self.vm.strings);
                const f = num.asFloat();
                if (@trunc(f) != f) {
                    try self.printError(module_id, rnode.region, "Range bound must be an integer", .{});
                    return Error.RangeInvalidNumberFormat;
                }
                try self.writeConstant(module_id, num, rnode.region);
                try self.emitOp(op, region);
            },
            .ident => |ident| {
                try self.writeGoalIdentValue(module_id, ident, false, region);
                try self.emitOp(op, region);
            },
            .neg => |inner| {
                try self.writeGoalNegatedParser(module_id, ast, inner, region);
                try self.emitOp(op, region);
            },
            else => {
                try self.printError(module_id, rnode.region, "Range bound must be an integer or codepoint", .{});
                return Error.InvalidAst;
            },
        }
    }

    // How a repeat count test constrains the loop: an exact evaluable
    // count, a range, a plain binder, or a compound set that only a
    // count destructure can decide.
    const CountShape = union(enum) {
        none,
        exact,
        range: Ast.Constraint.Kind,
        destructure,
    };

    fn goalCountShape(ast: *const Ast, count_test: ?Ast.SetId) CountShape {
        const set_id = count_test orelse return .none;
        const constraints = ast.constraint_sets.items[set_id].constraints.items;
        if (constraints.len != 1) return .destructure;
        return switch (constraints[0].kind) {
            .eq_const, .eq_slot, .eq_global, .eval_eq => .exact,
            .in_range => .{ .range = constraints[0].kind },
            else => .destructure,
        };
    }

    fn writeGoalLimitValue(self: *Compiler, module_id: Module.Id, ast: *const Ast, limit: Ast.Limit, region: Region) Error!void {
        switch (limit) {
            .read => |local| try self.emitUnaryOp(.GetLocal, local.slot, region),
            .global => |name| {
                const global = self.resolveGlobal(module_id, name) orelse {
                    try self.printError(module_id, region, "undefined variable '{s}'", .{self.frontend.pathString(name)});
                    return Error.UndefinedVariable;
                };
                try self.writeConstant(module_id, global, region);
            },
            .expr => |expr| try self.writeGoal(module_id, ast, expr),
            .none, .bind, .local, .solve => @panic("Internal Error: repeat cap is not evaluable"),
        }
    }

    fn writeGoalRepeat(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, region: Region) Error!void {
        switch (goalCountShape(ast, repeat.count_test)) {
            .exact => {
                std.debug.assert(repeat.cap != .none);
                try self.writeGoalRepeatCounted(module_id, ast, repeat, region);
            },
            .none => {
                if (repeat.cap != .none) {
                    try self.writeGoalRepeatOptional(module_id, ast, repeat, null, region);
                } else {
                    try self.writeGoalRepeatGreedy(module_id, ast, repeat.body, region);
                }
            },
            .range => |kind| {
                const lower = kind.in_range.lower;
                const lower_evaluable = switch (lower) {
                    .read, .global, .expr => true,
                    else => false,
                };
                if (lower_evaluable and repeat.cap != .none) {
                    try self.writeGoalRepeatRangeBounded(module_id, ast, repeat, lower, region);
                } else if (lower_evaluable) {
                    try self.writeGoalRepeatRequired(module_id, ast, repeat, lower, region);
                } else if (repeat.cap != .none) {
                    try self.writeGoalRepeatOptional(module_id, ast, repeat, repeat.count_test, region);
                } else {
                    try self.writeGoalRepeatUnknown(module_id, ast, repeat, region);
                }
            },
            .destructure => {
                if (repeat.cap != .none) {
                    try self.writeGoalRepeatOptional(module_id, ast, repeat, repeat.count_test, region);
                } else {
                    try self.writeGoalRepeatUnknown(module_id, ast, repeat, region);
                }
            },
        }
    }

    // Require exactly the specified number of successful iterations.
    fn writeGoalRepeatCounted(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, region: Region) Error!void {
        const count_region: Region = if (repeat.count_test) |set_id|
            ast.constraint_sets.items[set_id].region
        else
            region;
        try self.writeConstant(module_id, Elem.nullConst, region);

        try self.writeGoalLimitValue(module_id, ast, repeat.cap, count_region);
        try self.emitOp(.ValidateRepeatPattern, count_region);
        const nullJump = try self.emitJump(.JumpIfZero, region);

        const loopStart = self.ir().nextIndex();
        try self.emitOp(.Swap, region);
        try self.writeGoal(module_id, ast, repeat.body);
        try self.emitOp(.Merge, region);
        const failureJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Decrement, region);
        const doneJump = try self.emitJump(.JumpIfZero, region);
        try self.emitJumpBack(.JumpBack, loopStart, region);

        self.patchJump(failureJump);
        try self.emitOp(.Swap, region);

        self.patchJump(nullJump);
        self.patchJump(doneJump);
        try self.emitOp(.Drop, region);
    }

    // Repeat greedily up to the cap, then test the achieved count when required.
    fn writeGoalRepeatOptional(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, count_set: ?Ast.SetId, region: Region) Error!void {
        try self.writeConstant(module_id, Elem.nullConst, region);

        try self.writeGoalLimitValue(module_id, ast, repeat.cap, region);
        try self.emitOp(.ValidateRepeatPattern, region);
        const nullJump = try self.emitJump(.JumpIfZero, region);

        const loopStart = self.ir().nextIndex();
        try self.emitOp(.Swap, region);
        try self.emitOp(.SetInputMark, region);
        try self.writeGoal(module_id, ast, repeat.body);
        const failureJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.PopInputMark, region);
        try self.emitOp(.Merge, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Decrement, region);
        const doneJump = try self.emitJump(.JumpIfZero, region);
        try self.emitJumpBack(.JumpBack, loopStart, region);

        self.patchJump(failureJump);
        try self.emitOp(.ResetInput, region);
        try self.emitOp(.Drop, region);
        try self.emitOp(.Swap, region);

        self.patchJump(nullJump);
        self.patchJump(doneJump);

        if (count_set) |set_id| {
            // remaining -> achieved: -remaining + cap
            try self.emitOp(.NegateNumber, region);
            try self.writeGoalLimitValue(module_id, ast, repeat.cap, region);
            try self.emitOp(.Merge, region);
            try self.writeGoalCountDestructure(module_id, ast, set_id, region);
        }

        try self.emitOp(.Drop, region);
    }

    // Require the lower bound, then repeat greedily and test the total count.
    fn writeGoalRepeatRequired(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, lower: Ast.Limit, region: Region) Error!void {
        const count_set = repeat.count_test.?;
        const upper_binds = blk: {
            const constraints = ast.constraint_sets.items[count_set].constraints.items;
            break :blk constraints[0].kind.in_range.upper == .bind;
        };

        try self.writeConstant(module_id, Elem.nullConst, region);

        try self.writeGoalLimitValue(module_id, ast, lower, region);
        try self.emitOp(.ValidateRepeatPattern, region);
        const skipLowerJump = try self.emitJump(.JumpIfZero, region);

        const loopStartRequired = self.ir().nextIndex();
        try self.emitOp(.Swap, region);
        try self.writeGoal(module_id, ast, repeat.body);
        try self.emitOp(.Merge, region);
        const failureLowerJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Decrement, region);
        const doneLowerJump = try self.emitJump(.JumpIfZero, region);
        try self.emitJumpBack(.JumpBack, loopStartRequired, region);

        self.patchJump(skipLowerJump);
        self.patchJump(doneLowerJump);

        try self.emitOp(.Swap, region);

        const loopStartOptional = self.ir().nextIndex();
        try self.emitOp(.SetInputMark, region);
        try self.writeGoal(module_id, ast, repeat.body);
        const failureOptionalJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.PopInputMark, region);
        try self.emitOp(.Merge, region);
        if (upper_binds) {
            try self.emitOp(.Swap, region);
            try self.emitOp(.Increment, region);
            try self.emitOp(.Swap, region);
        }
        try self.emitJumpBack(.JumpBack, loopStartOptional, region);

        self.patchJump(failureOptionalJump);
        try self.emitOp(.ResetInput, region);
        try self.emitOp(.Drop, region);

        if (upper_binds) {
            // optional count -> total: optional + lower
            try self.emitOp(.Swap, region);
            try self.writeGoalLimitValue(module_id, ast, lower, region);
            try self.emitOp(.Merge, region);
            try self.writeGoalCountDestructure(module_id, ast, count_set, region);
            try self.emitOp(.Swap, region);
        }

        self.patchJump(failureLowerJump);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Drop, region);
    }

    // Require the lower bound, then allow up to cap-minus-lower optional iterations.
    fn writeGoalRepeatRangeBounded(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, lower: Ast.Limit, region: Region) Error!void {
        try self.writeConstant(module_id, Elem.nullConst, region);

        try self.writeGoalLimitValue(module_id, ast, lower, region);
        try self.emitOp(.ValidateRepeatPattern, region);
        const skipLowerJump = try self.emitJump(.JumpIfZero, region);

        const loopStartRequired = self.ir().nextIndex();
        try self.emitOp(.Swap, region);
        try self.writeGoal(module_id, ast, repeat.body);
        try self.emitOp(.Merge, region);
        const failureLowerJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Decrement, region);
        const doneLowerJump = try self.emitJump(.JumpIfZero, region);
        try self.emitJumpBack(.JumpBack, loopStartRequired, region);

        self.patchJump(skipLowerJump);
        self.patchJump(doneLowerJump);

        try self.emitOp(.Drop, region);
        try self.writeGoalLimitValue(module_id, ast, repeat.cap, region);
        try self.writeGoalLimitValue(module_id, ast, lower, region);
        try self.emitOp(.NegateNumber, region);
        try self.emitOp(.Merge, region);
        try self.emitOp(.ValidateRepeatPattern, region);
        const skipUpperJump = try self.emitJump(.JumpIfZero, region);

        const loopStart = self.ir().nextIndex();
        try self.emitOp(.Swap, region);
        try self.emitOp(.SetInputMark, region);
        try self.writeGoal(module_id, ast, repeat.body);
        const failureUpperJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.PopInputMark, region);
        try self.emitOp(.Merge, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Decrement, region);
        const doneJump = try self.emitJump(.JumpIfZero, region);
        try self.emitJumpBack(.JumpBack, loopStart, region);

        self.patchJump(failureUpperJump);
        try self.emitOp(.ResetInput, region);
        try self.emitOp(.Drop, region);

        self.patchJump(failureLowerJump);
        try self.emitOp(.Swap, region);

        self.patchJump(skipUpperJump);
        self.patchJump(doneJump);
        try self.emitOp(.Drop, region);
    }

    // Repeat greedily and destructure the total iteration count.
    fn writeGoalRepeatUnknown(self: *Compiler, module_id: Module.Id, ast: *const Ast, repeat: *const Ast.Repeat, region: Region) Error!void {
        try self.writeConstant(module_id, Elem.numberFloat(0), region);
        try self.writeConstant(module_id, Elem.nullConst, region);

        const loopStart = self.ir().nextIndex();
        try self.emitOp(.SetInputMark, region);
        try self.writeGoal(module_id, ast, repeat.body);
        const failureJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.PopInputMark, region);
        try self.emitOp(.Merge, region);
        try self.emitOp(.Swap, region);
        try self.emitOp(.Increment, region);
        try self.emitOp(.Swap, region);
        try self.emitJumpBack(.JumpBack, loopStart, region);

        self.patchJump(failureJump);
        try self.emitOp(.ResetInput, region);
        try self.emitOp(.Drop, region);
        try self.emitOp(.Swap, region);
        try self.writeGoalCountDestructure(module_id, ast, repeat.count_test.?, region);
        try self.emitOp(.Drop, region);
    }

    // Iterate until the body fails; no count constraints at all.
    fn writeGoalRepeatGreedy(self: *Compiler, module_id: Module.Id, ast: *const Ast, body: Ast.NodeId, region: Region) Error!void {
        try self.writeConstant(module_id, Elem.nullConst, region);

        const loopStart = self.ir().nextIndex();
        try self.emitOp(.SetInputMark, region);
        try self.writeGoal(module_id, ast, body);
        const failureJump = try self.emitJump(.JumpIfFailure, region);
        try self.emitOp(.PopInputMark, region);
        try self.emitOp(.Merge, region);
        try self.emitJumpBack(.JumpBack, loopStart, region);

        self.patchJump(failureJump);
        try self.emitOp(.ResetInput, region);
        try self.emitOp(.Drop, region);
    }

    fn writeGoalCountDestructure(self: *Compiler, module_id: Module.Id, ast: *const Ast, set_id: Ast.SetId, region: Region) Error!void {
        const set = &ast.constraint_sets.items[set_id];
        try self.writeMatchSteps(module_id, ast, set.places.items, set.constraints.items, set.object_keys, &.{}, region);
    }

    fn writeGoalMatch(self: *Compiler, module_id: Module.Id, ast: *const Ast, match: *const Ast.Match) Error!void {
        try self.writeGoal(module_id, ast, match.scrutinee);

        if (match.arms.items.len != 1) @panic("Internal Error: multi-arm match lowering not implemented");
        const arm = &match.arms.items[0];

        const region = arm.region;

        try self.writeMatchSteps(module_id, ast, match.places.items, arm.constraints.items, arm.object_keys, arm.null_after, region);
    }

    // Emit inline match steps for a root pattern, whose scrutinee is the
    // value-stack top.
    fn writeMatchSteps(
        self: *Compiler,
        module_id: Module.Id,
        ast: *const Ast,
        places: []const Ast.PlaceDef,
        constraints: []const Ast.Constraint,
        object_keys: []const Ast.ObjectKeys,
        null_after: []const u8,
        region: Region,
    ) Error!void {
        // An already-failed scrutinee skips the steps and stays the result.
        // The skip lands past the whole match, so no window is open there.
        std.debug.assert(self.matchRegisters().open_scopes == 0);
        const skipJump = try self.emitJump(.JumpIfFailure, region);
        if (PatternScope.plainBindSlot(places, constraints)) |slot| {
            std.debug.assert(null_after.len == 0);
            try self.emitUnaryOp(.BindLocal, slot, region);
        } else {
            var scope = try PatternScope.init(self, module_id, ast, places, constraints, object_keys, .bind, null, region);
            defer scope.deinit();
            scope.null_after = null_after;
            try scope.write(.input, region);
        }
        self.patchJump(skipJump);
    }
};

// A pattern compiled against one value in its own register window. Nested scopes
// route failure to their parent or retry a search candidate. Claim arrays track
// keys consumed by searches and object repeats; object rests exclude those keys.
// Compare mode checks existing bindings when matching repeated chunks.
const PatternScope = struct {
    compiler: *Compiler,
    module_id: Module.Id,
    ast: *const Ast,
    places: []const Ast.PlaceDef,
    constraints: []const Ast.Constraint,
    object_keys: []const Ast.ObjectKeys,
    materialized: []bool,
    search_groups: []ClaimGroup,
    claim_groups: []ClaimGroup,
    bind_mode: BindMode,
    parent: ?*PatternScope,
    region: Region,
    first: u16,
    base: u8,
    next_reg: u8,
    width: u8,
    fallible: bool = false,
    // Locals an empty repeat may leave unbound, null once a root pattern matched.
    null_after: []const u8 = &.{},

    const Error = Compiler.Error;

    const ClaimGroup = struct {
        src: Ast.PlaceId,
        reg: Reg,
    };

    // Reserve persistent registers for places and claim arrays before allocating
    // per-constraint scratch registers. A place id is also its register index
    // from the scope's base.
    fn init(
        compiler: *Compiler,
        module_id: Module.Id,
        ast: *const Ast,
        places: []const Ast.PlaceDef,
        constraints: []const Ast.Constraint,
        object_keys: []const Ast.ObjectKeys,
        bind_mode: BindMode,
        parent: ?*PatternScope,
        region: Region,
    ) Error!PatternScope {
        const allocator = compiler.vm.allocator;
        const materialized = try allocator.alloc(bool, places.len);
        errdefer allocator.free(materialized);
        @memset(materialized, false);

        var scope = PatternScope{
            .compiler = compiler,
            .module_id = module_id,
            .ast = ast,
            .places = places,
            .constraints = constraints,
            .object_keys = object_keys,
            .materialized = materialized,
            .search_groups = &.{},
            .claim_groups = &.{},
            .bind_mode = bind_mode,
            .parent = parent,
            .region = region,
            .first = compiler.matchRegisters().first,
            .base = if (parent) |p| p.base + p.next_reg else 0,
            .next_reg = 0,
            .width = 0,
        };
        for (places) |_| _ = try scope.newReg();
        scope.search_groups = try scope.newSearchGroups();
        errdefer allocator.free(scope.search_groups);
        scope.claim_groups = try scope.newClaimGroups();
        return scope;
    }

    // One claim array register per searched place, in first-search order.
    fn newSearchGroups(self: *PatternScope) Error![]ClaimGroup {
        const allocator = self.compiler.vm.allocator;
        var search_groups = ArrayList(ClaimGroup).empty;
        errdefer search_groups.deinit(allocator);
        for (self.constraints) |constraint| switch (constraint.kind) {
            .search_key => |c| if (findClaimGroup(search_groups.items, c.place) == null) {
                try search_groups.append(allocator, .{ .src = c.place, .reg = try self.newReg() });
            },
            else => {},
        };
        return search_groups.toOwnedSlice(allocator);
    }

    // Reserve each object repeat's claim array for the whole scope so rest
    // constraints can read it.
    fn newClaimGroups(self: *PatternScope) Error![]ClaimGroup {
        const allocator = self.compiler.vm.allocator;
        var claim_groups = ArrayList(ClaimGroup).empty;
        errdefer claim_groups.deinit(allocator);
        for (self.constraints) |constraint| switch (constraint.kind) {
            .claim_members => |c| if (claimsMembers(constraint.lowering.claim)) {
                try claim_groups.append(allocator, .{ .src = c.place, .reg = try self.newReg() });
            },
            else => {},
        };
        return claim_groups.toOwnedSlice(allocator);
    }

    // Whether an object-merge repeat fills a claim array. An exact count
    // over an all-placeholder chunk is a divisibility check alone.
    fn claimsMembers(shape: Ast.ClaimLowering) bool {
        return shape.count == null or !shape.all_placeholder;
    }

    fn deinit(self: *PatternScope) void {
        const allocator = self.compiler.vm.allocator;
        allocator.free(self.materialized);
        allocator.free(self.search_groups);
        allocator.free(self.claim_groups);
    }

    // Allocate a window register. Per-constraint scratch registers are released
    // by writeSteps. A nested scope's registers sit above its parent's. Registers
    // share the frame's byte-addressed slots with locals, and the reservation
    // count must fit in a byte, so the last usable slot is 254.
    fn newReg(self: *PatternScope) Error!Reg {
        if (self.first + self.base + self.next_reg >= std.math.maxInt(u8)) {
            try self.compiler.printError(self.module_id, self.region, "Pattern too large to compile.", .{});
            return Error.MaxFunctionLocals;
        }
        const reg = self.regAt(self.next_reg);
        self.next_reg += 1;
        self.width = @max(self.width, self.next_reg);
        return reg;
    }

    fn regMark(self: *const PatternScope) u8 {
        return self.next_reg;
    }

    fn regRelease(self: *PatternScope, mark: u8) void {
        self.next_reg = mark;
    }

    fn push(self: *PatternScope, operand: Ir.Operand, region: Region) Error!Ir.Index {
        const index = try self.compiler.ir().push(self.compiler.vm.allocator, operand, region);
        if (Ir.operandOp(operand).failsToWindow()) self.fallible = true;
        return index;
    }

    // Match the value in src_reg against a nested pattern in its own scope.
    fn writeSubPattern(self: *PatternScope, set_id: Ast.SetId, src_reg: Reg, on_fail: SubFail, bind_mode: BindMode, region: Region) Error!void {
        const set = &self.ast.constraint_sets.items[set_id];
        var child = try PatternScope.init(self.compiler, self.module_id, self.ast, set.places.items, set.constraints.items, set.object_keys, bind_mode, self, region);
        defer child.deinit();
        try child.write(.{ .sub = .{ .src_reg = src_reg, .on_fail = on_fail } }, region);
    }

    // Fold a pattern constant for comparison, representing numbers as floats.
    fn goalPatternConstElem(self: *PatternScope, id: Ast.NodeId) Error!Elem {
        return switch (self.ast.goals.items[id].node) {
            .string => |s| Elem.string(try self.compiler.vm.strings.insert(s)),
            .number_float => |f| Elem.numberFloat(f),
            .number_string => |ns| blk: {
                const elem = try self.compiler.numberStringNodeToElem(ns.number, ns.negated);
                break :blk elem.asNumberString().toNumberFloat(self.compiler.vm.strings);
            },
            .true => Elem.boolean(true),
            .false => Elem.boolean(false),
            .null => Elem.nullConst,
            .neg => |inner| blk: {
                const folded = try self.goalPatternConstElem(inner);
                break :blk folded.negateNumber() catch return Error.NegatedNonNumber;
            },
            else => unreachable,
        };
    }

    const RangeDescriptor = struct { kind: RangeLimitKind, arg: u16 };

    // Encode one range bound for the MatchRepeatRange operand. Lowering
    // admits only open ends, bound reads, and constant expressions.
    fn rangeDescriptor(
        self: *PatternScope,
        limit: Ast.Limit,
        region: Region,
    ) Error!RangeDescriptor {
        switch (limit) {
            .none => return .{ .kind = .none, .arg = 0 },
            .read => |ls| return .{ .kind = .read, .arg = ls.slot },
            .bind, .local, .global, .solve => unreachable,
            .expr => |id| {
                std.debug.assert(self.ast.constPatternNode(id));
                const constant = try self.rangeBoundConstant(id, region);
                return .{ .kind = .const_elem, .arg = constant };
            },
        }
    }

    fn makeConstantU16(self: *PatternScope, elem: Elem, region: Region) Error!u16 {
        const idx = try self.compiler.makeConstant(self.module_id, elem);
        if (idx > std.math.maxInt(u16)) {
            try self.compiler.printError(self.module_id, region, "Too many constants for match step.", .{});
            return Error.TooManyConstants;
        }
        return @intCast(idx);
    }

    // The constant index of a constant range limit expression, which must
    // be an integer or codepoint.
    fn rangeBoundConstant(self: *PatternScope, id: Ast.NodeId, region: Region) Error!u16 {
        const elem = try self.goalPatternConstElem(id);
        if (!elem.isRangeBound(self.compiler.vm.*)) {
            try self.compiler.printError(self.module_id, region, "Range bound must be an integer or codepoint", .{});
            return Error.InvalidAst;
        }
        return self.makeConstantU16(elem, region);
    }

    // Load a root scrutinee from the stack or a nested scrutinee from its parent
    // window. Root mismatches yield failure; nested mismatches retry or cascade.
    const StepScrutinee = union(enum) {
        input,
        sub: SubStep,
    };

    const SubStep = struct {
        src_reg: Reg,
        on_fail: SubFail,
    };

    const SubFail = union(enum) {
        retry: Ir.Index,
        parent,
    };

    // Whether a scope's binds bind fresh or compare against already-bound
    // locals (repeat chunks after the first).
    const BindMode = enum { bind, compare };

    // The frame slot of the scope's register `index`, counted from its base.
    fn regAt(self: *const PatternScope, index: u8) Reg {
        return @enumFromInt(self.first + self.base + index);
    }

    fn placeReg(self: *const PatternScope, place: Ast.PlaceId) Reg {
        return self.regAt(@intCast(place));
    }

    // The slot of a pattern that is one unbound variable over the whole
    // scrutinee.
    fn plainBindSlot(places: []const Ast.PlaceDef, constraints: []const Ast.Constraint) ?u8 {
        if (places.len != 1 or constraints.len != 1) return null;
        return switch (constraints[0].kind) {
            .bind => |c| if (c.place == 0 and !c.maybe_bound) c.slot else null,
            else => null,
        };
    }

    // Emit a root or nested pattern using its places and scheduled constraints.
    fn write(self: *PatternScope, scrutinee: StepScrutinee, region: Region) Error!void {
        const enter_idx = try self.open(scrutinee, region);
        try self.writeSteps(region);
        try self.close(scrutinee, enter_idx, region);
    }

    // Open a window and load its scrutinee into its first register. Returns the
    // entry marker whose width and failure target close patches.
    fn open(self: *PatternScope, scrutinee: StepScrutinee, region: Region) Error!Ir.Index {
        self.compiler.matchRegisters().open_scopes += 1;
        const enter_idx = try self.push(.{ .w_enter = .{
            .start = self.regAt(0),
            .width = 0,
            .target = Ir.unpatched_jump,
        } }, region);

        switch (scrutinee) {
            .input => _ = try self.push(.{ .match_scrutinee = .{ .dst = self.placeReg(0) } }, region),
            .sub => |s| _ = try self.push(.{ .match_sub_scrutinee = .{ .dst = self.placeReg(0), .parent_src = s.src_reg } }, region),
        }
        self.materialized[0] = true;
        return enter_idx;
    }

    fn writeSteps(self: *PatternScope, region: Region) Error!void {
        const ast = self.ast;

        // Seed searches with constant keys so no member can be claimed twice.
        for (self.search_groups) |group| {
            const seed_constant = try self.keyListConstant(self.objectKeys(group.src), region);
            _ = try self.push(.{ .match_claim_seed = .{ .dst = group.reg, .keys = seed_constant } }, region);
        }

        for (self.constraints) |constraint| {
            const mark = self.regMark();
            defer self.regRelease(mark);
            const lowering = constraint.lowering;
            switch (lowering) {
                .unclassified, .unsupported => unreachable,
                else => {},
            }
            const step_region = constraint.region;
            try self.emitNullIfUnbound(constraint.null_before, step_region);
            switch (constraint.kind) {
                .is_type => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const class: MatchTypeClass = switch (c.ty) {
                        .array => .array,
                        .object => .object,
                        .string => .string,
                        else => unreachable,
                    };
                    _ = try self.push(.{ .match_type = .{ .reg = self.placeReg(c.place), .class = class } }, step_region);
                },
                .len_eq => |c| {
                    try self.ensurePlace(c.place, step_region);
                    _ = try self.push(.{ .match_count = .{
                        .reg = self.placeReg(c.place),
                        .n = @intCast(c.len),
                        .mode = .equal,
                    } }, step_region);
                },
                .len_min => |c| {
                    try self.ensurePlace(c.place, step_region);
                    _ = try self.push(.{ .match_count = .{
                        .reg = self.placeReg(c.place),
                        .n = @intCast(c.len),
                        .mode = .at_least,
                    } }, step_region);
                },
                .str_prefix => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const sid = try self.compiler.vm.strings.insert(c.literal);
                    const constant = try self.makeConstantU16(Elem.string(sid), step_region);
                    _ = try self.push(.{ .match_str_end = .{ .reg = self.placeReg(c.place), .from = .front, .literal = constant } }, step_region);
                },
                .str_suffix => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const sid = try self.compiler.vm.strings.insert(c.literal);
                    const constant = try self.makeConstantU16(Elem.string(sid), step_region);
                    _ = try self.push(.{ .match_str_end = .{ .reg = self.placeReg(c.place), .from = .back, .literal = constant } }, step_region);
                },
                .keys_exact => |c| {
                    try self.ensurePlace(c.place, step_region);
                    _ = try self.push(.{ .match_count = .{
                        .reg = self.placeReg(c.place),
                        .n = @intCast(c.count),
                        .mode = .equal,
                    } }, step_region);
                },
                .keys_min => |c| {
                    try self.ensurePlace(c.place, step_region);
                    _ = try self.push(.{ .match_count = .{
                        .reg = self.placeReg(c.place),
                        .n = @intCast(c.count),
                        .mode = .at_least,
                    } }, step_region);
                },
                .has_key => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const sid = try self.compiler.vm.strings.insert(self.compiler.frontend.strings.get(c.sid));
                    const constant = try self.makeConstantU16(Elem.string(sid), step_region);
                    var dst: ?Reg = null;
                    for (self.places, 0..) |def, i| switch (def) {
                        .key => |k| if (k.src == c.place and k.sid == c.sid) {
                            dst = self.placeReg(@intCast(i));
                            self.materialized[i] = true;
                        },
                        else => {},
                    };
                    _ = try self.push(.{ .match_key = .{ .dst = dst orelse try self.newReg(), .src = self.placeReg(c.place), .key = constant } }, step_region);
                },
                .eq_const, .eq_global, .bind, .eq_slot, .in_range => {
                    const place = Ast.constraintPrimaryPlace(constraint.kind).?;
                    try self.ensurePlace(place, step_region);
                    try self.emitLeafStep(constraint.kind, self.placeReg(place), self.bind_mode, step_region);
                },
                // Dependency scheduling guarantees that all expression reads are bound.
                .eval_eq => |c| {
                    try self.ensurePlace(c.place, step_region);
                    try self.compiler.writeGoal(self.module_id, ast, c.expr);
                    _ = try self.push(.{ .match_eval = .{ .reg = self.placeReg(c.place) } }, step_region);
                },
                .negated => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const reg = self.placeReg(c.place);
                    try self.emitNegatedStep(c.count, c.part, reg, step_region);
                },
                .match_template => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const reg = self.placeReg(c.place);
                    switch (lowering.template) {
                        .static => try self.emitTemplateStatic(c.segments.items, reg, step_region),
                        .cursor => |segs| try self.emitTemplateCursor(segs, reg, step_region),
                    }
                },
                .solve_merge => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const reg = self.placeReg(c.place);
                    switch (lowering.merge) {
                        .array_span => |roles| try self.emitArrayMergeSolve(c.parts.items, roles, c.solvable_index, reg, step_region),
                        .object_claim => |roles| try self.emitObjectMergeSolve(
                            c.parts.items,
                            roles,
                            c.solvable_index,
                            reg,
                            self.bind_mode,
                            step_region,
                        ),
                        .eval => try self.emitMergeEvalSolve(c.parts.items, c.solvable_index, reg, step_region),
                        .string_cursor => |segs| try self.emitTemplateCursor(segs, reg, step_region),
                        .number => |step| try self.emitMergeSolve(.{ .number = step }, c.parts.items, reg, false, step_region),
                        .boolean => |step| try self.emitMergeSolve(.{ .boolean = step }, c.parts.items, reg, false, step_region),
                    }
                },
                .search_key => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const src_reg = self.placeReg(c.place);
                    const group = findClaimGroup(self.search_groups, c.place).?;
                    const key_reg = try self.newReg();
                    const value_reg = try self.newReg();

                    // A known key has only one candidate, so a value mismatch fails the arm.
                    switch (lowering.search) {
                        .probe => |key| {
                            switch (key) {
                                .slot => |slot| try self.compiler.emitUnaryOp(.GetLocal, slot, step_region),
                                .global => |name| try self.compiler.emitGlobalValuePush(self.module_id, name, step_region),
                                .expr => |expr| try self.compiler.writeGoal(self.module_id, ast, expr),
                            }
                            try self.emitClaimKey(src_reg, group.reg, key_reg, value_reg, step_region);
                            try self.writeSubPattern(c.value, value_reg, .parent, .bind, step_region);
                            try self.emitClaimAdd(group.reg, key_reg, step_region);
                            continue;
                        },
                        .scan_bind, .scan_match, .scan_any => {},
                    }

                    // A rejected candidate retries from the advanced cursor; accepted keys
                    // join the claim array.
                    const loop = try self.emitClaimScan(src_reg, group.reg, key_reg, value_reg, try self.newReg(), step_region);
                    // Match keys before values so values may read key bindings, unless
                    // the key reads the value's. Rejected candidates' bindings are
                    // overwritten before reuse.
                    if (c.value_first) {
                        try self.writeSubPattern(c.value, value_reg, .{ .retry = loop }, .bind, step_region);
                        try self.writeSubPattern(c.key, key_reg, .{ .retry = loop }, .bind, step_region);
                        try self.emitClaimAdd(group.reg, key_reg, step_region);
                        continue;
                    }
                    switch (lowering.search) {
                        .scan_bind => |slot| _ = try self.push(.{ .match_bind = .{ .slot = slot, .src = key_reg } }, step_region),
                        .scan_match => try self.writeSubPattern(c.key, key_reg, .{ .retry = loop }, .bind, step_region),
                        .scan_any, .probe => {},
                    }
                    try self.writeSubPattern(c.value, value_reg, .{ .retry = loop }, .bind, step_region);
                    try self.emitClaimAdd(group.reg, key_reg, step_region);
                },
                .solve_repeat => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const src_reg = self.placeReg(c.place);
                    switch (lowering.repeat) {
                        .value => |count| {
                            try self.emitEvaluablePartValue(c.pattern, step_region);
                            const count_reg = try self.newReg();
                            _ = try self.push(.{ .match_repeat_eval = .{ .op = .MatchRepeatValue, .src = src_reg, .dst = count_reg } }, step_region);
                            try self.emitRepeatCountSolve(count, c.count_factors.items, c.solvable_index, count_reg, step_region);
                        },
                        .range => |shape| {
                            const rc = shape.limits;
                            const lower_desc = try self.rangeDescriptor(rc.lower, step_region);
                            const upper_desc = try self.rangeDescriptor(rc.upper, step_region);
                            const count_reg = try self.newReg();
                            _ = try self.push(.{ .match_repeat_range = .{
                                .op = .MatchRepeatRange,
                                .src = src_reg,
                                .dst = count_reg,
                                .lower_kind = lower_desc.kind,
                                .lower_arg = lower_desc.arg,
                                .upper_kind = upper_desc.kind,
                                .upper_arg = upper_desc.arg,
                            } }, step_region);
                            try self.emitRepeatCountSolve(shape.count, c.count_factors.items, c.solvable_index, count_reg, step_region);
                        },
                        // The first chunk binds locals; subsequent chunks compare against them.
                        .array => |shape| {
                            _ = try self.push(.{ .match_type = .{ .reg = src_reg, .class = .array } }, step_region);
                            const repeat = try self.emitRepeatInit(src_reg, shape.len, step_region);
                            try self.emitRepeatCountSolve(shape.count, c.count_factors.items, c.solvable_index, repeat.count, step_region);

                            if (!shape.needs_loop) {
                                std.debug.assert(c.empty_unbound.len == 0);
                                continue;
                            }

                            const chunk_reg = try self.newReg();
                            const first_next = try self.push(.{ .match_repeat_next = .{
                                .src = src_reg,
                                .base = repeat.base,
                                .len = shape.len,
                                .chunk_dst = chunk_reg,
                                .target = Ir.unpatched_jump,
                            } }, step_region);
                            try self.writeSubPattern(c.pattern.sub, chunk_reg, .parent, .bind, step_region);

                            const loop_head = self.compiler.ir().nextIndex();
                            const loop_next = try self.push(.{ .match_repeat_next = .{
                                .src = src_reg,
                                .base = repeat.base,
                                .len = shape.len,
                                .chunk_dst = chunk_reg,
                                .target = Ir.unpatched_jump,
                            } }, step_region);
                            try self.writeSubPattern(c.pattern.sub, chunk_reg, .parent, .compare, step_region);
                            try self.compiler.emitJumpBack(.JumpBack, loop_head, step_region);

                            self.compiler.patchJump(first_next);
                            try self.emitUnbind(c.empty_unbound, step_region);
                            self.compiler.patchJump(loop_next);
                        },
                        .object => |shape| {
                            _ = try self.push(.{ .match_type = .{ .reg = src_reg, .class = .object } }, step_region);
                            const repeat = try self.emitRepeatInit(src_reg, shape.len, step_region);
                            try self.emitRepeatCountSolve(shape.count, c.count_factors.items, c.solvable_index, repeat.count, step_region);
                        },
                        // Claim disjoint member groups. The first group binds locals; subsequent
                        // groups compare against them.
                        .object_search => |shape| {
                            _ = try self.push(.{ .match_type = .{ .reg = src_reg, .class = .object } }, step_region);
                            const repeat = try self.emitRepeatInit(src_reg, shape.pair_len, step_region);
                            try self.emitRepeatCountSolve(shape.count, c.count_factors.items, c.solvable_index, repeat.count, step_region);

                            const empty_seed = try self.keyListConstant(&.{}, step_region);
                            const claim_regs = try self.newClaimRegs(try self.newReg());
                            _ = try self.push(.{ .match_claim_seed = .{ .dst = claim_regs.claim, .keys = empty_seed } }, step_region);

                            const target_reg = try self.newReg();
                            try self.emitMemberCount(src_reg, target_reg, step_region);

                            try self.emitObjectGroupLoop(c.pattern.sub, src_reg, claim_regs, target_reg, .bind, c.empty_unbound, step_region);
                        },
                        .chunk => {
                            try self.writeRepeatCountProduct(c.count_factors.items, null, step_region);
                            const chunk_reg = try self.newReg();
                            _ = try self.push(.{ .match_repeat_eval = .{ .op = .MatchRepeatChunk, .src = src_reg, .dst = chunk_reg } }, step_region);
                            std.debug.assert(c.pattern == .bind or c.pattern == .placeholder);
                            try self.emitLeftoverPart(c.pattern, chunk_reg, step_region);
                        },
                        .identity => {
                            switch (c.count_factors.items[0]) {
                                .bind => |ls| {
                                    try self.compiler.writeConstant(self.module_id, Elem.numberFloat(1), step_region);
                                    try self.compiler.emitUnaryOp(.SetLocal, ls.slot, step_region);
                                },
                                .placeholder => {},
                                else => unreachable,
                            }
                            std.debug.assert(c.pattern == .bind or c.pattern == .placeholder);
                            try self.emitLeftoverPart(c.pattern, src_reg, step_region);
                        },
                    }
                },
                // Exact repeats derive their count from unclaimed members; repeats followed
                // by a rest use a known count and leave the remaining members to the rest.
                .claim_members => |c| {
                    try self.ensurePlace(c.place, step_region);
                    const src_reg = self.placeReg(c.place);
                    const chunk_set_id = c.pattern.sub;
                    const shape = lowering.claim;
                    const pair_len = shape.pair_len;
                    const seed_keys = self.objectKeys(c.place);

                    if (shape.count) |count| {
                        const count_reg = try self.newReg();
                        _ = try self.push(.{ .match_claim_count = .{
                            .src = src_reg,
                            .pair_len = pair_len,
                            .seed = @intCast(seed_keys.len),
                            .count_dst = count_reg,
                        } }, step_region);
                        try self.emitRepeatCountSolve(count, c.count_factors.items, c.solvable_index, count_reg, step_region);
                        if (shape.all_placeholder) continue;
                    }
                    const group_claim = findClaimGroup(self.claim_groups, c.place).?.reg;
                    if (shape.count != null) {
                        const seed_constant = try self.keyListConstant(seed_keys, step_region);
                        const claim_regs = try self.newClaimRegs(group_claim);
                        _ = try self.push(.{ .match_claim_seed = .{ .dst = claim_regs.claim, .keys = seed_constant } }, step_region);
                        const target_reg = try self.newReg();
                        try self.emitMemberCount(src_reg, target_reg, step_region);
                        try self.emitObjectGroupLoop(chunk_set_id, src_reg, claim_regs, target_reg, .bind, c.empty_unbound, step_region);
                    } else {
                        const seed_constant = try self.keyListConstant(seed_keys, step_region);
                        const claim_regs = try self.newClaimRegs(group_claim);
                        _ = try self.push(.{ .match_claim_seed = .{ .dst = claim_regs.claim, .keys = seed_constant } }, step_region);
                        try self.writeRepeatCountProduct(c.count_factors.items, null, step_region);
                        const target_reg = try self.newReg();
                        _ = try self.push(.{ .match_count_load = .{
                            .dst = target_reg,
                            .pair_len = pair_len,
                            .claim = claim_regs.claim,
                        } }, step_region);
                        try self.emitObjectGroupLoop(chunk_set_id, src_reg, claim_regs, target_reg, .bind, c.empty_unbound, step_region);
                    }
                },
                else => unreachable,
            }
        }
        try self.emitNullIfUnbound(self.null_after, region);
    }

    fn emitNullIfUnbound(self: *PatternScope, slots: []const u8, region: Region) Error!void {
        for (slots) |slot| {
            _ = try self.push(.{ .byte = .{ .op = .MatchNullIfUnbound, .byte = slot } }, region);
        }
    }

    // A repeat that matched no chunk leaves its chunk's locals unbound. The
    // slots may hold values from an earlier iteration or a failed alternative.
    fn emitUnbind(self: *PatternScope, slots: []const u8, region: Region) Error!void {
        for (slots) |slot| {
            try self.compiler.emitOp(.PushUnderscoreVar, region);
            try self.compiler.emitUnaryOp(.SetLocal, slot, region);
        }
    }

    // Reclaim the scope's registers so finished patterns hold no handles.
    fn emitRelease(self: *PatternScope, region: Region) Error!void {
        _ = try self.compiler.ir().push(self.compiler.vm.allocator, .{ .match_release = .{
            .start = self.regAt(0),
            .count = self.width,
        } }, region);
    }

    // Close the window and patch its width and shared failure target. A root
    // mismatch yields failure; a nested mismatch retries or cascades to its parent.
    fn close(self: *PatternScope, scrutinee: StepScrutinee, enter_idx: Ir.Index, region: Region) Error!void {
        const compiler = self.compiler;
        compiler.ir().patchWindowWidth(enter_idx, self.width);
        const registers = compiler.matchRegisters();
        registers.open_scopes -= 1;
        registers.count = @max(registers.count, self.base + self.width);
        if (!self.fallible) {
            // Even an infallible window needs an in-bounds failure target.
            compiler.patchJump(enter_idx);
            try self.emitRelease(region);
            return;
        }
        const okJump = try compiler.emitJump(.Jump, region);
        compiler.patchJump(enter_idx);
        switch (scrutinee) {
            .input => {
                try compiler.emitOp(.MatchFail, region);
                compiler.patchJump(okJump);
                try self.emitRelease(region);
            },
            .sub => |s| {
                try self.emitRelease(region);
                switch (s.on_fail) {
                    .retry => |target| try compiler.emitJumpBack(.JumpBack, target, region),
                    .parent => _ = try self.parent.?.push(.{ .none = .MatchRefail }, region),
                }
                compiler.patchJump(okJump);
                try self.emitRelease(region);
            },
        }
    }

    const RepeatInit = struct { count: Reg, base: Reg };

    // Derive a container repeat's chunk count into a new count register and
    // prime a new loop base register.
    fn emitRepeatInit(self: *PatternScope, src_reg: Reg, len: u8, region: Region) Error!RepeatInit {
        const regs = RepeatInit{ .count = try self.newReg(), .base = try self.newReg() };
        _ = try self.push(.{ .match_repeat_init = .{
            .src = src_reg,
            .len = len,
            .count_dst = regs.count,
            .base = regs.base,
        } }, region);
        return regs;
    }

    // Derive an object's member count using a unit-sized claim group with no seed.
    fn emitMemberCount(self: *PatternScope, src_reg: Reg, dst: Reg, region: Region) Error!void {
        _ = try self.push(.{ .match_claim_count = .{
            .src = src_reg,
            .pair_len = 1,
            .seed = 0,
            .count_dst = dst,
        } }, region);
    }

    // Probe src for the popped known key into key_dst/val_dst; fails when
    // the member is absent or already claimed.
    fn emitClaimKey(self: *PatternScope, src: Reg, claim: Reg, key_dst: Reg, val_dst: Reg, region: Region) Error!void {
        _ = try self.push(.{ .match_claim_key = .{
            .key_dst = key_dst,
            .val_dst = val_dst,
            .src = src,
            .claim = claim,
        } }, region);
    }

    // Reset the cursor and scan src for the next unclaimed member into
    // key_dst/val_dst. Returns the scan op's index, the retry target for a
    // rejected candidate.
    fn emitClaimScan(self: *PatternScope, src: Reg, claim: Reg, key_dst: Reg, val_dst: Reg, cursor: Reg, region: Region) Error!Ir.Index {
        _ = try self.push(.{ .match_iter_init = .{ .cursor = cursor } }, region);
        const loop = self.compiler.ir().nextIndex();
        _ = try self.push(.{ .match_claim_scan = .{
            .key_dst = key_dst,
            .val_dst = val_dst,
            .src = src,
            .cursor = cursor,
            .claim = claim,
        } }, region);
        return loop;
    }

    fn emitClaimAdd(self: *PatternScope, claim: Reg, key: Reg, region: Region) Error!void {
        _ = try self.push(.{ .match_claim_add = .{ .claim = claim, .key = key } }, region);
    }

    // Match and claim one disjoint group of object members. Fresh keys scan and
    // retry rejected values; rebound keys probe directly and fail if already claimed.
    fn emitObjectRepeatGroup(
        self: *PatternScope,
        chunk_set_id: Ast.SetId,
        src_reg: Reg,
        regs: ClaimRegs,
        bind_mode: BindMode,
        region: Region,
    ) Error!void {
        const chunk_set = &self.ast.constraint_sets.items[chunk_set_id];
        for (chunk_set.constraints.items) |constraint| switch (constraint.kind) {
            .has_key => |c| {
                const key_sid = try self.compiler.vm.strings.insert(self.compiler.frontend.strings.get(c.sid));
                try self.compiler.writeConstant(self.module_id, Elem.string(key_sid), region);
                try self.emitClaimKey(src_reg, regs.claim, regs.key, regs.val, region);
                try self.emitObjectRepeatConstValue(chunk_set_id, c.sid, regs.val, bind_mode, region);
                try self.emitClaimAdd(regs.claim, regs.key, region);
            },
            .search_key => |c| {
                const value_set = &self.ast.constraint_sets.items[c.value];
                const key_bind: ?u8 = switch (constraint.lowering.search) {
                    .scan_bind => |slot| slot,
                    .scan_any => null,
                    .probe, .scan_match => unreachable,
                };

                if (bind_mode == .compare and key_bind != null) {
                    try self.compiler.emitUnaryOp(.GetLocal, key_bind.?, region);
                    try self.emitClaimKey(src_reg, regs.claim, regs.key, regs.val, region);
                    if (value_set.constraints.items.len > 0) {
                        try self.writeSubPattern(c.value, regs.val, .parent, bind_mode, region);
                    }
                } else {
                    const loop = try self.emitClaimScan(src_reg, regs.claim, regs.key, regs.val, regs.cursor, region);
                    if (bind_mode == .bind and key_bind != null) {
                        _ = try self.push(.{ .match_bind = .{ .slot = key_bind.?, .src = regs.key } }, region);
                    }
                    if (value_set.constraints.items.len > 0) {
                        try self.writeSubPattern(c.value, regs.val, .{ .retry = loop }, bind_mode, region);
                    }
                }
                try self.emitClaimAdd(regs.claim, regs.key, region);
            },
            .is_type, .keys_exact => {},
            else => {},
        };
    }

    // Match a constant-key pair's leaf constraints against its claimed member.
    // Structural values are rejected during lowering.
    fn emitObjectRepeatConstValue(
        self: *PatternScope,
        chunk_set_id: Ast.SetId,
        key_sid: FrontendStrings.Id,
        val_dst: Reg,
        bind_mode: BindMode,
        region: Region,
    ) Error!void {
        const chunk_set = &self.ast.constraint_sets.items[chunk_set_id];
        var value_place: ?Ast.PlaceId = null;
        for (chunk_set.places.items, 0..) |def, i| switch (def) {
            .key => |k| if (k.src == 0 and k.sid == key_sid) {
                value_place = @intCast(i);
            },
            else => {},
        };
        const vp = value_place orelse return;
        for (chunk_set.constraints.items) |constraint| {
            const place = Ast.constraintPrimaryPlace(constraint.kind) orelse continue;
            if (place != vp) continue;
            try self.emitLeafStep(constraint.kind, val_dst, bind_mode, region);
        }
    }

    fn findClaimGroup(groups: []const ClaimGroup, src: Ast.PlaceId) ?ClaimGroup {
        for (groups) |group| {
            if (group.src == src) return group;
        }
        return null;
    }

    // The const keys the scope's has_key constraints name on an object
    // place.
    fn objectKeys(self: *PatternScope, place: Ast.PlaceId) []const FrontendStrings.Id {
        return Ast.ObjectKeys.of(self.object_keys, place);
    }

    // A key list as an array constant: MatchClaimSeed starts a claim array
    // from it and MatchObjectRest subtracts it.
    fn keyListConstant(self: *PatternScope, key_sids: []const FrontendStrings.Id, region: Region) Error!u16 {
        const vm = self.compiler.vm;
        const keys = try Elem.DynElem.Array.create(vm, key_sids.len);
        try vm.pushTempDyn(&keys.dyn);
        for (key_sids) |key_sid| {
            const sid = try vm.strings.insert(self.compiler.frontend.strings.get(key_sid));
            keys.elems.appendAssumeCapacity(Elem.string(sid));
        }
        const constant = try self.makeConstantU16(keys.dyn.elem(), region);
        vm.dropTempDyn();
        return constant;
    }

    // Test a derived repeat count against a placeholder, binding, value, or
    // single-place constraint set.
    fn emitRepeatCountSteps(
        self: *PatternScope,
        count: Ast.Part,
        reg: Reg,
        region: Region,
    ) Error!void {
        switch (count) {
            .placeholder, .bind, .read => try self.emitLeftoverPart(count, reg, region),
            .expr => |id| try self.emitEqConstStep(id, reg, region),
            .sub => |set_id| {
                const set = &self.ast.constraint_sets.items[set_id];
                for (set.constraints.items) |constraint| {
                    std.debug.assert(constraint.kind != .eq_global);
                    try self.emitLeafStep(constraint.kind, reg, .bind, region);
                }
            },
            .local, .global => unreachable,
        }
    }

    // A leaf test of the value in reg: constant, bound-local, or global
    // equality, a range, or a bind (a bound-local comparison in compare
    // mode).
    fn emitLeafStep(
        self: *PatternScope,
        kind: Ast.Constraint.Kind,
        reg: Reg,
        bind_mode: BindMode,
        region: Region,
    ) Error!void {
        switch (kind) {
            .bind => |c| switch (bind_mode) {
                .bind => _ = try self.push(.{ .match_bind = .{
                    .op = if (c.maybe_bound) .MatchBindOrCmp else .MatchBind,
                    .slot = c.slot,
                    .src = reg,
                } }, region),
                .compare => _ = try self.push(.{ .match_cmp = .{
                    .reg = reg,
                    .kind = .slot,
                    .arg = c.slot,
                } }, region),
            },
            .eq_slot => |c| _ = try self.push(.{ .match_cmp = .{
                .reg = reg,
                .kind = .slot,
                .arg = c.slot,
            } }, region),
            .eq_const => |c| try self.emitEqConstStep(c.value, reg, region),
            .eq_global => |c| try self.emitEqGlobalStep(c.name, reg, region),
            .in_range => |c| try self.emitInRangeStep(reg, c.lower, c.upper, region),
            else => unreachable,
        }
    }

    // Compare constant globals directly; invoke zero-arity function globals per match
    // and compare their result.
    fn emitEqGlobalStep(self: *PatternScope, name: Frontend.PathTable.Id, reg: Reg, region: Region) Error!void {
        const compiler = self.compiler;
        const global = compiler.resolveGlobal(self.module_id, name) orelse {
            try compiler.printError(self.module_id, region, "undefined variable '{s}'", .{compiler.frontend.pathString(name)});
            return Error.UndefinedVariable;
        };
        if (global.isDynType(.Function)) {
            try compiler.requireZeroArity(self.module_id, global.asDyn().asFunction(), region);
            try compiler.writeCallFunctionConstant(self.module_id, global, region);
            _ = try self.push(.{ .match_eval = .{ .reg = reg } }, region);
            return;
        }
        const constant = try self.makeConstantU16(global, region);
        _ = try self.push(.{ .match_cmp = .{
            .reg = reg,
            .kind = .constant,
            .arg = constant,
        } }, region);
    }

    fn emitEqConstStep(
        self: *PatternScope,
        id: Ast.NodeId,
        reg: Reg,
        region: Region,
    ) Error!void {
        const elem = try self.goalPatternConstElem(id);
        const constant = try self.makeConstantU16(elem, region);
        _ = try self.push(.{ .match_cmp = .{
            .reg = reg,
            .kind = .constant,
            .arg = constant,
        } }, region);
    }

    // Solve a repeat count by dividing out evaluable factors, then bind or test
    // the residual. With no unbound factor, compare the count with the product.
    fn emitRepeatCountSolve(
        self: *PatternScope,
        count: Ast.RepeatCountLowering,
        factors: []const Ast.Part,
        solvable_index: ?u32,
        reg: Reg,
        region: Region,
    ) Error!void {
        const range = switch (count) {
            .single => return self.emitRepeatCountSteps(factors[0], reg, region),
            .product => |range| range,
        };
        // A range factor is solved after the scalar factors divide out:
        // greedy r · U = residual for a trailing unbound U, else a
        // bound-check on the residual.
        if (range) |r| {
            try self.emitRepeatScalarDivide(factors, r.index, solvable_index, reg, region);
            const rc = r.limits;
            if (solvable_index) |s| {
                const lower_desc = try self.rangeDescriptor(rc.lower, region);
                const upper_desc = try self.rangeDescriptor(rc.upper, region);
                _ = try self.push(.{ .match_repeat_range = .{
                    .op = .MatchRepeatRangeDivide,
                    .src = reg,
                    .dst = reg,
                    .lower_kind = lower_desc.kind,
                    .lower_arg = lower_desc.arg,
                    .upper_kind = upper_desc.kind,
                    .upper_arg = upper_desc.arg,
                } }, region);
                std.debug.assert(factors[s] == .bind or factors[s] == .placeholder);
                try self.emitLeftoverPart(factors[s], reg, region);
            } else {
                try self.emitInRangeStep(reg, rc.lower, rc.upper, region);
            }
            return;
        }
        if (solvable_index) |s| {
            try self.writeRepeatCountProduct(factors, s, region);
            _ = try self.push(.{ .match_residual_eval = .{ .op = .MatchDivideEval, .dst = reg, .src = reg } }, region);
            std.debug.assert(factors[s] == .bind or factors[s] == .placeholder);
            try self.emitLeftoverPart(factors[s], reg, region);
        } else {
            try self.writeRepeatCountProduct(factors, null, region);
            _ = try self.push(.{ .match_eval = .{ .reg = reg } }, region);
        }
    }

    // Divide the count register by the product of the scalar factors,
    // skipping the range factor and the unbound solvable. Emits nothing
    // when there are no scalar factors.
    fn emitRepeatScalarDivide(
        self: *PatternScope,
        factors: []const Ast.Part,
        range_idx: usize,
        solvable_index: ?u32,
        reg: Reg,
        region: Region,
    ) Error!void {
        var pushed = false;
        for (factors, 0..) |factor, i| {
            if (i == range_idx) continue;
            if (solvable_index) |s| if (i == s) continue;
            try self.emitEvaluablePartValue(factor, region);
            if (pushed) try self.compiler.emitOp(.RepeatValue, region);
            pushed = true;
        }
        if (pushed) {
            _ = try self.push(.{ .match_residual_eval = .{ .op = .MatchDivideEval, .dst = reg, .src = reg } }, region);
        }
    }

    // Push the product of evaluable count factors, skipping the unbound factor.
    fn writeRepeatCountProduct(
        self: *PatternScope,
        factors: []const Ast.Part,
        skip_index: ?u32,
        region: Region,
    ) Error!void {
        var first = true;
        for (factors, 0..) |factor, i| {
            if (skip_index) |s| if (i == s) continue;
            try self.emitEvaluablePartValue(factor, region);
            if (!first) try self.compiler.emitOp(.RepeatValue, region);
            first = false;
        }
    }

    // Compute a number or boolean merge residual, then bind or compare its leftover.
    // A proven numeric source permits the zero-sum identity shortcut.
    fn emitMergeSolve(
        self: *PatternScope,
        merge_step: Ast.MergeStep,
        parts: []const Ast.Part,
        src_reg: Reg,
        src_is_number: bool,
        region: Region,
    ) Error!void {
        const step = switch (merge_step) {
            .number => |step| step,
            .boolean => |step| return self.emitBoolMergeSolve(step, src_reg, region),
        };
        if (step.terms.len > 0) {
            try self.emitNumMergeRuntime(parts, step, src_reg, region);
            return;
        }
        var sum: f64 = 0;
        for (parts, 0..) |part, i| {
            if (i == step.part_index) continue;
            const elem = try self.goalPatternConstElem(part.expr);
            sum += elem.asFloat();
        }
        // Preserve NumberString text for the numeric identity case, avoiding a
        // float round-trip. Structural leftovers still need the number type check.
        if (src_is_number and sum == 0 and !step.negate and step.leftover != .sub) {
            try self.emitNumMergeLeftover(step, src_reg, region);
            return;
        }
        const constant = try self.makeConstantU16(Elem.numberFloat(sum), region);
        const residual = try self.newReg();
        _ = try self.push(.{ .match_merge_num = .{
            .dst = residual,
            .src = src_reg,
            .constant = constant,
            .negate = step.negate,
        } }, region);
        try self.emitNumMergeLeftover(step, residual, region);
    }

    fn emitBoolMergeSolve(
        self: *PatternScope,
        step: Ast.BoolMergeStep,
        src_reg: Reg,
        region: Region,
    ) Error!void {
        const constant = try self.makeConstantU16(Elem.boolean(step.static_true), region);
        const residual = try self.newReg();
        _ = try self.push(.{ .match_merge_bool = .{ .dst = residual, .src = src_reg, .static = constant } }, region);
        switch (step.leftover) {
            .bind => |slot| _ = try self.push(.{ .match_bind = .{ .slot = slot, .src = residual } }, region),
            // A static-true claim already forced the scrutinee true and
            // leaves the read unconstrained (`true OR L` holds for any
            // L); only a static-false claim verifies L equals the
            // residual scrutinee.
            .read => |slot| if (!step.static_true) {
                _ = try self.push(.{ .match_cmp = .{
                    .reg = residual,
                    .kind = .slot,
                    .arg = slot,
                } }, region);
            },
            .placeholder => {},
        }
    }

    // Subtract the constant parts from a numeric scrutinee, then subtract each term
    // whose sign matches the leftover's and add the others. Match the leftover
    // against the residual.
    fn emitNumMergeRuntime(
        self: *PatternScope,
        parts: []const Ast.Part,
        step: Ast.NumMergeStep,
        src_reg: Reg,
        region: Region,
    ) Error!void {
        var const_sum: f64 = 0;
        for (parts, 0..) |part, i| {
            if (i == step.part_index) continue;
            switch (part) {
                .expr => |id| if (self.ast.constNumberNode(id)) {
                    const elem = try self.goalPatternConstElem(id);
                    const_sum += elem.asFloat();
                },
                else => {},
            }
        }
        const constant = try self.makeConstantU16(Elem.numberFloat(const_sum), region);
        const residual = try self.newReg();
        _ = try self.push(.{ .match_merge_num = .{
            .dst = residual,
            .src = src_reg,
            .constant = constant,
            .negate = step.negate,
        } }, region);
        for (step.terms) |term| {
            try self.emitEvaluablePartValue(term.part, region);
            _ = try self.push(.{ .match_residual_eval = .{
                .op = if (term.negate == step.negate) .MatchSubtractEval else .MatchAddEval,
                .dst = residual,
                .src = residual,
            } }, region);
        }
        try self.emitNumMergeLeftover(step, residual, region);
    }

    // Bind, compare, ignore, or structurally match a numeric merge residual.
    fn emitNumMergeLeftover(
        self: *PatternScope,
        step: Ast.NumMergeStep,
        reg: Reg,
        region: Region,
    ) Error!void {
        switch (step.leftover) {
            .bind => |slot| _ = try self.push(.{ .match_bind = .{ .slot = slot, .src = reg } }, region),
            .read => |slot| _ = try self.push(.{ .match_cmp = .{
                .reg = reg,
                .kind = .slot,
                .arg = slot,
            } }, region),
            .placeholder => {},
            .sub => |set_id| try self.writeSubPattern(set_id, reg, .parent, .bind, region),
        }
    }

    // Evaluate known merge parts and strip their prefix and suffix from the
    // scrutinee, leaving the residual for the solvable part. With no solvable part,
    // compare the fully evaluated merge against the scrutinee.
    fn emitMergeEvalSolve(
        self: *PatternScope,
        parts: []const Ast.Part,
        solvable_index: ?u32,
        src_reg: Reg,
        region: Region,
    ) Error!void {
        const si = solvable_index orelse {
            try self.emitMergedPartValues(parts, region);
            _ = try self.push(.{ .match_eval = .{ .reg = src_reg } }, region);
            return;
        };
        // Use the scrutinee until the first strip initializes the residual.
        const residual = try self.newReg();
        var residual_src = src_reg;
        if (si > 0) {
            try self.emitMergedPartValues(parts[0..si], region);
            _ = try self.push(.{ .match_merge_eval = .{ .dst = residual, .src = residual_src, .from = .front } }, region);
            residual_src = residual;
        }
        if (si < parts.len - 1) {
            try self.emitMergedPartValues(parts[si + 1 ..], region);
            _ = try self.push(.{ .match_merge_eval = .{ .dst = residual, .src = residual_src, .from = .back } }, region);
            residual_src = residual;
        }
        try self.emitLeftoverPart(parts[si], residual_src, region);
    }

    // Bind, compare, or discard the residual of a merge or repeat.
    fn emitLeftoverPart(
        self: *PatternScope,
        part: Ast.Part,
        src_reg: Reg,
        region: Region,
    ) Error!void {
        switch (part) {
            .bind => |ls| _ = try self.push(.{ .match_bind = .{ .slot = ls.slot, .src = src_reg } }, region),
            .read => |ls| _ = try self.push(.{ .match_cmp = .{
                .reg = src_reg,
                .kind = .slot,
                .arg = ls.slot,
            } }, region),
            .placeholder => {},
            else => unreachable,
        }
    }

    // Merge a non-empty slice of evaluable parts onto the value stack.
    fn emitMergedPartValues(
        self: *PatternScope,
        parts: []const Ast.Part,
        region: Region,
    ) Error!void {
        for (parts, 0..) |part, i| {
            try self.emitEvaluablePartValue(part, region);
            if (i > 0) try self.compiler.emitOp(.Merge, region);
        }
    }

    // A claim array and the key, value, and cursor registers its member
    // groups probe and scan with, shared across the groups' pairs.
    const ClaimRegs = struct { claim: Reg, key: Reg, val: Reg, cursor: Reg };

    fn newClaimRegs(self: *PatternScope, claim: Reg) Error!ClaimRegs {
        return .{ .claim = claim, .key = try self.newReg(), .val = try self.newReg(), .cursor = try self.newReg() };
    }

    // Claim groups up to target_reg. The first group uses first_mode; subsequent
    // groups compare against existing bindings. An already-reached target skips
    // all groups and, in bind mode, leaves the chunk's locals unbound.
    fn emitObjectGroupLoop(
        self: *PatternScope,
        chunk_set_id: Ast.SetId,
        src_reg: Reg,
        regs: ClaimRegs,
        target_reg: Reg,
        first_mode: BindMode,
        empty_unbound: []const u8,
        region: Region,
    ) Error!void {
        const done: Ir.Operand = .{ .match_claim_done = .{ .claim = regs.claim, .src = target_reg, .target = Ir.unpatched_jump } };
        const guard = try self.push(done, region);
        try self.emitObjectRepeatGroup(chunk_set_id, src_reg, regs, first_mode, region);
        const loop_head = self.compiler.ir().nextIndex();
        const loop_done = try self.push(done, region);
        try self.emitObjectRepeatGroup(chunk_set_id, src_reg, regs, .compare, region);
        try self.compiler.emitJumpBack(.JumpBack, loop_head, region);
        self.compiler.patchJump(guard);
        if (first_mode == .bind) try self.emitUnbind(empty_unbound, region);
        self.compiler.patchJump(loop_done);
    }

    // Claim each object-merge part exclusively, then bind the unclaimed rest or
    // require complete coverage. Overlapping keys fail instead of merging values.
    fn emitObjectMergeSolve(
        self: *PatternScope,
        parts: []const Ast.Part,
        roles: []const Ast.ObjectMergePart,
        solvable_index: ?u32,
        src_reg: Reg,
        bind_mode: BindMode,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_type = .{ .reg = src_reg, .class = .object } }, region);
        const empty_seed = try self.keyListConstant(&.{}, region);
        const regs = try self.newClaimRegs(try self.newReg());
        _ = try self.push(.{ .match_claim_seed = .{ .dst = regs.claim, .keys = empty_seed } }, region);

        for (parts, roles) |part, role| {
            switch (role) {
                .repeat => |r| {
                    try self.writeRepeatCountProduct(r.count_factors, null, region);
                    const target_reg = try self.newReg();
                    _ = try self.push(.{ .match_count_load = .{
                        .dst = target_reg,
                        .pair_len = r.pair_len,
                        .claim = regs.claim,
                    } }, region);
                    try self.emitObjectGroupLoop(r.chunk, src_reg, regs, target_reg, bind_mode, r.empty_unbound, region);
                },
                .group => try self.emitObjectRepeatGroup(part.sub, src_reg, regs, bind_mode, region),
                .value => {
                    try self.emitEvaluablePartValue(part, region);
                    _ = try self.push(.{ .match_claim_object = .{ .claim = regs.claim, .src = src_reg } }, region);
                },
                .solvable => {},
            }
        }

        if (solvable_index) |si| {
            switch (parts[si]) {
                .bind => |ls| {
                    const rest = try self.newReg();
                    _ = try self.push(.{ .match_claim_rest = .{
                        .dst = rest,
                        .src = src_reg,
                        .claim = regs.claim,
                    } }, region);
                    switch (bind_mode) {
                        .bind => _ = try self.push(.{ .match_bind = .{ .slot = ls.slot, .src = rest } }, region),
                        .compare => _ = try self.push(.{ .match_cmp = .{
                            .reg = rest,
                            .kind = .slot,
                            .arg = ls.slot,
                        } }, region),
                    }
                },
                .placeholder => {},
                else => unreachable,
            }
        } else {
            // Distinct claimed keys give exact coverage when their count reaches
            // the member count.
            const target_reg = try self.newReg();
            try self.emitMemberCount(src_reg, target_reg, region);
            const done = try self.push(.{ .match_claim_done = .{
                .claim = regs.claim,
                .src = target_reg,
                .target = Ir.unpatched_jump,
            } }, region);
            _ = try self.push(.{ .none = .MatchRefail }, region);
            self.compiler.patchJump(done);
        }
    }

    // The front and end cursors of an array merge or cursor template. A
    // segment chomps from one and is bounded by the other.
    const SpanCursors = struct {
        front: Reg,
        end: Reg,

        fn chomping(self: SpanCursors, from: MatchEnd) Reg {
            return if (from == .back) self.end else self.front;
        }

        fn opposite(self: SpanCursors, from: MatchEnd) Reg {
            return if (from == .back) self.front else self.end;
        }
    };

    fn spanInit(self: *PatternScope, src: Reg, region: Region) Error!SpanCursors {
        const cursors = SpanCursors{ .front = try self.newReg(), .end = try self.newReg() };
        _ = try self.push(.{ .match_span_init = .{
            .src = src,
            .front = cursors.front,
            .end = cursors.end,
        } }, region);
        return cursors;
    }

    // The span between the cursors, into a new register.
    fn spanRest(self: *PatternScope, cursors: SpanCursors, src: Reg, region: Region) Error!Reg {
        const rest = try self.newReg();
        _ = try self.push(.{ .match_span_rest = .{
            .dst = rest,
            .src = src,
            .front = cursors.front,
            .end = cursors.end,
        } }, region);
        return rest;
    }

    // Match array parts from both ends, leaving the span between the cursors for
    // the solvable part. With no solvable part, require complete coverage.
    fn emitArrayMergeSolve(
        self: *PatternScope,
        parts: []const Ast.Part,
        roles: []const Ast.ArrayMergePart,
        solvable_index: ?u32,
        reg: Reg,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_type = .{ .reg = reg, .class = .array } }, region);
        const cursors = try self.spanInit(reg, region);

        const before_end = solvable_index orelse parts.len;
        for (parts[0..before_end], roles[0..before_end]) |part, role| {
            try self.emitArrayMergeSegment(part, role, reg, cursors, .front, region);
        }

        if (solvable_index) |si| {
            var i = parts.len;
            while (i > si + 1) {
                i -= 1;
                try self.emitArrayMergeSegment(parts[i], roles[i], reg, cursors, .back, region);
            }
            switch (parts[si]) {
                .bind => |ls| {
                    const rest = try self.spanRest(cursors, reg, region);
                    _ = try self.push(.{ .match_bind = .{ .slot = ls.slot, .src = rest } }, region);
                },
                .placeholder => {},
                else => unreachable,
            }
        } else {
            _ = try self.push(.{ .match_cmp = .{
                .reg = cursors.front,
                .kind = .reg,
                .arg = @intFromEnum(cursors.end),
            } }, region);
        }
    }

    // Match a non-solvable array part at the selected cursor, bounded by the opposite
    // cursor. Structural chunks are sliced and matched in a child window.
    fn emitArrayMergeSegment(
        self: *PatternScope,
        part: Ast.Part,
        role: Ast.ArrayMergePart,
        reg: Reg,
        cursors: SpanCursors,
        from: MatchEnd,
        region: Region,
    ) Error!void {
        switch (role) {
            .chunk => |len| {
                if (len == 0) return;
                const chunk = try self.newReg();
                _ = try self.push(.{ .match_span_chunk = .{
                    .dst = chunk,
                    .src = reg,
                    .cursor = cursors.chomping(from),
                    .opp = cursors.opposite(from),
                    .from = from,
                    .len = len,
                } }, region);
                try self.writeSubPattern(part.sub, chunk, .parent, .bind, region);
            },
            .value => {
                try self.emitEvaluablePartValue(part, region);
                _ = try self.push(.{ .match_span_val = .{
                    .src = reg,
                    .cursor = cursors.chomping(from),
                    .opp = cursors.opposite(from),
                    .from = from,
                } }, region);
            },
            .solvable => unreachable,
        }
    }

    // Emit literal prefix/suffix checks and a slice for one bind or placeholder.
    // Literal lengths must fit in a byte.
    fn emitTemplateStatic(
        self: *PatternScope,
        segments: []const Ast.Segment,
        reg: Reg,
        region: Region,
    ) Error!void {
        const allocator = self.compiler.vm.allocator;
        var prefix = ArrayList(u8).empty;
        defer prefix.deinit(allocator);
        var suffix = ArrayList(u8).empty;
        defer suffix.deinit(allocator);
        var special: ?Ast.Part = null;
        for (segments) |segment| switch (segment) {
            .literal => |s| if (special == null)
                try prefix.appendSlice(allocator, s)
            else
                try suffix.appendSlice(allocator, s),
            .part => |part| special = part,
        };

        _ = try self.push(.{ .match_type = .{ .reg = reg, .class = .string } }, region);
        _ = try self.push(.{ .match_count = .{
            .reg = reg,
            .n = @intCast(prefix.items.len + suffix.items.len),
            .mode = .at_least,
        } }, region);
        if (prefix.items.len > 0) {
            const sid = try self.compiler.vm.strings.insert(prefix.items);
            const constant = try self.makeConstantU16(Elem.string(sid), region);
            _ = try self.push(.{ .match_str_end = .{ .reg = reg, .from = .front, .literal = constant } }, region);
        }
        if (suffix.items.len > 0) {
            const sid = try self.compiler.vm.strings.insert(suffix.items);
            const constant = try self.makeConstantU16(Elem.string(sid), region);
            _ = try self.push(.{ .match_str_end = .{ .reg = reg, .from = .back, .literal = constant } }, region);
        }
        if (special.? == .bind) {
            const middle = try self.newReg();
            _ = try self.push(.{ .match_slice = .{
                .dst = middle,
                .src = reg,
                .front = @intCast(prefix.items.len),
                .back = @intCast(suffix.items.len),
            } }, region);
            _ = try self.push(.{ .match_bind = .{ .slot = special.?.bind.slot, .src = middle } }, region);
        }
    }

    const CompiledTemplateSegment = union(enum) {
        lit: u16,
        value: Ast.Part,
        char_range: Ast.RangeLimits,
        solvable: Ast.TemplateSolvable,
    };

    // Normalize template or string-merge segments, folding adjacent literals, then
    // match them with front/end cursors.
    fn emitTemplateCursor(
        self: *PatternScope,
        segs: []const Ast.TemplateSeg,
        reg: Reg,
        region: Region,
    ) Error!void {
        const allocator = self.compiler.vm.allocator;

        _ = try self.push(.{ .match_type = .{ .reg = reg, .class = .string } }, region);

        var compiled_segments = ArrayList(CompiledTemplateSegment).empty;
        defer compiled_segments.deinit(allocator);
        var lit = ArrayList(u8).empty;
        defer lit.deinit(allocator);
        var solvable_index: ?usize = null;

        for (segs) |seg| switch (seg) {
            .literal => |s| try lit.appendSlice(allocator, s),
            .constant => |id| {
                const elem = try self.goalPatternConstElem(id);
                const str = try elem.toString(self.compiler.vm);
                const bytes = (try str.stringBytes(self.compiler.vm)).?;
                try lit.appendSlice(allocator, bytes);
            },
            .value => |part| {
                try self.flushTemplateLit(&compiled_segments, &lit, region);
                try compiled_segments.append(allocator, .{ .value = part });
            },
            .char_range => |limits| {
                try self.flushTemplateLit(&compiled_segments, &lit, region);
                try compiled_segments.append(allocator, .{ .char_range = limits });
            },
            .solvable => |solvable| {
                try self.flushTemplateLit(&compiled_segments, &lit, region);
                solvable_index = compiled_segments.items.len;
                try compiled_segments.append(allocator, .{ .solvable = solvable });
            },
        };
        try self.flushTemplateLit(&compiled_segments, &lit, region);
        try self.emitCursorSegs(compiled_segments.items, solvable_index, reg, region);
    }

    // The cursor-path emission over normalized segments, shared by
    // templates and string merges.
    fn emitCursorSegs(
        self: *PatternScope,
        compiled_segments: []const CompiledTemplateSegment,
        solvable_index: ?usize,
        reg: Reg,
        region: Region,
    ) Error!void {
        // A lone solvable uses the source directly, avoiding cursors and a substring.
        if (solvable_index != null and solvable_index.? == 0 and compiled_segments.len == 1) {
            switch (compiled_segments[0].solvable) {
                .raw => |part| try self.emitLeftoverPart(part, reg, region),
                .repeat => |set_id| try self.emitTemplateRepeat(set_id, reg, region),
                else => |cast| try self.emitTemplateSubCast(cast, reg, try self.newReg(), region),
            }
            return;
        }

        const cursors = try self.spanInit(reg, region);

        const before_end = solvable_index orelse compiled_segments.len;

        for (compiled_segments[0..before_end]) |seg| {
            try self.emitTemplateSegment(seg, reg, cursors, .front, region);
        }

        if (solvable_index) |si| {
            var i = compiled_segments.len;
            while (i > si + 1) {
                i -= 1;
                try self.emitTemplateSegment(compiled_segments[i], reg, cursors, .back, region);
            }

            switch (compiled_segments[si].solvable) {
                .raw => |part| switch (part) {
                    .bind => |ls| {
                        const rest = try self.spanRest(cursors, reg, region);
                        _ = try self.push(.{ .match_bind = .{ .slot = ls.slot, .src = rest } }, region);
                    },
                    .placeholder => {},
                    else => unreachable,
                },
                else => |cast| {
                    const rest = try self.spanRest(cursors, reg, region);
                    try self.emitTemplateSubCast(cast, rest, rest, region);
                },
            }
        } else {
            _ = try self.push(.{ .match_cmp = .{
                .reg = cursors.front,
                .kind = .reg,
                .arg = @intFromEnum(cursors.end),
            } }, region);
        }
    }

    // Cast a template substring, then match its merge or structural sub-pattern.
    fn emitTemplateSubCast(
        self: *PatternScope,
        cast: Ast.TemplateSolvable,
        cast_src: Reg,
        cast_dst: Reg,
        region: Region,
    ) Error!void {
        switch (cast) {
            .raw => unreachable,
            .range_cast => |limits| try self.emitTemplateRangeCast(limits, cast_src, cast_dst, region),
            .merge_cast => |m| try self.emitTemplateCast(m.set, m.step, cast_src, cast_dst, region),
            .repeat => |set_id| try self.emitTemplateRepeat(set_id, cast_src, region),
            .structural => |set_id| try self.emitTemplateStructuralCast(set_id, cast_src, cast_dst, region),
        }
    }

    // Match a repeat against its template substring without casting.
    fn emitTemplateRepeat(
        self: *PatternScope,
        set_id: Ast.SetId,
        cast_src: Reg,
        region: Region,
    ) Error!void {
        try self.writeSubPattern(set_id, cast_src, .parent, .bind, region);
    }

    // Cast a template substring to a number and range-test it. Source and destination
    // may be the same register.
    fn emitTemplateRangeCast(
        self: *PatternScope,
        limits: Ast.RangeLimits,
        cast_src: Reg,
        cast_dst: Reg,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_cast = .{
            .dst = cast_dst,
            .src = cast_src,
            .ty = .number,
        } }, region);
        try self.emitInRangeStep(cast_dst, limits.lower, limits.upper, region);
    }

    // Parse a template substring as JSON and match it in a child window. A parse or
    // match failure fails the template. Source and destination may share a register.
    fn emitTemplateStructuralCast(
        self: *PatternScope,
        set_id: Ast.SetId,
        cast_src: Reg,
        cast_dst: Reg,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_cast = .{
            .dst = cast_dst,
            .src = cast_src,
            .ty = .json,
        } }, region);
        try self.writeSubPattern(set_id, cast_dst, .parent, .bind, region);
    }

    // Cast a template substring to the merge's type and solve its residual. Source
    // and destination may share a register.
    fn emitTemplateCast(
        self: *PatternScope,
        set_id: Ast.SetId,
        step: Ast.MergeStep,
        cast_src: Reg,
        cast_dst: Reg,
        region: Region,
    ) Error!void {
        const set = &self.ast.constraint_sets.items[set_id];
        const merge = set.constraints.items[0].kind.solve_merge;
        const cast_ty: MatchCastKind = switch (step) {
            .number => .number,
            .boolean => .boolean,
        };
        _ = try self.push(.{ .match_cast = .{
            .dst = cast_dst,
            .src = cast_src,
            .ty = cast_ty,
        } }, region);
        try self.emitMergeSolve(step, merge.parts.items, cast_dst, cast_ty == .number, region);
    }

    fn flushTemplateLit(
        self: *PatternScope,
        compiled_segments: *ArrayList(CompiledTemplateSegment),
        lit: *ArrayList(u8),
        region: Region,
    ) Error!void {
        if (lit.items.len == 0) return;
        const sid = try self.compiler.vm.strings.insert(lit.items);
        const constant = try self.makeConstantU16(Elem.string(sid), region);
        try compiled_segments.append(self.compiler.vm.allocator, .{ .lit = constant });
        lit.clearRetainingCapacity();
    }

    // One cursor-path segment chomp. From the back selects the end cursor
    // (chomp backward) over the front cursor (chomp forward); the opposite
    // cursor bounds the chomp.
    fn emitTemplateSegment(
        self: *PatternScope,
        seg: CompiledTemplateSegment,
        reg: Reg,
        cursors: SpanCursors,
        from: MatchEnd,
        region: Region,
    ) Error!void {
        const cursor = cursors.chomping(from);
        const opp = cursors.opposite(from);
        switch (seg) {
            .lit => |constant| _ = try self.push(.{ .match_str_lit = .{
                .src = reg,
                .cursor = cursor,
                .opp = opp,
                .from = from,
                .constant = constant,
            } }, region),
            .value => |part| {
                try self.emitEvaluablePartValue(part, region);
                _ = try self.push(.{ .match_span_val = .{
                    .src = reg,
                    .cursor = cursor,
                    .opp = opp,
                    .from = from,
                } }, region);
            },
            .char_range => |limits| {
                const char = try self.newReg();
                _ = try self.push(.{ .match_str_char = .{
                    .dst = char,
                    .src = reg,
                    .cursor = cursor,
                    .opp = opp,
                    .from = from,
                } }, region);
                try self.emitInRangeStep(char, limits.lower, limits.upper, region);
            },
            .solvable => unreachable,
        }
    }

    // Gate the scrutinee as a number or single codepoint, then test each range bound
    // in source order. The gate is required even when both bounds are open.
    fn emitInRangeStep(
        self: *PatternScope,
        reg: Reg,
        lower: Ast.Limit,
        upper: Ast.Limit,
        region: Region,
    ) Error!void {
        if (try self.constLimitElem(lower)) |lo| {
            if (try self.constLimitElem(upper)) |hi| {
                if (!try lo.isLessThanOrEqualInRangePattern(hi, self.compiler.vm.*)) {
                    try self.compiler.printError(self.module_id, region, "Range lower bound must not be greater than upper bound", .{});
                    return Error.InvalidAst;
                }
            }
        }
        _ = try self.push(.{ .match_type = .{ .reg = reg, .class = .range_value } }, region);
        // A bound limit binds to the value before the other limit is evaluated.
        if (upper == .bind) {
            try self.emitRangeBound(upper, reg, .upper, region);
            try self.emitRangeBound(lower, reg, .lower, region);
        } else {
            try self.emitRangeBound(lower, reg, .lower, region);
            try self.emitRangeBound(upper, reg, .upper, region);
        }
    }

    // Return a compile-time range bound, or null for open, runtime, or invalid bounds.
    fn constLimitElem(self: *PatternScope, limit: Ast.Limit) Error!?Elem {
        const elem = switch (limit) {
            .expr => |id| if (self.ast.constPatternNode(id)) try self.goalPatternConstElem(id) else return null,
            .global => |name| blk: {
                const global = self.compiler.resolveGlobal(self.module_id, name) orelse return null;
                if (global.isDynType(.Function)) return null;
                break :blk global;
            },
            else => return null,
        };
        return if (elem.isRangeBound(self.compiler.vm.*)) elem else null;
    }

    // Emit a range bound as a binding, constant/slot comparison, or evaluated
    // comparison. Open bounds emit nothing.
    fn emitRangeBound(
        self: *PatternScope,
        limit: Ast.Limit,
        reg: Reg,
        side: MatchBoundSide,
        region: Region,
    ) Error!void {
        const compiler = self.compiler;
        switch (limit) {
            .none => {},
            .bind => |ls| _ = try self.push(.{ .match_bind = .{ .slot = ls.slot, .src = reg } }, region),
            .read => |ls| try self.emitMatchBound(reg, side, .read, ls.slot, region),
            .global => |name| {
                const global = compiler.resolveGlobal(self.module_id, name) orelse {
                    try compiler.printError(self.module_id, region, "undefined variable '{s}'", .{compiler.frontend.pathString(name)});
                    return Error.UndefinedVariable;
                };
                if (global.isDynType(.Function)) {
                    try compiler.requireZeroArity(self.module_id, global.asDyn().asFunction(), region);
                    try compiler.writeCallFunctionConstant(self.module_id, global, region);
                    try self.emitRangeBoundEval(reg, side, region);
                } else {
                    const constant = try self.makeConstantU16(global, region);
                    try self.emitMatchBound(reg, side, .const_elem, constant, region);
                }
            },
            .local, .solve => unreachable,
            .expr => |id| {
                if (self.ast.constPatternNode(id)) {
                    const constant = try self.rangeBoundConstant(id, region);
                    try self.emitMatchBound(reg, side, .const_elem, constant, region);
                } else {
                    try compiler.writeGoal(self.module_id, self.ast, id);
                    try self.emitRangeBoundEval(reg, side, region);
                }
            },
        }
    }

    fn emitMatchBound(
        self: *PatternScope,
        reg: Reg,
        side: MatchBoundSide,
        kind: RangeLimitKind,
        arg: u16,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_bound = .{
            .reg = reg,
            .side = side,
            .kind = kind,
            .arg = arg,
        } }, region);
    }

    fn emitRangeBoundEval(
        self: *PatternScope,
        reg: Reg,
        side: MatchBoundSide,
        region: Region,
    ) Error!void {
        _ = try self.push(.{ .match_range_bound = .{ .reg = reg, .side = side } }, region);
    }

    // Match a negated pattern. Evaluable patterns negate their result; structural
    // patterns negate the scrutinee before matching. Even negation counts still
    // require a numeric value.
    fn emitNegatedStep(
        self: *PatternScope,
        count: u32,
        part: Ast.Part,
        reg: Reg,
        region: Region,
    ) Error!void {
        switch (part) {
            .read, .global, .expr => {
                try self.emitEvaluablePartValue(part, region);
                var i: u32 = 0;
                while (i < count) : (i += 1) try self.compiler.emitOp(.NegateNumber, region);
                _ = try self.push(.{ .match_eval = .{ .reg = reg } }, region);
            },
            .bind, .placeholder, .sub => {
                const constant = try self.makeConstantU16(Elem.numberFloat(0), region);
                const negated = try self.newReg();
                _ = try self.push(.{ .match_merge_num = .{
                    .dst = negated,
                    .src = reg,
                    .constant = constant,
                    .negate = count % 2 == 1,
                } }, region);
                switch (part) {
                    .bind, .placeholder => try self.emitLeftoverPart(part, negated, region),
                    .sub => |set_id| try self.writeSubPattern(set_id, negated, .parent, .bind, region),
                    else => unreachable,
                }
            },
            .local => unreachable,
        }
    }

    // Push a bound local, global value, or expression for a match step. Zero-arity
    // function globals are invoked.
    fn emitEvaluablePartValue(
        self: *PatternScope,
        part: Ast.Part,
        region: Region,
    ) Error!void {
        switch (part) {
            .read => |ls| try self.compiler.emitUnaryOp(.GetLocal, ls.slot, region),
            .global => |name| try self.compiler.emitGlobalValuePush(self.module_id, name, region),
            .expr => |id| try self.compiler.writeGoal(self.module_id, self.ast, id),
            else => unreachable,
        }
    }

    fn ensurePlace(self: *PatternScope, place: Ast.PlaceId, region: Region) Error!void {
        if (self.materialized[place]) return;
        switch (self.places[place]) {
            .scrutinee => unreachable,
            .elem => |e| {
                try self.ensurePlace(e.src, region);
                _ = try self.push(.{ .match_elem = .{
                    .dst = self.placeReg(place),
                    .src = self.placeReg(e.src),
                    .index = @intCast(e.index),
                    .from = .front,
                } }, region);
            },
            .elem_back => |e| {
                try self.ensurePlace(e.src, region);
                _ = try self.push(.{ .match_elem = .{
                    .dst = self.placeReg(place),
                    .src = self.placeReg(e.src),
                    .index = @intCast(e.index),
                    .from = .back,
                } }, region);
            },
            .slice => |s| {
                try self.ensurePlace(s.src, region);
                _ = try self.push(.{ .match_slice = .{
                    .dst = self.placeReg(place),
                    .src = self.placeReg(s.src),
                    .front = @intCast(s.front),
                    .back = @intCast(s.back),
                } }, region);
            },
            .members_rest => |r| {
                try self.ensurePlace(r.src, region);
                const claim = findClaimGroup(self.claim_groups, r.src) orelse
                    findClaimGroup(self.search_groups, r.src);
                if (claim) |group| {
                    _ = try self.push(.{ .match_claim_rest = .{
                        .dst = self.placeReg(place),
                        .src = self.placeReg(r.src),
                        .claim = group.reg,
                    } }, region);
                    self.materialized[place] = true;
                    return;
                }
                const constant = try self.keyListConstant(self.objectKeys(r.src), region);
                _ = try self.push(.{ .match_object_rest = .{ .dst = self.placeReg(place), .src = self.placeReg(r.src), .keys = constant } }, region);
            },
            // Key places materialize at their has_key constraint.
            .key => @panic("Internal Error: key place used before its has_key constraint"),
        }
        self.materialized[place] = true;
    }
};
