const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const StringTable = @import("string_table.zig").FrontendStringTable;

/// Intern dotted names as segment sequences. Equal ids represent equal names; each
/// path also retains its flat string id for display and runtime interning.
pub const PathTable = struct {
    allocator: Allocator,
    entries: ArrayList(Entry) = .empty,
    ids_by_flat: std.AutoHashMapUnmanaged(StringTable.Id, Id) = .{},

    pub const Id = enum(u32) { _ };

    const Entry = struct {
        flat: StringTable.Id,
        segments: []const StringTable.Id,
    };

    pub fn init(allocator: Allocator) PathTable {
        return .{ .allocator = allocator };
    }

    pub fn deinit(self: *PathTable) void {
        for (self.entries.items) |e| {
            self.allocator.free(e.segments);
        }
        self.entries.deinit(self.allocator);
        self.ids_by_flat.deinit(self.allocator);
    }

    pub fn insert(self: *PathTable, strings: *StringTable, name: []const u8) !Id {
        const flat_sid = try strings.insert(name);
        if (self.ids_by_flat.get(flat_sid)) |id| return id;

        var segment_list = ArrayList(StringTable.Id).empty;
        errdefer segment_list.deinit(self.allocator);
        var iter = std.mem.splitScalar(u8, name, '.');
        while (iter.next()) |segment| {
            try segment_list.append(self.allocator, try strings.insert(segment));
        }

        const id: Id = @enumFromInt(self.entries.items.len);
        try self.entries.append(self.allocator, .{
            .flat = flat_sid,
            .segments = try segment_list.toOwnedSlice(self.allocator),
        });
        try self.ids_by_flat.put(self.allocator, flat_sid, id);
        return id;
    }

    /// Intern a segment sequence, deduplicating by its flat dotted spelling.
    pub fn insertSegments(self: *PathTable, strings: *StringTable, segs: []const StringTable.Id) !Id {
        std.debug.assert(segs.len > 0);

        var flat_name = ArrayList(u8).empty;
        defer flat_name.deinit(self.allocator);
        for (segs, 0..) |sid, i| {
            if (i > 0) try flat_name.append(self.allocator, '.');
            try flat_name.appendSlice(self.allocator, strings.get(sid));
        }

        return self.insert(strings, flat_name.items);
    }

    pub fn flat(self: PathTable, id: Id) StringTable.Id {
        return self.entry(id).flat;
    }

    pub fn segments(self: PathTable, id: Id) []const StringTable.Id {
        return self.entry(id).segments;
    }

    /// Return the sole segment, or null for a dotted path. Locals and parameters
    /// use single-segment names.
    pub fn single(self: PathTable, id: Id) ?StringTable.Id {
        const segs = self.segments(id);
        return if (segs.len == 1) segs[0] else null;
    }

    fn entry(self: PathTable, id: Id) Entry {
        return self.entries.items[@intFromEnum(id)];
    }
};

test "PathTable interns paths by name" {
    const allocator = std.testing.allocator;

    var strings = StringTable.init(allocator);
    defer strings.deinit();
    var paths = PathTable.init(allocator);
    defer paths.deinit();

    const a = try paths.insert(&strings, "json.array");
    const b = try paths.insert(&strings, "json.array");
    const c = try paths.insert(&strings, "json");

    try std.testing.expect(a == b);
    try std.testing.expect(a != c);
    try std.testing.expectEqual(@as(usize, 2), paths.segments(a).len);
    try std.testing.expectEqual(strings.getId("json"), paths.segments(a)[0]);
    try std.testing.expectEqual(strings.getId("array"), paths.segments(a)[1]);
    try std.testing.expectEqual(strings.getId("json.array"), paths.flat(a));
    try std.testing.expect(paths.single(a) == null);
    try std.testing.expectEqual(strings.getId("json"), paths.single(c).?);
}

test "insertSegments interns the same path as insert" {
    const allocator = std.testing.allocator;

    var strings = StringTable.init(allocator);
    defer strings.deinit();
    var paths = PathTable.init(allocator);
    defer paths.deinit();

    const from_string = try paths.insert(&strings, "json.array");
    const json = try strings.insert("json");
    const array = try strings.insert("array");
    const from_segments = try paths.insertSegments(&strings, &.{ json, array });
    const single = try paths.insertSegments(&strings, &.{json});

    try std.testing.expect(from_string == from_segments);
    try std.testing.expectEqual(json, paths.single(single).?);
}
