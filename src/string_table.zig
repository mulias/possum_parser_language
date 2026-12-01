const std = @import("std");
const mem = std.mem;
const Allocator = mem.Allocator;
const ArrayList = std.ArrayListUnmanaged;
const HashMap = std.HashMapUnmanaged;
const StringIndexAdapter = std.hash_map.StringIndexAdapter;
const StringIndexContext = std.hash_map.StringIndexContext;

pub const Scope = enum { frontend, runtime };

/// Create a string-table type with ids distinct from tables in other scopes.
pub fn StringTable(comptime table_scope: Scope) type {
    return struct {
        allocator: Allocator,
        buffer: ArrayList(u8),
        table: HashMap(u32, void, StringIndexContext, std.hash_map.default_max_load_percentage),
        count: u32,

        const Self = @This();

        pub const scope = table_scope;

        /// A byte offset tagged by table scope. Referencing table_scope in the enum
        /// is necessary for Zig to distinguish ids from different instantiations.
        pub const Id = enum(u32) {
            _,
            pub const scope = table_scope;
        };
        pub const ReservedId = u8;

        pub fn init(allocator: Allocator) Self {
            return Self{
                .allocator = allocator,
                .buffer = .empty,
                .table = .{},
                .count = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            self.buffer.deinit(self.allocator);
            self.table.deinit(self.allocator);
        }

        pub fn insert(self: *Self, string: []const u8) !Id {
            // NUL terminates stored strings. Represent a lone NUL by the table-end
            // sentinel instead of storing it as a normal entry.
            if (string.len == 1 and string[0] == 0) {
                return @enumFromInt(std.math.maxInt(u32));
            }

            const gop = try self.table.getOrPutContextAdapted(self.allocator, @as([]const u8, string), StringIndexAdapter{
                .bytes = &self.buffer,
            }, StringIndexContext{
                .bytes = &self.buffer,
            });
            if (gop.found_existing) {
                return @enumFromInt(gop.key_ptr.*);
            }

            try self.buffer.ensureUnusedCapacity(self.allocator, string.len + 1);
            const new_off = @as(u32, @intCast(self.buffer.items.len));

            try self.buffer.appendSlice(self.allocator, string);
            try self.buffer.append(self.allocator, 0);
            self.count += 1;

            gop.key_ptr.* = new_off;

            return @enumFromInt(new_off);
        }

        pub fn find(self: Self, sid: Id) ?[:0]const u8 {
            if (isNullByte(sid)) return "\u{000000}";
            if (isReserved(sid)) return "";
            const offset = @intFromEnum(sid);
            if (offset >= self.buffer.items.len) return null;
            return mem.sliceTo(@as([*:0]const u8, @ptrCast(self.buffer.items.ptr + offset)), 0);
        }

        pub fn findId(self: *Self, string: []const u8) ?Id {
            if (string.len == 1 and string[0] == 0) return @enumFromInt(std.math.maxInt(u32));
            const offset = self.table.getKeyAdapted(string, StringIndexAdapter{
                .bytes = &self.buffer,
            }) orelse return null;
            return @enumFromInt(offset);
        }

        pub fn getId(self: *Self, string: []const u8) Id {
            return self.findId(string) orelse @panic("failed to get interned string id, this should never happen");
        }

        pub fn get(self: Self, sid: Id) [:0]const u8 {
            return self.find(sid) orelse @panic("failed to get interned string by id, this should never happen");
        }

        pub fn equal(self: Self, sid: Id, compare: []const u8) bool {
            return std.mem.eql(u8, self.get(sid), compare);
        }

        pub fn isNullByte(sid: Id) bool {
            return @intFromEnum(sid) == std.math.maxInt(u32);
        }

        pub fn isReserved(sid: Id) bool {
            return @intFromEnum(sid) > std.math.maxInt(u32) - std.math.maxInt(u8);
        }

        pub fn reservedIndex(sid: Id) ReservedId {
            return @as(u8, @intCast(std.math.maxInt(u32) - @intFromEnum(sid)));
        }

        pub fn reservedSid(rid: ReservedId) Id {
            return @enumFromInt(std.math.maxInt(u32) - @as(u32, @intCast(rid)));
        }

        pub fn asReserved(sid: Id) ?ReservedId {
            return if (isReserved(sid)) reservedIndex(sid) else null;
        }
    };
}

test "StringTable.insert copies and interns a string" {
    const allocator = std.testing.allocator;

    var table = StringTable(.frontend).init(allocator);
    defer table.deinit();

    const original = "foo";
    const copyId = try table.insert(original);
    const copy = table.get(copyId);

    try std.testing.expect(original.ptr != copy.ptr);
    try std.testing.expectEqual(@as(usize, 1), table.count);
    try std.testing.expectEqualSlices(u8, original, copy);
}

test "StringTable.insert does not add a string more than once" {
    const allocator = std.testing.allocator;

    var table = StringTable(.frontend).init(allocator);
    defer table.deinit();

    const original1 = "foo";
    const copyId1 = try table.insert(original1);
    const copy1 = table.get(copyId1);

    const original2 = "foo";
    const copyId2 = try table.insert(original2);
    const copy2 = table.get(copyId2);

    try std.testing.expect(copyId1 == copyId2);
    try std.testing.expectEqual(@as(usize, 1), table.count);
    try std.testing.expectEqualSlices(u8, original1, copy1);
    try std.testing.expectEqualSlices(u8, original2, copy2);
}

test "StringTable.insert can add multiple strings" {
    const allocator = std.testing.allocator;

    var table = StringTable(.frontend).init(allocator);
    defer table.deinit();

    _ = try table.insert("foo");
    _ = try table.insert("bar");
    _ = try table.insert("baz");
    _ = try table.insert("foo");
    _ = try table.insert("bar");
    _ = try table.insert("baz");
    _ = try table.insert("foo");
    _ = try table.insert("foo");
    _ = try table.insert("foo");
    _ = try table.insert("bar");
    _ = try table.insert("baz!");

    try std.testing.expectEqual(@as(u32, 4), table.count);
}

test "StringTable contains the null byte" {
    const allocator = std.testing.allocator;

    const Table = StringTable(.frontend);
    var table = Table.init(allocator);
    defer table.deinit();

    _ = try table.insert("");
    _ = try table.insert(" ");

    try std.testing.expectEqual(@as(Table.Id, @enumFromInt(0)), table.getId(""));
    try std.testing.expectEqual(@as(Table.Id, @enumFromInt(1)), table.getId(" "));
    try std.testing.expectEqual(@as(Table.Id, @enumFromInt(std.math.maxInt(u32))), table.getId("\u{000000}"));
}

test "ids from differently scoped tables are distinct types" {
    comptime {
        std.debug.assert(StringTable(.frontend).Id != StringTable(.runtime).Id);
    }
}
