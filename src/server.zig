const std = @import("std");
const protocol = @import("protocol.zig");
const wire = @import("wire.zig");
const connection = @import("connection.zig");

const Connection = connection.Connection;
const X11Error = protocol.X11Error;
const Serializer = wire.Serializer;

const MAX_CLIENTS = 256;

pub fn MessageDispatcher(comptime Context: type) type {
    return struct {
        const DispatchFn = *const fn (*Context, []const u8) X11Error!void;
        const dispatch_table: [256]?DispatchFn = buildDispatchTable();

        fn buildDispatchTable() [256]?DispatchFn {
            var table: [256]?DispatchFn = [_]?DispatchFn{null} ** 256;

            if (@hasDecl(Context, "handleCreateWindow")) {
                table[@intFromEnum(protocol.CoreOpcode.CreateWindow)] = handleCreateWindow;
            }
            if (@hasDecl(Context, "handleMapWindow")) {
                table[@intFromEnum(protocol.CoreOpcode.MapWindow)] = handleMapWindow;
            }
            if (@hasDecl(Context, "handleGetGeometry")) {
                table[@intFromEnum(protocol.CoreOpcode.GetGeometry)] = handleGetGeometry;
            }

            return table;
        }

        pub fn dispatch(ctx: *Context, opcode: u8, data: []const u8) !void {
            std.debug.assert(data.len <= 65536);

            const handler = dispatch_table[opcode] orelse
                return error.UnknownOpcode;

            try handler(ctx, data);
        }

        fn handleCreateWindow(ctx: *Context, data: []const u8) !void {
            std.debug.assert(data.len >= @sizeOf(protocol.Request.CreateWindow));

            const req = std.mem.bytesToValue(protocol.Request.CreateWindow, data[0..@sizeOf(protocol.Request.CreateWindow)]);

            try ctx.handleCreateWindow(req);
        }

        fn handleMapWindow(ctx: *Context, data: []const u8) !void {
            std.debug.assert(data.len >= @sizeOf(protocol.Request.MapWindow));

            const req = std.mem.bytesToValue(protocol.Request.MapWindow, data[0..@sizeOf(protocol.Request.MapWindow)]);

            try ctx.handleMapWindow(req);
        }

        fn handleGetGeometry(ctx: *Context, data: []const u8) !void {
            std.debug.assert(data.len >= @sizeOf(protocol.Request.GetGeometry));

            const req = std.mem.bytesToValue(protocol.Request.GetGeometry, data[0..@sizeOf(protocol.Request.GetGeometry)]);

            try ctx.handleGetGeometry(req);
        }
    };
}

pub const ServerProtocol = struct {
    allocator: std.mem.Allocator,
    conn: Connection,
    endian: std.builtin.Endian,

    const Self = @This();

    pub fn init(
        allocator: std.mem.Allocator,
        conn: Connection,
        endian: std.builtin.Endian,
    ) Self {
        return Self{
            .allocator = allocator,
            .conn = conn,
            .endian = endian,
        };
    }

    pub fn deinit(self: *Self) void {
        self.conn.close();
    }

    pub fn sendReply(self: *Self, seq: u16, comptime T: type, reply: T) !void {
        std.debug.assert(@hasField(T, "reply_type"));
        std.debug.assert(@hasField(T, "sequence"));

        var buf: [8192]u8 = undefined;
        var fbs = std.io.fixedBufferStream(&buf);

        var serializer = Serializer(
            @TypeOf(fbs.reader()),
            @TypeOf(fbs.writer()),
        ).init(fbs.reader(), fbs.writer(), self.endian);

        var reply_with_seq = reply;
        @field(reply_with_seq, "sequence") = seq;

        try serializer.write(T, reply_with_seq);

        const written = fbs.getWritten();
        std.debug.assert(written.len <= 8192);
        try self.conn.writeAll(written);
    }

    pub fn sendEvent(self: *Self, comptime T: type, event: T) !void {
        std.debug.assert(@hasField(T, "code"));
        std.debug.assert(@sizeOf(T) == 32);

        var buf: [32]u8 = undefined;
        var fbs = std.io.fixedBufferStream(&buf);

        var serializer = Serializer(
            @TypeOf(fbs.reader()),
            @TypeOf(fbs.writer()),
        ).init(fbs.reader(), fbs.writer(), self.endian);

        try serializer.write(T, event);
        try self.conn.writeAll(&buf);
    }

    pub fn sendError(self: *Self, error_info: protocol.ErrorInfo) !void {
        var buf: [32]u8 = undefined;
        var fbs = std.io.fixedBufferStream(&buf);

        var serializer = Serializer(
            @TypeOf(fbs.reader()),
            @TypeOf(fbs.writer()),
        ).init(fbs.reader(), fbs.writer(), self.endian);

        try serializer.write(protocol.ErrorInfo, error_info);
        try self.conn.writeAll(&buf);
    }

    pub fn readRequest(self: *Self) !struct { opcode: u8, data: [4096]u8, len: usize } {
        const reader = self.conn.reader();

        var header: [4]u8 = undefined;
        try reader.readNoEof(&header);

        const opcode = header[0];
        const length = std.mem.readInt(u16, header[2..4], self.endian);
        const data_len = @as(usize, length) * 4;

        std.debug.assert(data_len <= 4096);

        var data: [4096]u8 = undefined;
        @memcpy(data[0..4], &header);

        if (data_len > 4) {
            try reader.readNoEof(data[4..data_len]);
        }

        return .{
            .opcode = opcode,
            .data = data,
            .len = data_len,
        };
    }
};

test "message dispatcher" {
    const TestContext = struct {
        create_window_called: bool = false,
        map_window_called: bool = false,

        pub fn handleCreateWindow(self: *@This(), req: protocol.Request.CreateWindow) !void {
            _ = req;
            self.create_window_called = true;
        }

        pub fn handleMapWindow(self: *@This(), req: protocol.Request.MapWindow) !void {
            _ = req;
            self.map_window_called = true;
        }
    };

    const Dispatcher = MessageDispatcher(TestContext);

    var ctx = TestContext{};

    const create_req = protocol.Request.CreateWindow{
        .depth = 24,
        .length = 8,
        .wid = 0x123,
        .parent = 0x456,
        .x = 0,
        .y = 0,
        .width = 640,
        .height = 480,
        .border_width = 1,
        .class = .InputOutput,
        .visual = 0,
        .value_mask = 0,
    };

    const data = std.mem.asBytes(&create_req);
    try Dispatcher.dispatch(&ctx, @intFromEnum(protocol.CoreOpcode.CreateWindow), data);

    try std.testing.expect(ctx.create_window_called);
    try std.testing.expect(!ctx.map_window_called);
}

test "dispatch unknown opcode" {
    const TestContext = struct {};
    const Dispatcher = MessageDispatcher(TestContext);

    var ctx = TestContext{};
    var dummy_data: [8]u8 = undefined;

    try std.testing.expectError(
        error.UnknownOpcode,
        Dispatcher.dispatch(&ctx, 200, &dummy_data),
    );
}
