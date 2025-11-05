const std = @import("std");
const x11 = @import("x11_protocol_zig");

test "resource allocator sequential allocation" {
    var allocator = x11.resource.ResourceAllocator.init(0x00400000, 0x001FFFFF);

    const id1 = try allocator.allocate();
    const id2 = try allocator.allocate();
    const id3 = try allocator.allocate();

    try std.testing.expectEqual(@as(u32, 0x00400001), id1);
    try std.testing.expectEqual(@as(u32, 0x00400002), id2);
    try std.testing.expectEqual(@as(u32, 0x00400003), id3);
}

test "resource allocator validation" {
    var allocator = x11.resource.ResourceAllocator.init(0x00C00000, 0x003FFFFF);

    const valid_id = try allocator.allocate();
    try std.testing.expect(allocator.isValid(valid_id));

    const invalid_id1 = 0x00400001;
    try std.testing.expect(!allocator.isValid(invalid_id1));

    const invalid_id2 = 0x01000001;
    try std.testing.expect(!allocator.isValid(invalid_id2));
}

test "resource allocator with different masks" {
    var allocator1 = x11.resource.ResourceAllocator.init(0x01000000, 0x00FFFFFF);
    var allocator2 = x11.resource.ResourceAllocator.init(0x02000000, 0x00FFFFFF);

    const id1 = try allocator1.allocate();
    const id2 = try allocator2.allocate();

    try std.testing.expectEqual(@as(u32, 0x01000001), id1);
    try std.testing.expectEqual(@as(u32, 0x02000001), id2);

    try std.testing.expect(allocator1.isValid(id1));
    try std.testing.expect(!allocator1.isValid(id2));

    try std.testing.expect(allocator2.isValid(id2));
    try std.testing.expect(!allocator2.isValid(id1));
}

test "resource allocator reset" {
    var allocator = x11.resource.ResourceAllocator.init(0x00400000, 0x001FFFFF);

    const id1 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400001), id1);

    _ = try allocator.allocate();
    _ = try allocator.allocate();

    allocator.reset();

    const id2 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400001), id2);
}

test "resource allocator mask boundary" {
    var allocator = x11.resource.ResourceAllocator.init(0x00400000, 0x000000FF);

    var count: usize = 0;
    while (count < 255) : (count += 1) {
        const id = try allocator.allocate();
        try std.testing.expect(allocator.isValid(id));
        try std.testing.expect((id & 0xFFFFFF00) == 0x00400000);
    }
}

test "resource allocator large mask" {
    var allocator = x11.resource.ResourceAllocator.init(0x00000000, 0x0FFFFFFF);

    const id1 = try allocator.allocate();
    const id2 = try allocator.allocate();

    try std.testing.expectEqual(@as(u32, 0x00000001), id1);
    try std.testing.expectEqual(@as(u32, 0x00000002), id2);
}

test "resource allocator free preserves validation" {
    var allocator = x11.resource.ResourceAllocator.init(0x00800000, 0x007FFFFF);

    const id1 = try allocator.allocate();
    try std.testing.expect(allocator.isValid(id1));

    allocator.free(id1);
    try std.testing.expect(allocator.isValid(id1));

    const id2 = try allocator.allocate();
    try std.testing.expect(allocator.isValid(id2));
}

test "resource allocator typical X11 configuration" {
    var allocator = x11.resource.ResourceAllocator.init(0x00400000, 0x003FFFFF);

    var ids: [10]u32 = undefined;
    for (&ids) |*id| {
        id.* = try allocator.allocate();
        try std.testing.expect(allocator.isValid(id.*));
        try std.testing.expect((id.* & 0xFFC00000) == 0x00400000);
    }

    for (ids, 0..) |id, i| {
        try std.testing.expectEqual(@as(u32, 0x00400001 + @as(u32, @intCast(i))), id);
    }
}
