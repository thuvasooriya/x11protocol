const std = @import("std");

const MAX_RESOURCE_ID_INCREMENT = 1_000_000;

pub const ResourceAllocator = struct {
    base: u32,
    mask: u32,
    next: u32,
    max_increment: u32,

    const Self = @This();

    pub fn init(base: u32, mask: u32) Self {
        std.debug.assert(mask != 0);
        std.debug.assert((base & mask) == 0);
        return .{
            .base = base,
            .mask = mask,
            .next = 1,
            .max_increment = MAX_RESOURCE_ID_INCREMENT,
        };
    }

    pub fn allocate(self: *Self) !u32 {
        std.debug.assert(self.next <= self.max_increment);
        if (self.next > self.max_increment) {
            return error.ResourceExhausted;
        }

        const id = self.base | (self.next & self.mask);
        self.next += 1;

        std.debug.assert((id & ~self.mask) == self.base);
        return id;
    }

    pub fn free(self: Self, id: u32) void {
        std.debug.assert((id & ~self.mask) == self.base);
    }

    pub fn isValid(self: *const Self, id: u32) bool {
        return (id & ~self.mask) == self.base;
    }

    pub fn reset(self: *Self) void {
        self.next = 1;
    }
};

test "resource allocator basic allocation" {
    var allocator = ResourceAllocator.init(0x00400000, 0x001FFFFF);

    const id1 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400001), id1);

    const id2 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400002), id2);

    try std.testing.expect(allocator.isValid(id1));
    try std.testing.expect(allocator.isValid(id2));
    try std.testing.expect(!allocator.isValid(0x00000001));
}

test "resource allocator sequential ids" {
    var allocator = ResourceAllocator.init(0x01000000, 0x00FFFFFF);

    const id1 = try allocator.allocate();
    const id2 = try allocator.allocate();
    const id3 = try allocator.allocate();

    try std.testing.expectEqual(@as(u32, 0x01000001), id1);
    try std.testing.expectEqual(@as(u32, 0x01000002), id2);
    try std.testing.expectEqual(@as(u32, 0x01000003), id3);
}

test "resource allocator validation" {
    var allocator = ResourceAllocator.init(0x00C00000, 0x003FFFFF);

    const valid_id = try allocator.allocate();
    try std.testing.expect(allocator.isValid(valid_id));

    const invalid_id = 0x00400001;
    try std.testing.expect(!allocator.isValid(invalid_id));
}

test "resource allocator reset" {
    var allocator = ResourceAllocator.init(0x00400000, 0x001FFFFF);

    const id1 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400001), id1);

    allocator.reset();

    const id2 = try allocator.allocate();
    try std.testing.expectEqual(@as(u32, 0x00400001), id2);
}
