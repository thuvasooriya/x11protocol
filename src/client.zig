const std = @import("std");
const protocol = @import("protocol.zig");
const wire = @import("wire.zig");
const connection = @import("connection.zig");
const auth = @import("auth.zig");
const resource = @import("resource.zig");

const Connection = connection.Connection;
const Auth = auth.Auth;
const ResourceAllocator = resource.ResourceAllocator;
const X11Error = protocol.X11Error;
const Serializer = wire.Serializer;

const MAX_PENDING_REPLIES = 256;
const SETUP_BUFFER_SIZE = 4096;

pub const ClientProtocol = struct {
    allocator: std.mem.Allocator,
    conn: Connection,
    sequence: u16,
    resource_base: u32,
    resource_mask: u32,
    resources: ResourceAllocator,
    endian: std.builtin.Endian,
    pending_replies: std.AutoHashMap(u16, void),

    const Self = @This();

    pub fn init(
        allocator: std.mem.Allocator,
        display: []const u8,
        authentication: Auth,
    ) !Self {
        std.debug.assert(display.len > 0);

        var conn = try Connection.connect(allocator, display);
        errdefer conn.close();

        const endian = @import("builtin").target.cpu.arch.endian();

        try sendSetup(&conn, &authentication, endian);

        const setup_info = try receiveSetup(allocator, &conn, endian);
        defer allocator.free(setup_info.vendor);
        defer allocator.free(setup_info.formats);
        defer allocator.free(setup_info.screens);

        const resources = ResourceAllocator.init(
            setup_info.resource_id_base,
            setup_info.resource_id_mask,
        );

        return Self{
            .allocator = allocator,
            .conn = conn,
            .sequence = 1,
            .resource_base = setup_info.resource_id_base,
            .resource_mask = setup_info.resource_id_mask,
            .resources = resources,
            .endian = endian,
            .pending_replies = std.AutoHashMap(u16, void).init(allocator),
        };
    }

    pub fn deinit(self: *Self) void {
        self.pending_replies.deinit();
        self.conn.close();
    }

    pub fn allocateResourceId(self: *Self) !u32 {
        return try self.resources.allocate();
    }

    pub fn freeResourceId(self: *Self, id: u32) void {
        self.resources.free(id);
    }

    pub fn sendRequest(self: *Self, comptime T: type, req: T) !u16 {
        std.debug.assert(@hasField(T, "opcode"));
        std.debug.assert(self.pending_replies.count() < MAX_PENDING_REPLIES);

        const seq = self.sequence;
        self.sequence +%= 1;

        var buf: [4096]u8 = undefined;
        var fbs = std.io.fixedBufferStream(&buf);

        var serializer = Serializer(
            @TypeOf(fbs.reader()),
            @TypeOf(fbs.writer()),
        ).init(fbs.reader(), fbs.writer(), self.endian);

        try serializer.write(T, req);

        const written = fbs.getWritten();
        std.debug.assert(written.len <= 4096);
        try self.conn.writeAll(written);

        return seq;
    }

    pub fn sendRequestWithReply(self: *Self, comptime T: type, req: T) !u16 {
        const seq = try self.sendRequest(T, req);
        try self.pending_replies.put(seq, {});
        return seq;
    }

    pub fn readReply(self: *Self, comptime T: type, seq: u16) !T {
        std.debug.assert(self.pending_replies.contains(seq));

        var buf: [8192]u8 = undefined;
        const reader = self.conn.reader();

        const reply_type = try reader.readByte();
        if (reply_type == 0) {
            var error_buf: [31]u8 = undefined;
            try reader.readNoEof(&error_buf);

            var error_data: [32]u8 = undefined;
            error_data[0] = reply_type;
            @memcpy(error_data[1..32], &error_buf);

            const error_info = std.mem.bytesToValue(protocol.ErrorInfo, &error_data);
            return error_info.toError();
        }

        std.debug.assert(reply_type == 1);

        buf[0] = reply_type;
        try reader.readNoEof(buf[1..8]);

        const length = std.mem.readInt(u32, buf[4..8], self.endian);
        const total_bytes = 32 + (length * 4);
        std.debug.assert(total_bytes <= 8192);

        if (total_bytes > 32) {
            try reader.readNoEof(buf[32..total_bytes]);
        } else {
            try reader.readNoEof(buf[8..32]);
        }

        _ = self.pending_replies.remove(seq);

        return std.mem.bytesToValue(T, buf[0..@sizeOf(T)]);
    }

    pub fn readEvent(self: *Self) !protocol.Event.KeyPress {
        const reader = self.conn.reader();

        var buf: [32]u8 = undefined;
        try reader.readNoEof(&buf);

        return std.mem.bytesToValue(protocol.Event.KeyPress, &buf);
    }

    fn sendSetup(conn: *Connection, authentication: *const Auth, endian: std.builtin.Endian) !void {
        const auth_name = authentication.getName();
        const auth_data = authentication.getData();

        std.debug.assert(auth_name.len <= 256);
        std.debug.assert(auth_data.len <= 256);

        const byte_order: u8 = if (endian == .little)
            protocol.Protocol.MAGIC_BYTE_ORDER_LSB
        else
            protocol.Protocol.MAGIC_BYTE_ORDER_MSB;

        var buf: [1024]u8 = undefined;
        var fbs = std.io.fixedBufferStream(&buf);

        var serializer = Serializer(
            @TypeOf(fbs.reader()),
            @TypeOf(fbs.writer()),
        ).init(fbs.reader(), fbs.writer(), endian);

        const setup_req = protocol.Protocol.SetupRequest{
            .byte_order = byte_order,
            .protocol_major = protocol.Protocol.PROTOCOL_MAJOR_VERSION,
            .protocol_minor = protocol.Protocol.PROTOCOL_MINOR_VERSION,
            .auth_proto_name_len = @intCast(auth_name.len),
            .auth_proto_data_len = @intCast(auth_data.len),
        };

        try serializer.write(protocol.Protocol.SetupRequest, setup_req);

        if (auth_name.len > 0) {
            try fbs.writer().writeAll(auth_name);
            const name_padding = wire.paddingFor4(auth_name.len);
            if (name_padding > 0) {
                try serializer.writePadding(name_padding);
            }
        }

        if (auth_data.len > 0) {
            try fbs.writer().writeAll(auth_data);
            const data_padding = wire.paddingFor4(auth_data.len);
            if (data_padding > 0) {
                try serializer.writePadding(data_padding);
            }
        }

        const written = fbs.getWritten();
        std.debug.assert(written.len <= 1024);
        try conn.writeAll(written);
    }

    const SetupInfo = struct {
        resource_id_base: u32,
        resource_id_mask: u32,
        vendor: []u8,
        formats: []u8,
        screens: []u8,
    };

    fn receiveSetup(
        allocator: std.mem.Allocator,
        conn: *Connection,
        endian: std.builtin.Endian,
    ) !SetupInfo {
        const reader = conn.reader();

        var header_buf: [8]u8 = undefined;
        try reader.readNoEof(&header_buf);

        const status = header_buf[0];
        if (status == 0) {
            return error.AuthenticationFailed;
        }

        std.debug.assert(status == 1);

        const length = std.mem.readInt(u16, header_buf[6..8], endian);
        const data_len = @as(usize, length) * 4;
        std.debug.assert(data_len <= SETUP_BUFFER_SIZE);

        var setup_buf: [SETUP_BUFFER_SIZE]u8 = undefined;
        try reader.readNoEof(setup_buf[0..data_len]);

        const resource_id_base = std.mem.readInt(u32, setup_buf[8..12], endian);
        const resource_id_mask = std.mem.readInt(u32, setup_buf[12..16], endian);

        const vendor_len = std.mem.readInt(u16, setup_buf[16..18], endian);
        std.debug.assert(vendor_len <= 256);

        const vendor_start = 32;
        const vendor_end = vendor_start + vendor_len;
        std.debug.assert(vendor_end <= data_len);

        const vendor = try allocator.dupe(u8, setup_buf[vendor_start..vendor_end]);

        return SetupInfo{
            .resource_id_base = resource_id_base,
            .resource_id_mask = resource_id_mask,
            .vendor = vendor,
            .formats = try allocator.dupe(u8, ""),
            .screens = try allocator.dupe(u8, ""),
        };
    }
};

test "client sequence increment" {
    var client = ClientProtocol{
        .allocator = std.testing.allocator,
        .conn = undefined,
        .sequence = 1,
        .resource_base = 0x00400000,
        .resource_mask = 0x001FFFFF,
        .resources = ResourceAllocator.init(0x00400000, 0x001FFFFF),
        .endian = .big,
        .pending_replies = std.AutoHashMap(u16, void).init(std.testing.allocator),
    };
    defer client.pending_replies.deinit();

    try std.testing.expectEqual(@as(u16, 1), client.sequence);
    client.sequence +%= 1;
    try std.testing.expectEqual(@as(u16, 2), client.sequence);
}

test "client resource allocation" {
    var client = ClientProtocol{
        .allocator = std.testing.allocator,
        .conn = undefined,
        .sequence = 1,
        .resource_base = 0x00400000,
        .resource_mask = 0x001FFFFF,
        .resources = ResourceAllocator.init(0x00400000, 0x001FFFFF),
        .endian = .big,
        .pending_replies = std.AutoHashMap(u16, void).init(std.testing.allocator),
    };
    defer client.pending_replies.deinit();

    const id1 = try client.allocateResourceId();
    const id2 = try client.allocateResourceId();

    try std.testing.expectEqual(@as(u32, 0x00400001), id1);
    try std.testing.expectEqual(@as(u32, 0x00400002), id2);
}
