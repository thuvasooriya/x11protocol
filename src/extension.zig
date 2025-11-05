const std = @import("std");

pub const ExtensionInfo = struct {
    name: []const u8,
    major_opcode: u8,
    first_event: u8,
    first_error: u8,
};

pub fn Protocol(comptime extensions: []const type) type {
    return struct {
        pub const Extensions = blk: {
            var ext_list: [extensions.len]ExtensionInfo = undefined;
            for (extensions, 0..) |Ext, i| {
                ext_list[i] = .{
                    .name = Ext.name,
                    .major_opcode = 128 + @as(u8, @intCast(i)),
                    .first_event = 64 + @as(u8, @intCast(i * 8)),
                    .first_error = 128 + @as(u8, @intCast(i)),
                };
            }
            break :blk ext_list;
        };

        pub fn getExtension(comptime name: []const u8) ?ExtensionInfo {
            inline for (Extensions) |ext| {
                if (comptime std.mem.eql(u8, ext.name, name)) {
                    return ext;
                }
            }
            return null;
        }

        pub fn getExtensionByOpcode(major_opcode: u8) ?ExtensionInfo {
            for (Extensions) |ext| {
                if (ext.major_opcode == major_opcode) {
                    return ext;
                }
            }
            return null;
        }
    };
}

pub const RENDER = @import("extensions/render.zig");
pub const RANDR = @import("extensions/randr.zig");
pub const XFIXES = @import("extensions/xfixes.zig");
pub const DAMAGE = @import("extensions/damage.zig");
pub const SHAPE = @import("extensions/shape.zig");
pub const COMPOSITE = @import("extensions/composite.zig");
pub const XINPUT2 = @import("extensions/xinput2.zig");
pub const GLX = @import("extensions/glx.zig");
pub const XKB = @import("extensions/xkb.zig");
pub const SYNC = @import("extensions/sync.zig");
pub const MIT_SHM = @import("extensions/mit_shm.zig");
pub const XTEST = @import("extensions/xtest.zig");
pub const DPMS = @import("extensions/dpms.zig");
pub const XVIDEO = @import("extensions/xvideo.zig");
pub const DRI2 = @import("extensions/dri2.zig");

test "protocol with no extensions" {
    const P = Protocol(&.{});
    try std.testing.expectEqual(@as(usize, 0), P.Extensions.len);
    try std.testing.expectEqual(@as(?ExtensionInfo, null), P.getExtension("TEST"));
}

test "protocol with single extension" {
    const TestExt = struct {
        pub const name = "TEST-EXTENSION";
    };

    const P = Protocol(&.{TestExt});

    try std.testing.expectEqual(@as(usize, 1), P.Extensions.len);

    const ext = P.getExtension("TEST-EXTENSION");
    try std.testing.expect(ext != null);
    try std.testing.expectEqualStrings("TEST-EXTENSION", ext.?.name);
    try std.testing.expectEqual(@as(u8, 128), ext.?.major_opcode);
}

test "protocol with multiple extensions" {
    const Ext1 = struct {
        pub const name = "EXTENSION-1";
    };
    const Ext2 = struct {
        pub const name = "EXTENSION-2";
    };
    const Ext3 = struct {
        pub const name = "EXTENSION-3";
    };

    const P = Protocol(&.{ Ext1, Ext2, Ext3 });

    try std.testing.expectEqual(@as(usize, 3), P.Extensions.len);

    const ext1 = P.getExtension("EXTENSION-1");
    try std.testing.expect(ext1 != null);
    try std.testing.expectEqual(@as(u8, 128), ext1.?.major_opcode);

    const ext2 = P.getExtension("EXTENSION-2");
    try std.testing.expect(ext2 != null);
    try std.testing.expectEqual(@as(u8, 129), ext2.?.major_opcode);

    const ext3 = P.getExtension("EXTENSION-3");
    try std.testing.expect(ext3 != null);
    try std.testing.expectEqual(@as(u8, 130), ext3.?.major_opcode);
}

test "get extension by opcode" {
    const Ext1 = struct {
        pub const name = "EXT-A";
    };
    const Ext2 = struct {
        pub const name = "EXT-B";
    };

    const P = Protocol(&.{ Ext1, Ext2 });

    const ext1 = P.getExtensionByOpcode(128);
    try std.testing.expect(ext1 != null);
    try std.testing.expectEqualStrings("EXT-A", ext1.?.name);

    const ext2 = P.getExtensionByOpcode(129);
    try std.testing.expect(ext2 != null);
    try std.testing.expectEqualStrings("EXT-B", ext2.?.name);

    const no_ext = P.getExtensionByOpcode(255);
    try std.testing.expectEqual(@as(?ExtensionInfo, null), no_ext);
}
