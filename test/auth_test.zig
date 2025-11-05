const std = @import("std");
const x11 = @import("x11_protocol_zig");

test "mit magic cookie from bytes valid" {
    const cookie_bytes = [_]u8{
        0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08,
        0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F, 0x10,
    };

    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    try std.testing.expectEqualSlices(u8, &cookie_bytes, &cookie.cookie);
}

test "mit magic cookie from bytes invalid length short" {
    const cookie_bytes = [_]u8{0x01} ** 15;
    try std.testing.expectError(
        error.InvalidCookie,
        x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes),
    );
}

test "mit magic cookie from bytes invalid length long" {
    const cookie_bytes = [_]u8{0x01} ** 17;
    try std.testing.expectError(
        error.InvalidCookie,
        x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes),
    );
}

test "auth none get name" {
    const auth = x11.auth.Auth{ .none = {} };
    const name = (&auth).getName();
    try std.testing.expectEqualStrings("", name);
}

test "auth none get data" {
    const auth = x11.auth.Auth{ .none = {} };
    const data = (&auth).getData();
    try std.testing.expectEqualSlices(u8, "", data);
}

test "auth mit magic cookie get name" {
    const cookie_bytes = [_]u8{0x42} ** 16;
    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    const auth = x11.auth.Auth{ .mit_magic_cookie = cookie };

    const name = (&auth).getName();
    try std.testing.expectEqualStrings("MIT-MAGIC-COOKIE-1", name);
}

test "auth mit magic cookie get data" {
    const cookie_bytes = [_]u8{0x42} ** 16;
    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    const auth = x11.auth.Auth{ .mit_magic_cookie = cookie };

    const data = (&auth).getData();
    try std.testing.expectEqualSlices(u8, &cookie_bytes, data);
}

test "auth mit magic cookie all zeros" {
    const cookie_bytes = [_]u8{0x00} ** 16;
    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    const auth = x11.auth.Auth{ .mit_magic_cookie = cookie };

    try std.testing.expectEqualSlices(u8, &cookie_bytes, (&auth).getData());
}

test "auth mit magic cookie all ones" {
    const cookie_bytes = [_]u8{0xFF} ** 16;
    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    const auth = x11.auth.Auth{ .mit_magic_cookie = cookie };

    try std.testing.expectEqualSlices(u8, &cookie_bytes, (&auth).getData());
}

test "auth mit magic cookie different patterns" {
    const patterns = [_][16]u8{
        [_]u8{ 0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF },
        [_]u8{ 0xDE, 0xAD, 0xBE, 0xEF, 0xCA, 0xFE, 0xBA, 0xBE, 0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF },
        [_]u8{ 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D, 0xF0, 0x0D },
    };

    for (patterns) |pattern| {
        const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&pattern);
        const auth = x11.auth.Auth{ .mit_magic_cookie = cookie };
        try std.testing.expectEqualSlices(u8, &pattern, (&auth).getData());
    }
}

test "auth type switching" {
    const cookie_bytes = [_]u8{0x42} ** 16;
    const cookie = try x11.auth.Auth.MitMagicCookie.fromBytes(&cookie_bytes);

    const auth_none = x11.auth.Auth{ .none = {} };
    const auth_cookie = x11.auth.Auth{ .mit_magic_cookie = cookie };

    try std.testing.expectEqualStrings("", (&auth_none).getName());
    try std.testing.expectEqualStrings("MIT-MAGIC-COOKIE-1", (&auth_cookie).getName());

    try std.testing.expectEqual(@as(usize, 0), (&auth_none).getData().len);
    try std.testing.expectEqual(@as(usize, 16), (&auth_cookie).getData().len);
}
