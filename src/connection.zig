const std = @import("std");

const MAX_DISPLAY_STRING_LEN = 256;
const DEFAULT_TCP_PORT_BASE = 6000;

pub const ConnectionError = error{
    InvalidDisplay,
    ConnectionRefused,
    Timeout,
} || std.posix.ConnectError || std.posix.SocketError;

pub const DisplaySpec = struct {
    protocol: Protocol,
    host: []const u8,
    display_num: u16,
    screen_num: u16,

    pub const Protocol = enum {
        tcp,
        unix,
    };

    pub fn parse(display: []const u8) !DisplaySpec {
        std.debug.assert(display.len <= MAX_DISPLAY_STRING_LEN);
        if (display.len == 0) return error.InvalidDisplay;

        var protocol: Protocol = .unix;
        var start_idx: usize = 0;

        if (std.mem.indexOf(u8, display, "://")) |proto_end| {
            const proto_str = display[0..proto_end];
            if (std.mem.eql(u8, proto_str, "tcp")) {
                protocol = .tcp;
            } else if (std.mem.eql(u8, proto_str, "unix")) {
                protocol = .unix;
            } else {
                return error.InvalidDisplay;
            }
            start_idx = proto_end + 3;
        }

        const remainder = display[start_idx..];
        const colon_idx = std.mem.indexOf(u8, remainder, ":") orelse
            return error.InvalidDisplay;

        const host = remainder[0..colon_idx];
        const after_colon = remainder[colon_idx + 1 ..];

        const dot_idx = std.mem.indexOf(u8, after_colon, ".");
        const display_str = if (dot_idx) |idx|
            after_colon[0..idx]
        else
            after_colon;

        const display_num = std.fmt.parseInt(u16, display_str, 10) catch
            return error.InvalidDisplay;

        const screen_num = if (dot_idx) |idx| blk: {
            const screen_str = after_colon[idx + 1 ..];
            break :blk std.fmt.parseInt(u16, screen_str, 10) catch
                return error.InvalidDisplay;
        } else 0;

        return DisplaySpec{
            .protocol = protocol,
            .host = host,
            .display_num = display_num,
            .screen_num = screen_num,
        };
    }
};

pub const Connection = struct {
    stream: std.net.Stream,
    protocol: DisplaySpec.Protocol,

    const Self = @This();

    pub fn connect(allocator: std.mem.Allocator, display: []const u8) !Self {
        std.debug.assert(display.len <= MAX_DISPLAY_STRING_LEN);

        const spec = try DisplaySpec.parse(display);

        const stream = switch (spec.protocol) {
            .tcp => blk: {
                const port = DEFAULT_TCP_PORT_BASE + spec.display_num;
                const address = try std.net.Address.parseIp(
                    if (spec.host.len == 0) "127.0.0.1" else spec.host,
                    port,
                );
                break :blk try std.net.tcpConnectToAddress(address);
            },
            .unix => blk: {
                const path = try std.fmt.allocPrint(
                    allocator,
                    "/tmp/.X11-unix/X{d}",
                    .{spec.display_num},
                );
                defer allocator.free(path);

                const address = try std.net.Address.initUnix(path);
                const socket = try std.posix.socket(
                    std.posix.AF.UNIX,
                    std.posix.SOCK.STREAM,
                    0,
                );
                errdefer std.posix.close(socket);

                try std.posix.connect(socket, &address.any, address.getOsSockLen());

                break :blk std.net.Stream{ .handle = socket };
            },
        };

        return Self{
            .stream = stream,
            .protocol = spec.protocol,
        };
    }

    pub fn close(self: *Self) void {
        self.stream.close();
    }

    pub fn reader(self: *Self) std.net.Stream.Reader {
        return self.stream.reader();
    }

    pub fn writer(self: *Self) std.net.Stream.Writer {
        return self.stream.writer();
    }

    pub fn writeAll(self: *Self, bytes: []const u8) !void {
        std.debug.assert(bytes.len <= 65536);
        try self.stream.writeAll(bytes);
    }

    pub fn readAll(self: *Self, buffer: []u8) !void {
        std.debug.assert(buffer.len <= 65536);
        try self.stream.reader().readNoEof(buffer);
    }
};

test "display spec parse unix" {
    const spec = try DisplaySpec.parse(":0");
    try std.testing.expectEqual(DisplaySpec.Protocol.unix, spec.protocol);
    try std.testing.expectEqualStrings("", spec.host);
    try std.testing.expectEqual(@as(u16, 0), spec.display_num);
    try std.testing.expectEqual(@as(u16, 0), spec.screen_num);
}

test "display spec parse unix with screen" {
    const spec = try DisplaySpec.parse(":0.1");
    try std.testing.expectEqual(DisplaySpec.Protocol.unix, spec.protocol);
    try std.testing.expectEqualStrings("", spec.host);
    try std.testing.expectEqual(@as(u16, 0), spec.display_num);
    try std.testing.expectEqual(@as(u16, 1), spec.screen_num);
}

test "display spec parse tcp" {
    const spec = try DisplaySpec.parse("tcp://localhost:0");
    try std.testing.expectEqual(DisplaySpec.Protocol.tcp, spec.protocol);
    try std.testing.expectEqualStrings("localhost", spec.host);
    try std.testing.expectEqual(@as(u16, 0), spec.display_num);
    try std.testing.expectEqual(@as(u16, 0), spec.screen_num);
}

test "display spec parse tcp with ip" {
    const spec = try DisplaySpec.parse("tcp://127.0.0.1:1.2");
    try std.testing.expectEqual(DisplaySpec.Protocol.tcp, spec.protocol);
    try std.testing.expectEqualStrings("127.0.0.1", spec.host);
    try std.testing.expectEqual(@as(u16, 1), spec.display_num);
    try std.testing.expectEqual(@as(u16, 2), spec.screen_num);
}

test "display spec parse invalid" {
    try std.testing.expectError(error.InvalidDisplay, DisplaySpec.parse(""));
    try std.testing.expectError(error.InvalidDisplay, DisplaySpec.parse("invalid"));
    try std.testing.expectError(error.InvalidDisplay, DisplaySpec.parse(":"));
    try std.testing.expectError(error.InvalidDisplay, DisplaySpec.parse(":abc"));
}
