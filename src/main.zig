const std = @import("std");
const protocol = @import("protocol.zig");

pub fn main() !void {
    std.debug.print("X11 Protocol Library - Simple Test Client\n\n", .{});

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    const display = std.posix.getenv("DISPLAY") orelse ":0";
    std.debug.print("Connecting to display: {s}\n", .{display});

    const socket_path = try parseDisplay(allocator, display);
    std.debug.print("Unix socket path: {s}\n", .{socket_path});

    const fd = try std.posix.socket(
        std.posix.AF.UNIX,
        std.posix.SOCK.STREAM,
        0,
    );
    defer std.posix.close(fd);

    var addr: std.posix.sockaddr.un = .{
        .family = std.posix.AF.UNIX,
        .path = undefined,
    };
    @memcpy(addr.path[0..socket_path.len], socket_path);
    addr.path[socket_path.len] = 0;

    try std.posix.connect(fd, @ptrCast(&addr), @sizeOf(@TypeOf(addr)));

    std.debug.print("Connected to X server\n", .{});

    const setup_req = protocol.Protocol.SetupRequest{
        .byte_order = protocol.Protocol.MAGIC_BYTE_ORDER_LSB,
        .protocol_major = protocol.Protocol.PROTOCOL_MAJOR_VERSION,
        .protocol_minor = protocol.Protocol.PROTOCOL_MINOR_VERSION,
        .auth_proto_name_len = 0,
        .auth_proto_data_len = 0,
    };

    _ = try std.posix.write(fd, std.mem.asBytes(&setup_req));
    std.debug.print("Sent setup request\n", .{});

    var response_header: protocol.Protocol.SetupResponse = undefined;
    _ = try std.posix.read(fd, std.mem.asBytes(&response_header));

    std.debug.print("Setup response status: {}\n", .{response_header.status});
    std.debug.print("Protocol version: {}.{}\n", .{ response_header.protocol_major, response_header.protocol_minor });

    if (response_header.status != 1) {
        return error.AuthenticationFailed;
    }

    const additional_bytes = response_header.length * 4;
    const setup_data = try allocator.alloc(u8, additional_bytes);
    const total_read = try std.posix.read(fd, setup_data);
    _ = total_read;

    const resource_id_base = std.mem.readInt(u32, setup_data[4..8], .little);
    const resource_id_mask = std.mem.readInt(u32, setup_data[8..12], .little);

    std.debug.print("Resource ID base: 0x{x}\n", .{resource_id_base});
    std.debug.print("Resource ID mask: 0x{x}\n", .{resource_id_mask});

    const vendor_len = std.mem.readInt(u16, setup_data[16..18], .little);
    const num_formats = setup_data[21];

    std.debug.print("Vendor length: {}, formats: {}\n", .{ vendor_len, num_formats });

    var offset: usize = 32;
    offset += ((vendor_len + 3) / 4) * 4;
    offset += @as(usize, num_formats) * 8;

    const root_window_id = std.mem.readInt(u32, setup_data[offset..][0..4], .little);
    const root_visual_id = std.mem.readInt(u32, setup_data[offset + 32 ..][0..4], .little);

    std.debug.print("Root window ID: 0x{x}\n", .{root_window_id});
    std.debug.print("Root visual ID: 0x{x}\n", .{root_visual_id});

    std.debug.print("\nX11 connection successful!\n", .{});
    std.debug.print("\nCreating a test window...\n", .{});

    const window_id: u32 = resource_id_base | 0x100;

    const event_mask = protocol.EventMask{
        .exposure = true,
        .key_press = true,
        .button_press = true,
        .structure_notify = true,
    };

    const cw_mask = protocol.CWMask{
        .event_mask = true,
    };

    var create_window_buf: [32 + 4]u8 = undefined;
    const create_window = protocol.Request.CreateWindow{
        .depth = 24,
        .length = 9,
        .wid = window_id,
        .parent = root_window_id,
        .x = 100,
        .y = 100,
        .width = 400,
        .height = 300,
        .border_width = 1,
        .class = .InputOutput,
        .visual = root_visual_id,
        .value_mask = @bitCast(cw_mask),
    };

    @memcpy(create_window_buf[0..32], std.mem.asBytes(&create_window));
    std.mem.writeInt(u32, create_window_buf[32..36], @bitCast(event_mask), .little);

    _ = try std.posix.write(fd, &create_window_buf);
    std.debug.print("Window created with ID: 0x{x}\n", .{window_id});

    const map_window = protocol.Request.MapWindow{
        .window = window_id,
    };
    _ = try std.posix.write(fd, std.mem.asBytes(&map_window));
    std.debug.print("Window mapped\n", .{});

    std.debug.print("\nWindow should now be visible. Press Ctrl+C to exit.\n", .{});

    var event_buf: [32]u8 = undefined;
    var event_count: usize = 0;
    while (event_count < 10) : (event_count += 1) {
        const bytes_read = try std.posix.read(fd, &event_buf);
        if (bytes_read == 0) break;

        const response_type = event_buf[0];

        if (response_type == 0) {
            const error_code = event_buf[1];
            const sequence = std.mem.readInt(u16, event_buf[2..4], .little);
            const resource_id = std.mem.readInt(u32, event_buf[4..8], .little);
            const minor_opcode = std.mem.readInt(u16, event_buf[8..10], .little);
            const major_opcode = event_buf[10];

            std.debug.print("ERROR: code={}, seq={}, resource=0x{x}, minor={}, major={}\n", .{
                error_code,
                sequence,
                resource_id,
                minor_opcode,
                major_opcode,
            });
            continue;
        }

        const event_code = response_type & 0x7F;
        std.debug.print("Event: code={}\n", .{event_code});

        if (event_code == @intFromEnum(protocol.EventCode.Expose)) {
            std.debug.print("  -> Expose\n", .{});
        } else if (event_code == @intFromEnum(protocol.EventCode.KeyPress)) {
            std.debug.print("  -> KeyPress\n", .{});
        } else if (event_code == @intFromEnum(protocol.EventCode.ButtonPress)) {
            std.debug.print("  -> ButtonPress\n", .{});
        } else if (event_code == @intFromEnum(protocol.EventCode.MapNotify)) {
            std.debug.print("  -> MapNotify\n", .{});
        }
    }

    std.debug.print("\nDone!\n", .{});
}

fn parseDisplay(allocator: std.mem.Allocator, display: []const u8) ![]const u8 {
    if (std.mem.indexOf(u8, display, ":")) |colon_idx| {
        const after_colon = display[colon_idx + 1 ..];
        const display_num = std.fmt.parseInt(u8, after_colon, 10) catch 0;
        return try std.fmt.allocPrint(allocator, "/tmp/.X11-unix/X{d}", .{display_num});
    }
    return error.InvalidDisplay;
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    const Context = struct {
        fn testOne(context: @This(), input: []const u8) anyerror!void {
            _ = context;
            // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!
            try std.testing.expect(!std.mem.eql(u8, "canyoufindme", input));
        }
    };
    try std.testing.fuzz(Context{}, Context.testOne, .{});
}
