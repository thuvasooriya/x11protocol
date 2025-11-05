const std = @import("std");
const protocol = @import("protocol");
const testing = std.testing;

const MockX11Server = struct {
    socket_path: []const u8,
    server_fd: std.posix.socket_t,
    client_fd: ?std.posix.socket_t = null,
    allocator: std.mem.Allocator,
    resource_id_base: u32 = 0x00c00000,
    resource_id_mask: u32 = 0x003fffff,
    root_window: u32 = 0x00000291,
    root_visual: u32 = 0x00000021,

    pub fn init(allocator: std.mem.Allocator) !*MockX11Server {
        const server = try allocator.create(MockX11Server);
        errdefer allocator.destroy(server);

        const socket_path = try std.fmt.allocPrint(
            allocator,
            "/tmp/x11-mock-{d}.sock",
            .{std.time.milliTimestamp()},
        );
        errdefer allocator.free(socket_path);

        const fd = try std.posix.socket(
            std.posix.AF.UNIX,
            std.posix.SOCK.STREAM,
            0,
        );
        errdefer std.posix.close(fd);

        var addr: std.posix.sockaddr.un = .{
            .family = std.posix.AF.UNIX,
            .path = undefined,
        };
        @memcpy(addr.path[0..socket_path.len], socket_path);
        addr.path[socket_path.len] = 0;

        std.posix.unlink(socket_path) catch {};

        try std.posix.bind(fd, @ptrCast(&addr), @sizeOf(@TypeOf(addr)));
        try std.posix.listen(fd, 1);

        server.* = .{
            .socket_path = socket_path,
            .server_fd = fd,
            .allocator = allocator,
        };

        return server;
    }

    pub fn deinit(self: *MockX11Server) void {
        if (self.client_fd) |fd| {
            std.posix.close(fd);
        }
        std.posix.close(self.server_fd);
        std.posix.unlink(self.socket_path) catch {};
        self.allocator.free(self.socket_path);
        self.allocator.destroy(self);
    }

    pub fn acceptConnection(self: *MockX11Server) !void {
        var addr: std.posix.sockaddr = undefined;
        var addr_len: std.posix.socklen_t = @sizeOf(@TypeOf(addr));
        const client_fd = try std.posix.accept(self.server_fd, &addr, &addr_len, 0);
        self.client_fd = client_fd;
    }

    pub fn handleSetupRequest(self: *MockX11Server) !void {
        const fd = self.client_fd orelse return error.NoConnection;

        var setup_req: protocol.Protocol.SetupRequest = undefined;
        _ = try std.posix.read(fd, std.mem.asBytes(&setup_req));

        try testing.expectEqual(protocol.Protocol.MAGIC_BYTE_ORDER_LSB, setup_req.byte_order);
        try testing.expectEqual(protocol.Protocol.PROTOCOL_MAJOR_VERSION, setup_req.protocol_major);

        var response_buf: [512]u8 = undefined;
        const response_header = protocol.Protocol.SetupResponse{
            .status = 1,
            .protocol_major = 11,
            .protocol_minor = 0,
            .length = 100,
        };

        @memcpy(response_buf[0..@sizeOf(protocol.Protocol.SetupResponse)], std.mem.asBytes(&response_header));

        var offset: usize = @sizeOf(protocol.Protocol.SetupResponse);

        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x00100000, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], self.resource_id_base, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], self.resource_id_mask, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x00000000, .little);
        offset += 4;

        const vendor = "MockX11";
        std.mem.writeInt(u16, response_buf[offset..][0..2], @as(u16, @intCast(vendor.len)), .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 0x0001, .little);
        offset += 2;
        response_buf[offset] = 1;
        offset += 1;
        response_buf[offset] = 8;
        offset += 1;
        response_buf[offset] = 0;
        offset += 1;
        response_buf[offset] = 24;
        offset += 1;

        for (0..8) |_| {
            response_buf[offset] = 0;
            offset += 1;
        }

        @memcpy(response_buf[offset..][0..vendor.len], vendor);
        offset += vendor.len;
        while (offset % 4 != 0) : (offset += 1) {
            response_buf[offset] = 0;
        }

        response_buf[offset] = 32;
        offset += 1;
        response_buf[offset] = 24;
        offset += 1;
        response_buf[offset] = 32;
        offset += 1;
        for (0..5) |_| {
            response_buf[offset] = 0;
            offset += 1;
        }

        std.mem.writeInt(u32, response_buf[offset..][0..4], self.root_window, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0xffffffff, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x00000000, .little);
        offset += 4;

        std.mem.writeInt(u16, response_buf[offset..][0..2], 0, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 0, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1920, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1080, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1920, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1080, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1, .little);
        offset += 2;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1, .little);
        offset += 2;

        response_buf[offset] = 1;
        offset += 1;
        response_buf[offset] = 0;
        offset += 1;
        std.mem.writeInt(u16, response_buf[offset..][0..2], 1, .little);
        offset += 2;
        std.mem.writeInt(u32, response_buf[offset..][0..4], self.root_visual, .little);
        offset += 4;

        std.mem.writeInt(u32, response_buf[offset..][0..4], self.root_visual, .little);
        offset += 4;
        response_buf[offset] = 4;
        offset += 1;
        response_buf[offset] = 8;
        offset += 1;
        response_buf[offset] = 8;
        offset += 1;
        response_buf[offset] = 8;
        offset += 1;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 256, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x00ff0000, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x0000ff00, .little);
        offset += 4;
        std.mem.writeInt(u32, response_buf[offset..][0..4], 0x000000ff, .little);
        offset += 4;

        const total_len = @sizeOf(protocol.Protocol.SetupResponse) + response_header.length * 4;
        _ = try std.posix.write(fd, response_buf[0..total_len]);
    }

    pub fn readRequest(self: *MockX11Server, buf: []u8) !usize {
        const fd = self.client_fd orelse return error.NoConnection;
        return try std.posix.read(fd, buf);
    }

    pub fn sendEvent(self: *MockX11Server, event: anytype) !void {
        const fd = self.client_fd orelse return error.NoConnection;
        _ = try std.posix.write(fd, std.mem.asBytes(&event));
    }

    pub fn sendError(self: *MockX11Server, error_code: u8, sequence: u16) !void {
        const fd = self.client_fd orelse return error.NoConnection;
        var error_packet: [32]u8 = std.mem.zeroes([32]u8);
        error_packet[0] = 0;
        error_packet[1] = error_code;
        std.mem.writeInt(u16, error_packet[2..4], sequence, .little);
        _ = try std.posix.write(fd, &error_packet);
    }
};

const MockClient = struct {
    socket_path: []const u8,
    fd: std.posix.socket_t,
    resource_id_base: u32 = 0,
    resource_id_mask: u32 = 0,
    root_window: u32 = 0,
    root_visual: u32 = 0,
    allocator: std.mem.Allocator,

    pub fn connect(allocator: std.mem.Allocator, socket_path: []const u8) !*MockClient {
        const client = try allocator.create(MockClient);
        errdefer allocator.destroy(client);

        const fd = try std.posix.socket(
            std.posix.AF.UNIX,
            std.posix.SOCK.STREAM,
            0,
        );
        errdefer std.posix.close(fd);

        var addr: std.posix.sockaddr.un = .{
            .family = std.posix.AF.UNIX,
            .path = undefined,
        };
        @memcpy(addr.path[0..socket_path.len], socket_path);
        addr.path[socket_path.len] = 0;

        try std.posix.connect(fd, @ptrCast(&addr), @sizeOf(@TypeOf(addr)));

        client.* = .{
            .socket_path = socket_path,
            .fd = fd,
            .allocator = allocator,
        };

        return client;
    }

    pub fn deinit(self: *MockClient) void {
        std.posix.close(self.fd);
        self.allocator.destroy(self);
    }

    pub fn sendSetupRequest(self: *MockClient) !void {
        const setup_req = protocol.Protocol.SetupRequest{
            .byte_order = protocol.Protocol.MAGIC_BYTE_ORDER_LSB,
            .protocol_major = protocol.Protocol.PROTOCOL_MAJOR_VERSION,
            .protocol_minor = protocol.Protocol.PROTOCOL_MINOR_VERSION,
            .auth_proto_name_len = 0,
            .auth_proto_data_len = 0,
        };

        _ = try std.posix.write(self.fd, std.mem.asBytes(&setup_req));
    }

    pub fn receiveSetupResponse(self: *MockClient) !void {
        var response_header: protocol.Protocol.SetupResponse = undefined;
        _ = try std.posix.read(self.fd, std.mem.asBytes(&response_header));

        try testing.expectEqual(@as(u8, 1), response_header.status);

        const additional_bytes = response_header.length * 4;
        const setup_data = try self.allocator.alloc(u8, additional_bytes);
        defer self.allocator.free(setup_data);

        _ = try std.posix.read(self.fd, setup_data);

        self.resource_id_base = std.mem.readInt(u32, setup_data[4..8], .little);
        self.resource_id_mask = std.mem.readInt(u32, setup_data[8..12], .little);

        const vendor_len = std.mem.readInt(u16, setup_data[16..18], .little);
        const num_formats = setup_data[21];

        var offset: usize = 32;
        offset += ((vendor_len + 3) / 4) * 4;
        offset += @as(usize, num_formats) * 8;

        self.root_window = std.mem.readInt(u32, setup_data[offset..][0..4], .little);
        self.root_visual = std.mem.readInt(u32, setup_data[offset + 32 ..][0..4], .little);
    }

    pub fn sendRequest(self: *MockClient, request: anytype) !void {
        _ = try std.posix.write(self.fd, std.mem.asBytes(&request));
    }

    pub fn readEvent(self: *MockClient, buf: []u8) !usize {
        return try std.posix.read(self.fd, buf);
    }
};

test "connection handshake" {
    const allocator = testing.allocator;

    const server = try MockX11Server.init(allocator);
    defer server.deinit();

    const accept_thread = try std.Thread.spawn(.{}, struct {
        fn run(srv: *MockX11Server) !void {
            try srv.acceptConnection();
            try srv.handleSetupRequest();
        }
    }.run, .{server});

    std.time.sleep(10 * std.time.ns_per_ms);

    const client = try MockClient.connect(allocator, server.socket_path);
    defer client.deinit();

    try client.sendSetupRequest();
    try client.receiveSetupResponse();

    accept_thread.join();

    try testing.expect(client.resource_id_base != 0);
    try testing.expect(client.resource_id_mask != 0);
    try testing.expect(client.root_window != 0);
    try testing.expect(client.root_visual != 0);
}

test "create and map window" {
    const allocator = testing.allocator;

    const server = try MockX11Server.init(allocator);
    defer server.deinit();

    const server_thread = try std.Thread.spawn(.{}, struct {
        fn run(srv: *MockX11Server) !void {
            try srv.acceptConnection();
            try srv.handleSetupRequest();

            var req_buf: [1024]u8 = undefined;

            const create_len = try srv.readRequest(&req_buf);
            try testing.expectEqual(@as(usize, 36), create_len);
            const create_req: *const protocol.Request.CreateWindow = @ptrCast(@alignCast(&req_buf[0]));
            try testing.expectEqual(protocol.CoreOpcode.CreateWindow, create_req.opcode);

            const map_len = try srv.readRequest(&req_buf);
            try testing.expectEqual(@as(usize, 8), map_len);
            const map_req: *const protocol.Request.MapWindow = @ptrCast(@alignCast(&req_buf[0]));
            try testing.expectEqual(protocol.CoreOpcode.MapWindow, map_req.opcode);

            const map_event = protocol.Event.MapNotify{
                .event = create_req.parent,
                .window = create_req.wid,
                .override_redirect = false,
            };
            try srv.sendEvent(map_event);
        }
    }.run, .{server});

    std.time.sleep(10 * std.time.ns_per_ms);

    const client = try MockClient.connect(allocator, server.socket_path);
    defer client.deinit();

    try client.sendSetupRequest();
    try client.receiveSetupResponse();

    const window_id = client.resource_id_base | 1;

    const event_mask = protocol.EventMask{
        .structure_notify = true,
    };

    const cw_mask = protocol.CWMask{
        .event_mask = true,
    };

    var create_buf: [32 + 4]u8 = undefined;
    const create_window = protocol.Request.CreateWindow{
        .depth = 24,
        .length = 9,
        .wid = window_id,
        .parent = client.root_window,
        .x = 100,
        .y = 100,
        .width = 400,
        .height = 300,
        .border_width = 1,
        .class = .InputOutput,
        .visual = client.root_visual,
        .value_mask = @bitCast(cw_mask),
    };

    @memcpy(create_buf[0..32], std.mem.asBytes(&create_window));
    std.mem.writeInt(u32, create_buf[32..36], @bitCast(event_mask), .little);
    _ = try std.posix.write(client.fd, &create_buf);

    const map_window = protocol.Request.MapWindow{
        .window = window_id,
    };
    try client.sendRequest(map_window);

    var event_buf: [32]u8 = undefined;
    const event_len = try client.readEvent(&event_buf);
    try testing.expectEqual(@as(usize, 32), event_len);

    const event_code = event_buf[0] & 0x7F;
    try testing.expectEqual(@intFromEnum(protocol.EventCode.MapNotify), event_code);

    server_thread.join();
}

test "error handling" {
    const allocator = testing.allocator;

    const server = try MockX11Server.init(allocator);
    defer server.deinit();

    const server_thread = try std.Thread.spawn(.{}, struct {
        fn run(srv: *MockX11Server) !void {
            try srv.acceptConnection();
            try srv.handleSetupRequest();

            var req_buf: [1024]u8 = undefined;
            _ = try srv.readRequest(&req_buf);

            try srv.sendError(@intFromEnum(protocol.ErrorCode.BadWindow), 1);
        }
    }.run, .{server});

    std.time.sleep(10 * std.time.ns_per_ms);

    const client = try MockClient.connect(allocator, server.socket_path);
    defer client.deinit();

    try client.sendSetupRequest();
    try client.receiveSetupResponse();

    const map_window = protocol.Request.MapWindow{
        .window = 0xdeadbeef,
    };
    try client.sendRequest(map_window);

    var error_buf: [32]u8 = undefined;
    const error_len = try client.readEvent(&error_buf);
    try testing.expectEqual(@as(usize, 32), error_len);

    try testing.expectEqual(@as(u8, 0), error_buf[0]);
    try testing.expectEqual(@intFromEnum(protocol.ErrorCode.BadWindow), error_buf[1]);
    try testing.expectEqual(@as(u16, 1), std.mem.readInt(u16, error_buf[2..4], .little));

    server_thread.join();
}

test "property operations" {
    const allocator = testing.allocator;

    const server = try MockX11Server.init(allocator);
    defer server.deinit();

    const server_thread = try std.Thread.spawn(.{}, struct {
        fn run(srv: *MockX11Server) !void {
            try srv.acceptConnection();
            try srv.handleSetupRequest();

            var req_buf: [1024]u8 = undefined;

            const change_len = try srv.readRequest(&req_buf);
            try testing.expect(change_len >= 24);
            const change_req: *const protocol.Request.ChangeProperty = @ptrCast(@alignCast(&req_buf[0]));
            try testing.expectEqual(protocol.CoreOpcode.ChangeProperty, change_req.opcode);
            try testing.expectEqual(protocol.PropertyMode.Replace, change_req.mode);
            try testing.expectEqual(@as(u8, 8), change_req.format);

            const property_event = protocol.Event.PropertyNotify{
                .window = change_req.window,
                .atom = change_req.property,
                .time = 12345,
                .state = 0,
            };
            try srv.sendEvent(property_event);
        }
    }.run, .{server});

    std.time.sleep(10 * std.time.ns_per_ms);

    const client = try MockClient.connect(allocator, server.socket_path);
    defer client.deinit();

    try client.sendSetupRequest();
    try client.receiveSetupResponse();

    const window_id = client.resource_id_base | 1;
    const property_atom: u32 = 39;
    const type_atom: u32 = 31;
    const data = "TestProperty";

    var prop_buf: [24 + 12]u8 = undefined;
    const change_prop = protocol.Request.ChangeProperty{
        .mode = .Replace,
        .length = @intCast(6 + (data.len + 3) / 4),
        .window = window_id,
        .property = property_atom,
        .type = type_atom,
        .format = 8,
        .data_len = @intCast(data.len),
    };

    @memcpy(prop_buf[0..24], std.mem.asBytes(&change_prop));
    @memcpy(prop_buf[24..][0..data.len], data);
    _ = try std.posix.write(client.fd, prop_buf[0 .. 24 + ((data.len + 3) / 4) * 4]);

    var event_buf: [32]u8 = undefined;
    const event_len = try client.readEvent(&event_buf);
    try testing.expectEqual(@as(usize, 32), event_len);

    const event_code = event_buf[0] & 0x7F;
    try testing.expectEqual(@intFromEnum(protocol.EventCode.PropertyNotify), event_code);

    server_thread.join();
}

test "resource ID generation" {
    const allocator = testing.allocator;

    const server = try MockX11Server.init(allocator);
    defer server.deinit();

    const accept_thread = try std.Thread.spawn(.{}, struct {
        fn run(srv: *MockX11Server) !void {
            try srv.acceptConnection();
            try srv.handleSetupRequest();
        }
    }.run, .{server});

    std.time.sleep(10 * std.time.ns_per_ms);

    const client = try MockClient.connect(allocator, server.socket_path);
    defer client.deinit();

    try client.sendSetupRequest();
    try client.receiveSetupResponse();

    accept_thread.join();

    const id1 = client.resource_id_base | 1;
    const id2 = client.resource_id_base | 2;
    const id3 = client.resource_id_base | 3;

    try testing.expect(id1 != id2);
    try testing.expect(id2 != id3);
    try testing.expect((id1 & client.resource_id_mask) == 1);
    try testing.expect((id2 & client.resource_id_mask) == 2);
    try testing.expect((id3 & client.resource_id_mask) == 3);
}
