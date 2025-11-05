const std = @import("std");

const MAX_AUTH_NAME_LEN = 256;
const MAX_AUTH_DATA_LEN = 256;
const XAUTHORITY_COOKIE_LEN = 16;

pub const AuthError = error{
    InvalidAuthFile,
    NoAuthEntry,
    InvalidCookie,
} || std.fs.File.OpenError || std.fs.File.ReadError;

pub const Auth = union(enum) {
    none: void,
    mit_magic_cookie: MitMagicCookie,

    pub const MitMagicCookie = struct {
        cookie: [XAUTHORITY_COOKIE_LEN]u8,

        pub fn fromBytes(bytes: []const u8) !MitMagicCookie {
            if (bytes.len != XAUTHORITY_COOKIE_LEN) {
                return error.InvalidCookie;
            }

            var cookie: [XAUTHORITY_COOKIE_LEN]u8 = undefined;
            @memcpy(&cookie, bytes);

            return MitMagicCookie{ .cookie = cookie };
        }

        pub fn fromXauthority(allocator: std.mem.Allocator, display: u16) !MitMagicCookie {
            const home = std.posix.getenv("HOME") orelse return error.NoAuthEntry;

            const path = try std.fmt.allocPrint(
                allocator,
                "{s}/.Xauthority",
                .{home},
            );
            defer allocator.free(path);

            const file = std.fs.openFileAbsolute(path, .{}) catch |err| {
                return if (err == error.FileNotFound) error.NoAuthEntry else err;
            };
            defer file.close();

            return try parseXauthority(file, display);
        }

        fn parseXauthority(file: std.fs.File, display: u16) !MitMagicCookie {
            var buf_reader = std.io.bufferedReader(file.reader());
            const reader = buf_reader.reader();

            const MAX_ENTRIES = 100;
            var entry_count: usize = 0;

            while (entry_count < MAX_ENTRIES) : (entry_count += 1) {
                const family = reader.readInt(u16, .big) catch |err| {
                    return if (err == error.EndOfStream) error.NoAuthEntry else err;
                };

                const address_len = try reader.readInt(u16, .big);
                std.debug.assert(address_len <= MAX_AUTH_NAME_LEN);
                var address_buf: [MAX_AUTH_NAME_LEN]u8 = undefined;
                if (address_len > 0) {
                    try reader.readNoEof(address_buf[0..address_len]);
                }

                const number_len = try reader.readInt(u16, .big);
                std.debug.assert(number_len <= 16);
                var number_buf: [16]u8 = undefined;
                if (number_len > 0) {
                    try reader.readNoEof(number_buf[0..number_len]);
                }

                const entry_display = if (number_len > 0)
                    std.fmt.parseInt(u16, number_buf[0..number_len], 10) catch 0
                else
                    0;

                const name_len = try reader.readInt(u16, .big);
                std.debug.assert(name_len <= MAX_AUTH_NAME_LEN);
                var name_buf: [MAX_AUTH_NAME_LEN]u8 = undefined;
                if (name_len > 0) {
                    try reader.readNoEof(name_buf[0..name_len]);
                }

                const data_len = try reader.readInt(u16, .big);
                std.debug.assert(data_len <= MAX_AUTH_DATA_LEN);
                var data_buf: [MAX_AUTH_DATA_LEN]u8 = undefined;
                if (data_len > 0) {
                    try reader.readNoEof(data_buf[0..data_len]);
                }

                if (family == 256 and
                    entry_display == display and
                    name_len == 18 and
                    std.mem.eql(u8, name_buf[0..18], "MIT-MAGIC-COOKIE-1") and
                    data_len == XAUTHORITY_COOKIE_LEN)
                {
                    return try MitMagicCookie.fromBytes(data_buf[0..XAUTHORITY_COOKIE_LEN]);
                }
            }

            return error.NoAuthEntry;
        }
    };

    pub fn getName(self: *const Auth) []const u8 {
        return switch (self.*) {
            .none => "",
            .mit_magic_cookie => "MIT-MAGIC-COOKIE-1",
        };
    }

    pub fn getData(self: *const Auth) []const u8 {
        return switch (self.*) {
            .none => "",
            .mit_magic_cookie => |*cookie| &cookie.cookie,
        };
    }
};

test "mit magic cookie from bytes" {
    const cookie_bytes = [_]u8{0x01} ** 16;
    const cookie = try Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    try std.testing.expectEqualSlices(u8, &cookie_bytes, &cookie.cookie);
}

test "mit magic cookie invalid length" {
    const cookie_bytes = [_]u8{0x01} ** 15;
    try std.testing.expectError(
        error.InvalidCookie,
        Auth.MitMagicCookie.fromBytes(&cookie_bytes),
    );
}

test "auth get name and data" {
    const cookie_bytes = [_]u8{0x42} ** 16;
    const cookie = try Auth.MitMagicCookie.fromBytes(&cookie_bytes);
    const auth = Auth{ .mit_magic_cookie = cookie };

    try std.testing.expectEqualStrings("MIT-MAGIC-COOKIE-1", (&auth).getName());
    try std.testing.expectEqualSlices(u8, &cookie_bytes, (&auth).getData());
}

test "auth none" {
    const auth = Auth{ .none = {} };
    try std.testing.expectEqualStrings("", (&auth).getName());
    try std.testing.expectEqualSlices(u8, "", (&auth).getData());
}
