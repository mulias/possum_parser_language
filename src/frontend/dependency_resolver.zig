//! Resolve locals, captures, and module exports. Later dumps shadow earlier ones;
//! private dumps are visible locally but never re-exported. Aliases expose qualified
//! public exports. Reused lookup buffers require non-reentrant resolution; export
//! cycle detection keys on both module and name because aliases can rewrite names.

const std = @import("std");
const ArenaAllocator = std.heap.ArenaAllocator;
const ArrayList = std.ArrayListUnmanaged;
const HashMap = std.AutoHashMapUnmanaged;
const StringTable = @import("string_table.zig").FrontendStringTable;
const PathTable = @import("path_table.zig").PathTable;
const Ast = @import("goal_ast.zig");
const Pattern = @import("pattern_tree.zig");
const Module = @import("../runtime.zig").Module;
const DependencyGraph = @import("dependency_graph.zig");
const Region = @import("../region.zig").Region;

arena: *ArenaAllocator,
paths: *PathTable,
strings: *StringTable,
dumps: HashMap(Module.Id, ArrayList(Dump)) = .{},
aliases: HashMap(Module.Id, ArrayList(Alias)) = .{},
graph: DependencyGraph = .{},
diagnostics: ArrayList(Diagnostic) = .empty,
scoped_name_chain: ArrayList(*DependencyGraph.Node) = .empty,
visited_exports: ArrayList(DependencyGraph.NodeKey) = .empty,

pub const Resolver = @This();

// Bound alias rewrites because recursive selectors can grow names indefinitely.
const max_alias_rewrites = 64;

// Reserved internal name for a module's bare parser expression.
const main_parser_name = "@main";

/// Whether a name binds a parser (lowercase) or a value (uppercase).
pub const Kind = enum { parser, value };

pub const Dump = struct {
    module_id: Module.Id,
    private: bool,
};

/// A qualified import. Alias case selects parser or value exports; a null selector
/// mounts the module root.
pub const Alias = struct {
    alias: PathTable.Id,
    kind: Kind,
    target_module: Module.Id,
    selector_prefix: ?PathTable.Id,
    region: Region,
};

pub const Diagnostic = struct {
    module_id: Module.Id,
    region: Region,
    name: PathTable.Id,
    tag: Tag,
    alias: ?PathTable.Id = null,

    pub const Tag = enum {
        namespaced_local,
        alias_kind_mismatch,
        member_kind_mismatch,
        no_such_member,
        private_member,
    };
};

pub fn init(arena: *ArenaAllocator, paths: *PathTable, strings: *StringTable) Resolver {
    return Resolver{
        .arena = arena,
        .paths = paths,
        .strings = strings,
    };
}

pub fn addModule(self: *Resolver, module: Module, ast: *const Ast) !void {
    try self.graph.addModule(self.arena.allocator(), module, ast);
}

pub fn addDump(self: *Resolver, module_id: Module.Id, target_module: Module.Id, private: bool) !void {
    const gop = try self.dumps.getOrPut(self.arena.allocator(), module_id);
    if (!gop.found_existing) {
        gop.value_ptr.* = .empty;
    }
    try gop.value_ptr.append(self.arena.allocator(), .{
        .module_id = target_module,
        .private = private,
    });
}

pub fn addAlias(
    self: *Resolver,
    module_id: Module.Id,
    alias: PathTable.Id,
    target_module: Module.Id,
    selector_prefix: ?PathTable.Id,
    region: Region,
) !void {
    const gop = try self.aliases.getOrPut(self.arena.allocator(), module_id);
    if (!gop.found_existing) {
        gop.value_ptr.* = .empty;
    }
    try gop.value_ptr.append(self.arena.allocator(), .{
        .alias = alias,
        .kind = self.nameKind(alias),
        .target_module = target_module,
        .selector_prefix = selector_prefix,
        .region = region,
    });
}

fn nameKind(self: *const Resolver, path: PathTable.Id) Kind {
    const first_segment = self.strings.get(self.paths.segments(path)[0]);
    for (first_segment) |c| {
        if (c == '_' or c == '@') continue;
        return if (std.ascii.isUpper(c)) .value else .parser;
    }
    return .parser;
}

fn pathIsPrivate(self: *const Resolver, path: PathTable.Id) bool {
    const first_segment = self.strings.get(self.paths.segments(path)[0]);
    return first_segment.len > 0 and first_segment[0] == '_';
}

pub fn resolve(self: *Resolver) !void {
    try self.checkAliasSelectorKinds();

    // Resolve declarations before lambdas, then lambdas from outside in so
    // parent locals and captures are available.
    var iter = self.graph.nodes.iterator();
    while (iter.next()) |entry| {
        const key = entry.key_ptr.*;
        const node = entry.value_ptr.*;

        if (node.* == .declaration) {
            try self.resolveDeclaration(key, node);
        }
    }

    const AnonEntry = struct {
        key: DependencyGraph.NodeKey,
        node: *DependencyGraph.Node,
        depth: usize,

        fn lessThan(_: void, a: @This(), b: @This()) bool {
            return a.depth < b.depth;
        }
    };

    var anons = ArrayList(AnonEntry).empty;
    iter = self.graph.nodes.iterator();
    while (iter.next()) |entry| {
        const key = entry.key_ptr.*;
        const node = entry.value_ptr.*;

        if (node.* == .anonymous_function) {
            try anons.append(self.arena.allocator(), .{
                .key = key,
                .node = node,
                .depth = self.parentDepth(key, node),
            });
        }
    }

    std.mem.sort(AnonEntry, anons.items, {}, AnonEntry.lessThan);

    for (anons.items) |entry| {
        try self.resolveAnonymousFunction(entry.key, entry.node);
    }

    // Ordering happens after all anonymous functions are resolved because
    // resolving an inner function can add captures to its parents.
    for (anons.items) |entry| {
        try self.orderCapturedLocals(entry.node);
    }
}

// Check that alias case matches selector kind, which controls member resolution.
fn checkAliasSelectorKinds(self: *Resolver) !void {
    var iter = self.aliases.iterator();
    while (iter.next()) |entry| {
        for (entry.value_ptr.items) |alias| {
            const selector = alias.selector_prefix orelse continue;
            if (self.nameKind(selector) != alias.kind) {
                try self.diagnostics.append(self.arena.allocator(), .{
                    .module_id = entry.key_ptr.*,
                    .region = alias.region,
                    .name = selector,
                    .tag = .alias_kind_mismatch,
                    .alias = alias.alias,
                });
            }
        }
    }
}

fn parentDepth(self: *Resolver, key: DependencyGraph.NodeKey, node: *DependencyGraph.Node) usize {
    var depth: usize = 0;
    var current = node.anonymous_function.parent();

    while (current) |parent_name| {
        depth += 1;
        const parent_node = self.graph.nodes.get(.{
            .module_id = key.module_id,
            .name = parent_name,
        }) orelse break;

        current = switch (parent_node.*) {
            .anonymous_function => |*n| n.parent(),
            else => null,
        };
    }

    return depth;
}

fn resolveDeclaration(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
) !void {
    const allocator = self.arena.allocator();
    const decl_node = &node.declaration;
    const decl = decl_node.decl;
    for (decl.params.items) |param_name| {
        try decl_node.locals.append(allocator, self.paths.single(param_name).?);
    }
    try self.walkGoal(key, node, decl_node.module_ast, decl.body);
}

fn resolveAnonymousFunction(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
) !void {
    const anon = &node.anonymous_function;
    try self.walkGoal(key, node, anon.module_ast, anon.body);
}

// Order captures first, matching the slots filled by SetClosureCaptures.
fn orderCapturedLocals(self: *Resolver, node: *DependencyGraph.Node) !void {
    const allocator = self.arena.allocator();
    const anon = &node.anonymous_function;

    if (anon.closure_captures.items.len == 0) {
        return;
    }

    var ordered = ArrayList(StringTable.Id).empty;

    for (anon.closure_captures.items) |capture| {
        try ordered.append(allocator, capture.local);
    }

    for (anon.locals.items) |local| {
        var captured = false;
        for (anon.closure_captures.items) |capture| {
            if (capture.local == local) {
                captured = true;
                break;
            }
        }
        if (!captured) {
            try ordered.append(allocator, local);
        }
    }

    anon.locals = ordered;
}

// Resolve identifiers and lambda dependencies in a goal subtree. Lambda bodies
// are resolved separately through their own graph nodes.
fn walkGoal(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
    ast: *const Ast,
    id: Ast.NodeId,
) error{OutOfMemory}!void {
    const rnode = ast.goals.items[id];
    switch (rnode.node) {
        .ident => |ident| switch (ident.kind) {
            .parser => try self.resolveParserIdentifier(key, node, ident.name, rnode.region),
            .value => try self.resolveValueIdentifier(key, node, ident.name, rnode.region),
        },
        .call => |call| {
            try self.walkGoal(key, node, ast, call.callee);
            for (call.args) |arg| try self.walkGoal(key, node, ast, arg);
        },
        .alt => |arms| {
            for (arms.items) |arm| {
                if (arm.guard) |guard| try self.walkGoal(key, node, ast, guard);
                if (arm.body) |body| try self.walkGoal(key, node, ast, body);
            }
        },
        .seq => |seq| {
            for (seq.goals.items) |goal| try self.walkGoal(key, node, ast, goal);
        },
        .neg, .to_string => |inner| try self.walkGoal(key, node, ast, inner),
        .merge => |merge| {
            try self.walkGoal(key, node, ast, merge.left);
            try self.walkGoal(key, node, ast, merge.right);
        },
        .mult => |mult| {
            try self.walkGoal(key, node, ast, mult.left);
            try self.walkGoal(key, node, ast, mult.right);
        },
        .array => |items| {
            for (items.items) |item| try self.walkGoal(key, node, ast, item);
        },
        .object => |pairs| {
            for (pairs.items) |pair| {
                try self.walkGoal(key, node, ast, pair.key);
                try self.walkGoal(key, node, ast, pair.value);
            }
        },
        .repeat => |rep| {
            try self.walkGoal(key, node, ast, rep.body);
            try self.walkPattern(key, node, ast, rep.count_pattern);
        },
        .range => |range| {
            if (range.lower) |lower| try self.walkGoal(key, node, ast, lower);
            if (range.upper) |upper| try self.walkGoal(key, node, ast, upper);
        },
        .match => |match| {
            try self.walkGoal(key, node, ast, match.scrutinee);
            try self.walkPattern(key, node, ast, match.pattern);
        },
        .lambda => |lambda| {
            try self.addDependency(node, .{
                .ref = lambda.name,
                .target = .{ .module_id = key.module_id, .name = lambda.name },
            });
        },
        .number_string, .number_float, .string, .true, .false, .null => {},
    }
}

// Discover dependencies and locals in an unlowered pattern. Unresolved bare
// value identifiers bind locals; call leaves are resolved as goals.
fn walkPattern(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
    ast: *const Ast,
    pattern: *const Pattern.RNode,
) error{OutOfMemory}!void {
    switch (pattern.node) {
        .identifier => |ident| {
            if (self.isPlaceholder(ident.name)) return;
            try self.resolveValueIdentifier(key, node, ident.name, pattern.region);
        },
        .function_call => |expr| try self.walkGoal(key, node, ast, expr),
        .merge => |op| {
            try self.walkPattern(key, node, ast, op.left);
            try self.walkPattern(key, node, ast, op.right);
        },
        .repeat => |op| {
            try self.walkPattern(key, node, ast, op.left);
            try self.walkPattern(key, node, ast, op.right);
        },
        .negation => |inner| try self.walkPattern(key, node, ast, inner),
        .array => |elems| {
            for (elems.items) |elem| try self.walkPattern(key, node, ast, elem);
        },
        .object => |pairs| {
            for (pairs.items) |pair| {
                try self.walkPattern(key, node, ast, pair.key);
                try self.walkPattern(key, node, ast, pair.value);
            }
        },
        .range => |range| {
            if (range.lower) |lower| try self.walkPattern(key, node, ast, lower);
            if (range.upper) |upper| try self.walkPattern(key, node, ast, upper);
        },
        .string_template => |parts| {
            for (parts.items) |part| try self.walkPattern(key, node, ast, part);
        },
        .number_float, .number_string, .string, .true, .false, .null => {},
    }
}

fn isPlaceholder(self: *Resolver, name: PathTable.Id) bool {
    const segment = self.paths.single(name) orelse return false;
    return std.mem.eql(u8, self.strings.get(segment), "_");
}

fn addCapture(self: *Resolver, anon: *DependencyGraph.AnonymousFunctionNode, capture: DependencyGraph.ClosureCapture) !void {
    for (anon.closure_captures.items) |existing| {
        if (existing.parent_name == capture.parent_name and existing.local == capture.local) {
            return;
        }
    }
    try anon.closure_captures.append(self.arena.allocator(), capture);
}

// Resolve a local through the parent chain, recording a capture on every
// intervening lambda so each closure reads its immediate parent's frame.
fn resolveScopedName(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
    name: PathTable.Id,
) error{OutOfMemory}!bool {
    // Dotted names are never locals, only declarations.
    const segment = self.paths.single(name) orelse return false;

    for (node.locals()) |local| {
        if (local == segment) return true;
    }

    if (node.* != .anonymous_function) {
        return false;
    }

    const chain = &self.scoped_name_chain;
    chain.clearRetainingCapacity();
    try chain.append(self.arena.allocator(), node);

    var current_parent = node.anonymous_function.parent();
    while (current_parent) |parent_name| {
        const parent_node = self.graph.nodes.get(.{
            .module_id = key.module_id,
            .name = parent_name,
        }) orelse return false;

        var found = false;
        for (parent_node.locals()) |local| {
            if (local == segment) {
                found = true;
                break;
            }
        }

        if (!found and parent_node.* == .anonymous_function) {
            for (parent_node.anonymous_function.closure_captures.items) |capture| {
                if (capture.local == segment) {
                    found = true;
                    break;
                }
            }
        }

        if (found) {
            for (chain.items) |chain_node| {
                const anon = &chain_node.anonymous_function;
                try self.addCapture(anon, .{
                    .parent_name = anon.parent().?,
                    .local = segment,
                });
            }
            return true;
        }

        switch (parent_node.*) {
            .anonymous_function => |*parent_anon| {
                try chain.append(self.arena.allocator(), parent_node);
                current_parent = parent_anon.parent();
            },
            else => return false,
        }
    }

    return false;
}

fn addDependency(self: *Resolver, node: *DependencyGraph.Node, edge: DependencyGraph.Edge) !void {
    const deps = node.dependenciesList();
    for (deps.items) |existing| {
        if (existing.ref == edge.ref and
            existing.target.module_id == edge.target.module_id and
            existing.target.name == edge.target.name)
        {
            return;
        }
    }
    try deps.append(self.arena.allocator(), edge);
}

// A resolved declaration or an alias-specific failure.
const Resolution = union(enum) {
    found: DependencyGraph.NodeKey,
    alias_failure: AliasFailure,
    none,
};

fn findDeclaration(self: *Resolver, module_id: Module.Id, name: PathTable.Id) error{OutOfMemory}!Resolution {
    const own_key = DependencyGraph.NodeKey{
        .module_id = module_id,
        .name = name,
    };

    if (self.graph.nodes.get(own_key)) |found| {
        if (found.* != .anonymous_function) return .{ .found = own_key };
    }

    self.visited_exports.clearRetainingCapacity();
    try self.visited_exports.append(self.arena.allocator(), own_key);

    switch (try self.resolveThroughAliases(module_id, name, .include_private, 0)) {
        .resolved => |key| return .{ .found = key },
        .unresolved => |maybe_failure| {
            if (maybe_failure) |failure| return .{ .alias_failure = failure };
            return .none;
        },
        .no_match => {},
    }

    if (try self.findExportedInDumps(module_id, name, 0, .all)) |key| return .{ .found = key };
    return .none;
}

// A module sees all its dumps; importers see only public re-exports.
const DumpVisibility = enum { all, public_only };

fn findExportedInDumps(self: *Resolver, module_id: Module.Id, name: PathTable.Id, rewrite_depth: usize, visibility: DumpVisibility) error{OutOfMemory}!?DependencyGraph.NodeKey {
    const dumps = self.dumps.get(module_id) orelse return null;

    var i = dumps.items.len;
    while (i > 0) {
        i -= 1;
        const dump = dumps.items[i];
        if (visibility == .public_only and dump.private) continue;
        if (try self.findExported(dump.module_id, name, rewrite_depth)) |dep_key| {
            return dep_key;
        }
    }

    return null;
}

fn findExported(self: *Resolver, module_id: Module.Id, name: PathTable.Id, rewrite_depth: usize) error{OutOfMemory}!?DependencyGraph.NodeKey {
    const key = DependencyGraph.NodeKey{
        .module_id = module_id,
        .name = name,
    };

    for (self.visited_exports.items) |visited| {
        if (visited.module_id == key.module_id and visited.name == key.name) return null;
    }
    try self.visited_exports.append(self.arena.allocator(), key);

    if (self.graph.nodes.get(key)) |found| {
        if (found.* != .anonymous_function and !found.isPrivate()) return key;
    }

    switch (try self.resolveThroughAliases(module_id, name, .public_only, rewrite_depth)) {
        .resolved => |resolved| return resolved,
        // The failure isn't diagnosed here: this module simply doesn't
        // export the name, and the outer search may still find it elsewhere.
        .unresolved => return null,
        .no_match => {},
    }

    return self.findExportedInDumps(module_id, name, rewrite_depth, .public_only);
}

const AliasFailure = struct {
    alias: PathTable.Id,
    reason: Diagnostic.Tag,
};

const AliasLookup = union(enum) {
    no_match,
    unresolved: ?AliasFailure,
    resolved: DependencyGraph.NodeKey,
};

// Resolve an alias-prefixed name in the target module's public exports, applying
// the selector prefix and enforcing the alias's parser/value kind. An unresolved
// alias still shadows dumps. A bare alias without a root may resolve to nothing.
fn resolveThroughAliases(
    self: *Resolver,
    module_id: Module.Id,
    name: PathTable.Id,
    privacy: enum { include_private, public_only },
    rewrite_depth: usize,
) error{OutOfMemory}!AliasLookup {
    const alias = self.matchAlias(module_id, name, privacy == .include_private) orelse return .no_match;
    if (rewrite_depth >= max_alias_rewrites) return .{ .unresolved = null };

    const remainder = self.paths.segments(name)[self.paths.segments(alias.alias).len..];

    if (remainder.len == 0 and alias.selector_prefix == null) {
        // Only lowercase aliases expose the target's main parser as a root value.
        if (alias.kind != .parser) return .{ .unresolved = null };

        const root_key = DependencyGraph.NodeKey{
            .module_id = alias.target_module,
            .name = try self.paths.insert(self.strings, main_parser_name),
        };
        if (self.graph.nodes.get(root_key) != null) return .{ .resolved = root_key };
        return .{ .unresolved = null };
    }

    const allocator = self.arena.allocator();
    var segments = ArrayList(StringTable.Id).empty;
    defer segments.deinit(allocator);
    if (alias.selector_prefix) |prefix| {
        try segments.appendSlice(allocator, self.paths.segments(prefix));
    }
    try segments.appendSlice(allocator, remainder);
    const rewritten = try self.paths.insertSegments(self.strings, segments.items);

    if (try self.findExported(alias.target_module, rewritten, rewrite_depth + 1)) |key| {
        const node = self.graph.nodes.get(key).?;
        if (self.nodeKind(key, node) != alias.kind) {
            return .{ .unresolved = .{ .alias = alias.alias, .reason = .member_kind_mismatch } };
        }
        return .{ .resolved = key };
    }

    const target_key = DependencyGraph.NodeKey{
        .module_id = alias.target_module,
        .name = rewritten,
    };
    if (self.graph.nodes.get(target_key)) |target_node| {
        if (target_node.* != .anonymous_function and target_node.isPrivate()) {
            return .{ .unresolved = .{ .alias = alias.alias, .reason = .private_member } };
        }
    }

    return .{ .unresolved = .{ .alias = alias.alias, .reason = .no_such_member } };
}

// The longest alias whose segments prefix the name. A dotted alias mounts a
// module under a nested namespace, so the most specific mount wins.
fn matchAlias(self: *const Resolver, module_id: Module.Id, name: PathTable.Id, include_private: bool) ?*const Alias {
    const list = self.aliases.get(module_id) orelse return null;
    const name_segments = self.paths.segments(name);

    var best: ?*const Alias = null;
    var best_len: usize = 0;
    for (list.items) |*alias| {
        if (!include_private and self.pathIsPrivate(alias.alias)) continue;
        const alias_segments = self.paths.segments(alias.alias);
        if (alias_segments.len > name_segments.len) continue;
        if (alias_segments.len < best_len) continue;
        if (!std.mem.eql(StringTable.Id, alias_segments, name_segments[0..alias_segments.len])) continue;
        best = alias;
        best_len = alias_segments.len;
    }

    return best;
}

fn nodeKind(self: *const Resolver, key: DependencyGraph.NodeKey, node: *const DependencyGraph.Node) Kind {
    return switch (node.*) {
        .declaration, .precompiled => self.nameKind(key.name),
        .anonymous_function => .parser,
    };
}

fn resolveParserIdentifier(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
    name: PathTable.Id,
    region: Region,
) error{OutOfMemory}!void {
    if (try self.resolveScopedName(key, node, name)) return;

    switch (try self.findDeclaration(key.module_id, name)) {
        .found => |dep_key| try self.addDependency(node, .{ .ref = name, .target = dep_key }),
        .alias_failure => |failure| try self.diagnoseAliasFailure(key.module_id, region, name, failure),
        .none => {},
    }
}

fn resolveValueIdentifier(
    self: *Resolver,
    key: DependencyGraph.NodeKey,
    node: *DependencyGraph.Node,
    name: PathTable.Id,
    region: Region,
) error{OutOfMemory}!void {
    if (try self.resolveScopedName(key, node, name)) return;

    switch (try self.findDeclaration(key.module_id, name)) {
        .found => |dep_key| {
            try self.addDependency(node, .{ .ref = name, .target = dep_key });
            return;
        },
        .alias_failure => |failure| {
            try self.diagnoseAliasFailure(key.module_id, region, name, failure);
            return;
        },
        .none => {},
    }

    // An unresolved value identifier becomes a local, and locals can't be
    // namespaced.
    const segment = self.paths.single(name) orelse {
        try self.diagnostics.append(self.arena.allocator(), .{
            .module_id = key.module_id,
            .region = region,
            .name = name,
            .tag = .namespaced_local,
        });
        return;
    };

    const unbound_locals = node.localsList();
    for (unbound_locals.items) |local| {
        if (local == segment) return;
    }
    try unbound_locals.append(self.arena.allocator(), segment);
}

fn diagnoseAliasFailure(
    self: *Resolver,
    module_id: Module.Id,
    region: Region,
    name: PathTable.Id,
    failure: AliasFailure,
) error{OutOfMemory}!void {
    try self.diagnostics.append(self.arena.allocator(), .{
        .module_id = module_id,
        .region = region,
        .name = name,
        .tag = failure.reason,
        .alias = failure.alias,
    });
}
