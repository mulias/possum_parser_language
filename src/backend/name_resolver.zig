const std = @import("std");
const Frontend = @import("../frontend.zig");
const GlobalKey = Frontend.GlobalKey;
const DependencyGraphNode = Frontend.DependencyGraphNode;
const FrontendStrings = Frontend.StringTable;
const Paths = Frontend.PathTable;
const runtime = @import("../runtime.zig");
const Elem = runtime.Elem;
const Module = runtime.Module;

pub const GlobalMap = std.AutoHashMapUnmanaged(GlobalKey, Elem);

/// Resolve source identifiers using borrowed references to the current scope
/// and global map.
pub const NameResolver = struct {
    scope: *const DependencyGraphNode,
    global_map: *const GlobalMap,

    pub fn findGlobal(self: NameResolver, module_id: Module.Id, name: Paths.Id) ?Elem {
        if (self.global_map.get(.{ .module_id = module_id, .name = name })) |elem| {
            return elem;
        }
        return null;
    }

    /// Resolve a source identifier through globals and dependency edges. Direct
    /// anonymous-function names are hidden; legitimate alias edges may target @main.
    pub fn resolveGlobal(self: NameResolver, module_id: Module.Id, name: Paths.Id) ?Elem {
        if (self.findGlobal(module_id, name)) |elem| {
            return visibleGlobal(elem);
        }

        for (self.scope.dependencies()) |edge| {
            if (edge.ref == name) {
                return self.findGlobal(edge.target.module_id, edge.target.name);
            }
        }

        return null;
    }

    pub fn localSlotSid(self: NameResolver, segment: FrontendStrings.Id) ?u8 {
        for (self.scope.locals(), 0..) |local, i| {
            if (local == segment) return @intCast(i);
        }
        return null;
    }

    fn visibleGlobal(elem: Elem) ?Elem {
        if (elem.isDynType(.Function) and elem.asDyn().asFunction().is_anonymous) {
            return null;
        }
        return elem;
    }
};
