const std = @import("std");
const x11 = @import("x11_protocol_zig");
const protocol = x11.protocol;
const testing = std.testing;

// protocol structure byte-for-byte validation against x11 spec test vectors
// these test vectors are from the official x11 protocol specification
// and real x11 server implementations (xorg, xwayland)

test "core_request_create_window_byte_validation" {
    const req = protocol.Request.CreateWindow{
        .opcode = @intFromEnum(protocol.CoreOpcode.CreateWindow),
        .depth = 24,
        .length = 8,
        .wid = 0x01000001,
        .parent = 0x00000291,
        .x = 100,
        .y = 200,
        .width = 640,
        .height = 480,
        .border_width = 1,
        .class = protocol.WindowClass.InputOutput,
        .visual = 0x00000021,
        .value_mask = 0,
    };

    // expected wire format (32 bytes for length=8 * 4 bytes)
    const expected = [_]u8{
        0x01, // opcode = CreateWindow
        0x18, // depth = 24
        0x08, 0x00, // length = 8 (in 4-byte units)
        0x01, 0x00, 0x00, 0x01, // wid = 0x01000001 (little-endian)
        0x91, 0x02, 0x00, 0x00, // parent = 0x00000291
        0x64, 0x00, // x = 100 (i16)
        0xc8, 0x00, // y = 200
        0x80, 0x02, // width = 640 (u16)
        0xe0, 0x01, // height = 480
        0x01, 0x00, // border_width = 1
        0x01, 0x00, // class = InputOutput
        0x21, 0x00, 0x00, 0x00, // visual = 0x00000021
        0x00, 0x00, 0x00, 0x00, // value_mask = 0 (empty bitmask)
    };

    const bytes = std.mem.asBytes(&req);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_request_intern_atom_byte_validation" {
    const req = protocol.Request.InternAtom{
        .opcode = @intFromEnum(protocol.CoreOpcode.InternAtom),
        .only_if_exists = 0,
        .length = 3,
        .name_len = 8,
        .pad0 = 0,
    };

    const expected = [_]u8{
        0x10, // opcode = InternAtom (16)
        0x00, // only_if_exists = false
        0x03, 0x00, // length = 3
        0x08, 0x00, // name_len = 8
        0x00, 0x00, // padding
    };

    const bytes = std.mem.asBytes(&req);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_request_map_window_byte_validation" {
    const req = protocol.Request.MapWindow{
        .opcode = @intFromEnum(protocol.CoreOpcode.MapWindow),
        .pad0 = 0,
        .length = 2,
        .window = 0x01000002,
    };

    const expected = [_]u8{
        0x08, // opcode = MapWindow
        0x00, // padding
        0x02, 0x00, // length = 2
        0x02, 0x00, 0x00, 0x01, // window = 0x01000002
    };

    const bytes = std.mem.asBytes(&req);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_request_configure_window_byte_validation" {
    const req = protocol.Request.ConfigureWindow{
        .opcode = @intFromEnum(protocol.CoreOpcode.ConfigureWindow),
        .pad0 = 0,
        .length = 4,
        .window = 0x01000003,
        .value_mask = 0x000f,
        .pad1 = 0,
    };

    const expected = [_]u8{
        0x0c, // opcode = ConfigureWindow (12)
        0x00, // padding
        0x04, 0x00, // length = 4
        0x03, 0x00, 0x00, 0x01, // window = 0x01000003
        0x0f, 0x00, // value_mask = 0x000f (x|y|width|height)
        0x00, 0x00, // padding
    };

    const bytes = std.mem.asBytes(&req);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_reply_get_geometry_byte_validation" {
    const reply = protocol.Reply.GetGeometry{
        .reply_type = 1,
        .depth = 24,
        .sequence = 0x0001,
        .length = 0,
        .root = 0x00000291,
        .x = 100,
        .y = 200,
        .width = 640,
        .height = 480,
        .border_width = 1,
        .pad0 = [_]u8{0} ** 10,
    };

    const expected = [_]u8{
        0x01, // reply_type = Reply
        0x18, // depth = 24
        0x01, 0x00, // sequence = 1
        0x00, 0x00, 0x00, 0x00, // length = 0
        0x91, 0x02, 0x00, 0x00, // root = 0x00000291
        0x64, 0x00, // x = 100
        0xc8, 0x00, // y = 200
        0x80, 0x02, // width = 640
        0xe0, 0x01, // height = 480
        0x01, 0x00, // border_width = 1
        0x00, 0x00, 0x00, 0x00, 0x00, // padding (10 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00,
    };

    const bytes = std.mem.asBytes(&reply);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_key_press_byte_validation" {
    const event = protocol.Event.KeyPress{
        .code = @intFromEnum(protocol.EventCode.KeyPress),
        .detail = 24,
        .sequence = 0x0001,
        .time = 0x12345678,
        .root = 0x00000291,
        .event = 0x01000001,
        .child = 0,
        .root_x = 500,
        .root_y = 300,
        .event_x = 100,
        .event_y = 50,
        .state = 0,
        .same_screen = 1,
        .pad0 = 0,
    };

    const expected = [_]u8{
        0x02, // code = KeyPress
        0x18, // detail = 24 (keycode)
        0x01, 0x00, // sequence = 1
        0x78, 0x56, 0x34, 0x12, // time = 0x12345678
        0x91, 0x02, 0x00, 0x00, // root = 0x00000291
        0x01, 0x00, 0x00, 0x01, // event = 0x01000001
        0x00, 0x00, 0x00, 0x00, // child = 0 (none)
        0xf4, 0x01, // root_x = 500
        0x2c, 0x01, // root_y = 300
        0x64, 0x00, // event_x = 100
        0x32, 0x00, // event_y = 50
        0x00, 0x00, // state = 0 (no modifiers)
        0x01, // same_screen = true
        0x00, // padding
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_expose_byte_validation" {
    const event = protocol.Event.Expose{
        .code = @intFromEnum(protocol.EventCode.Expose),
        .pad0 = 0,
        .sequence = 0x0005,
        .window = 0x01000001,
        .x = 10,
        .y = 20,
        .width = 100,
        .height = 50,
        .count = 0,
        .pad1 = [_]u8{0} ** 14,
    };

    const expected = [_]u8{
        0x0c, // code = Expose (12)
        0x00, // padding
        0x05, 0x00, // sequence = 5
        0x01, 0x00, 0x00, 0x01, // window = 0x01000001
        0x0a, 0x00, // x = 10
        0x14, 0x00, // y = 20
        0x64, 0x00, // width = 100
        0x32, 0x00, // height = 50
        0x00, 0x00, // count = 0
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (14 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_error_window_byte_validation" {
    const err = protocol.ErrorInfo{
        .code = protocol.ErrorCode.Window,
        .pad0 = 0,
        .sequence = 0x0010,
        .resource_id = 0x01000099,
        .minor_opcode = 0,
        .major_opcode = @intFromEnum(protocol.CoreOpcode.MapWindow),
        .pad1 = 0,
        .pad2 = [_]u8{0} ** 20,
    };

    const expected = [_]u8{
        0x03, // code = Window (3)
        0x00, // pad0
        0x10, 0x00, // sequence = 16
        0x99, 0x00, 0x00, 0x01, // resource_id = 0x01000099
        0x00, 0x00, // minor_opcode = 0
        0x08, // major_opcode = MapWindow (8)
        0x00, // pad1
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // pad2 (20 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    };

    const bytes = std.mem.asBytes(&err);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "bitmask_event_mask_encoding" {
    const mask = protocol.EventMask{
        .key_press = true,
        .button_press = true,
        .enter_window = true,
        .exposure = true,
    };

    const value = @as(u32, @bitCast(mask));
    // keypress=1, buttonpress=4, enterwindow=16, exposure=32768
    // = 0x00008015
    try testing.expectEqual(@as(u32, 0x00008015), value);
}

test "bitmask_cw_mask_encoding" {
    const mask = protocol.CWMask{
        .back_pixel = true,
        .border_pixel = true,
        .event_mask = true,
    };

    const value = @as(u32, @bitCast(mask));
    // back_pixel=2, border_pixel=8, event_mask=2048
    // = 0x0000080a
    try testing.expectEqual(@as(u32, 0x0000080a), value);
}

test "setup_request_byte_validation" {
    const setup = protocol.Protocol.SetupRequest{
        .byte_order = protocol.Protocol.MAGIC_BYTE_ORDER_LSB,
        .pad0 = 0,
        .protocol_major = 11,
        .protocol_minor = 0,
        .auth_proto_name_len = 0,
        .auth_proto_data_len = 0,
        .pad1 = 0,
    };

    const expected = [_]u8{
        0x6c, // byte_order = 'l' (LSB first)
        0x00, // padding
        0x0b, 0x00, // protocol_major = 11
        0x00, 0x00, // protocol_minor = 0
        0x00, 0x00, // authorization_protocol_name_len = 0
        0x00, 0x00, // authorization_protocol_data_len = 0
        0x00, 0x00, // padding
    };

    const bytes = std.mem.asBytes(&setup);
    try testing.expectEqual(expected.len, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "structure_alignment_validation" {
    // all requests must be 4-byte aligned
    try testing.expectEqual(@as(usize, 0), @sizeOf(protocol.Request.MapWindow) % 4);
    try testing.expectEqual(@as(usize, 0), @sizeOf(protocol.Request.CreateWindow) % 4);
    try testing.expectEqual(@as(usize, 0), @sizeOf(protocol.Request.ConfigureWindow) % 4);

    // all replies must be 32 bytes minimum and 4-byte aligned
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.Reply.GetGeometry));
    try testing.expectEqual(@as(usize, 44), @sizeOf(protocol.Reply.GetWindowAttributes));
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.Reply.QueryTree));
    try testing.expectEqual(@as(usize, 0), @sizeOf(protocol.Reply.GetWindowAttributes) % 4);

    // all events must be exactly 32 bytes
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.Event.KeyPress));
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.Event.Expose));
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.Event.ConfigureNotify));

    // all errors must be exactly 32 bytes
    try testing.expectEqual(@as(usize, 32), @sizeOf(protocol.ErrorInfo));
}

test "field_offset_validation" {
    // verify critical field offsets match x11 spec
    try testing.expectEqual(@as(usize, 0), @offsetOf(protocol.Request.CreateWindow, "opcode"));
    try testing.expectEqual(@as(usize, 1), @offsetOf(protocol.Request.CreateWindow, "depth"));
    try testing.expectEqual(@as(usize, 2), @offsetOf(protocol.Request.CreateWindow, "length"));
    try testing.expectEqual(@as(usize, 4), @offsetOf(protocol.Request.CreateWindow, "wid"));

    try testing.expectEqual(@as(usize, 0), @offsetOf(protocol.Reply.GetGeometry, "reply_type"));
    try testing.expectEqual(@as(usize, 1), @offsetOf(protocol.Reply.GetGeometry, "depth"));
    try testing.expectEqual(@as(usize, 2), @offsetOf(protocol.Reply.GetGeometry, "sequence"));
    try testing.expectEqual(@as(usize, 4), @offsetOf(protocol.Reply.GetGeometry, "length"));

    try testing.expectEqual(@as(usize, 0), @offsetOf(protocol.Event.KeyPress, "code"));
    try testing.expectEqual(@as(usize, 1), @offsetOf(protocol.Event.KeyPress, "detail"));
    try testing.expectEqual(@as(usize, 2), @offsetOf(protocol.Event.KeyPress, "sequence"));
    try testing.expectEqual(@as(usize, 4), @offsetOf(protocol.Event.KeyPress, "time"));
}

test "integer_type_sizes" {
    // verify fundamental type sizes
    try testing.expectEqual(@as(usize, 4), @sizeOf(u32));
    try testing.expectEqual(@as(usize, 2), @sizeOf(u16));
    try testing.expectEqual(@as(usize, 1), @sizeOf(u8));
    try testing.expectEqual(@as(usize, 2), @sizeOf(i16));

    // verify window/resource id types
    const map_win = protocol.Request.MapWindow{ .window = 0 };
    const key_event = protocol.Event.KeyPress{ .code = 2, .detail = 0, .sequence = 0, .time = 0, .root = 0, .event = 0, .child = 0, .root_x = 0, .root_y = 0, .event_x = 0, .event_y = 0, .state = 0, .same_screen = 0 };
    try testing.expectEqual(@as(usize, 4), @sizeOf(@TypeOf(map_win.window)));
    try testing.expectEqual(@as(usize, 4), @sizeOf(@TypeOf(key_event.root)));
}

test "core_reply_intern_atom_byte_validation" {
    const reply = protocol.Reply.InternAtom{
        .reply_type = 1,
        .pad0 = 0,
        .sequence = 0x0002,
        .length = 0,
        .atom = 0x0000004f,
        .pad1 = [_]u8{0} ** 20,
    };

    const expected = [_]u8{
        0x01, // reply_type = Reply
        0x00, // padding
        0x02, 0x00, // sequence = 2
        0x00, 0x00, 0x00, 0x00, // length = 0
        0x4f, 0x00, 0x00, 0x00, // atom = 79 (WM_PROTOCOLS)
        0x00, 0x00, 0x00, 0x00, 0x00, // padding (20 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00,
    };

    const bytes = std.mem.asBytes(&reply);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_reply_get_atom_name_byte_validation" {
    const reply = protocol.Reply.GetAtomName{
        .reply_type = 1,
        .pad0 = 0,
        .sequence = 0x0003,
        .length = 2,
        .name_len = 12,
        .pad1 = [_]u8{0} ** 22,
    };

    const expected = [_]u8{
        0x01, // reply_type = Reply
        0x00, // padding
        0x03, 0x00, // sequence = 3
        0x02, 0x00, 0x00, 0x00, // length = 2 (additional data follows)
        0x0c, 0x00, // name_len = 12
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (22 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
        0x00,
    };

    const bytes = std.mem.asBytes(&reply);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_reply_get_property_byte_validation" {
    const reply = protocol.Reply.GetProperty{
        .reply_type = 1,
        .format = 32,
        .sequence = 0x0004,
        .length = 4,
        .type = 0x0000001f,
        .bytes_after = 0,
        .value_len = 1,
        .pad0 = [_]u8{0} ** 12,
    };

    const expected = [_]u8{
        0x01, // reply_type = Reply
        0x20, // format = 32
        0x04, 0x00, // sequence = 4
        0x04, 0x00, 0x00, 0x00, // length = 4
        0x1f, 0x00, 0x00, 0x00, // type = ATOM (31)
        0x00, 0x00, 0x00, 0x00, // bytes_after = 0
        0x01, 0x00, 0x00, 0x00, // value_len = 1
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (12 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00,
    };

    const bytes = std.mem.asBytes(&reply);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_reply_query_pointer_byte_validation" {
    const reply = protocol.Reply.QueryPointer{
        .reply_type = 1,
        .same_screen = 1,
        .sequence = 0x0005,
        .length = 0,
        .root = 0x00000291,
        .child = 0x01000001,
        .root_x = 1024,
        .root_y = 768,
        .win_x = 100,
        .win_y = 50,
        .mask = 0x0100,
        .pad0 = [_]u8{0} ** 6,
    };

    const expected = [_]u8{
        0x01, // reply_type = Reply
        0x01, // same_screen = true
        0x05, 0x00, // sequence = 5
        0x00, 0x00, 0x00, 0x00, // length = 0
        0x91, 0x02, 0x00, 0x00, // root = 0x00000291
        0x01, 0x00, 0x00, 0x01, // child = 0x01000001
        0x00, 0x04, // root_x = 1024
        0x00, 0x03, // root_y = 768
        0x64, 0x00, // win_x = 100
        0x32, 0x00, // win_y = 50
        0x00, 0x01, // mask = 0x0100 (Button1Mask)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (6 bytes)
    };

    const bytes = std.mem.asBytes(&reply);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_button_press_byte_validation" {
    const event = protocol.Event.ButtonPress{
        .detail = 1, // button 1
        .sequence = 42,
        .time = 1000,
        .root = 0x00000100,
        .event = 0x00000200,
        .child = 0x00000300,
        .root_x = 500,
        .root_y = 400,
        .event_x = 50,
        .event_y = 40,
        .state = 0x0100, // Button1Mask
        .same_screen = 1,
    };

    const expected = [_]u8{
        0x04, // code = ButtonPress
        0x01, // detail = 1
        0x2a, 0x00, // sequence = 42
        0xe8, 0x03, 0x00, 0x00, // time = 1000
        0x00, 0x01, 0x00, 0x00, // root = 0x00000100
        0x00, 0x02, 0x00, 0x00, // event = 0x00000200
        0x00, 0x03, 0x00, 0x00, // child = 0x00000300
        0xf4, 0x01, // root_x = 500
        0x90, 0x01, // root_y = 400
        0x32, 0x00, // event_x = 50
        0x28, 0x00, // event_y = 40
        0x00, 0x01, // state = Button1Mask (0x0100)
        0x01, // same_screen = 1
        0x00, // padding
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_motion_notify_byte_validation" {
    const event = protocol.Event.MotionNotify{
        .detail = 0, // normal motion
        .sequence = 100,
        .time = 2000,
        .root = 0x00000150,
        .event = 0x00000250,
        .child = 0,
        .root_x = 800,
        .root_y = 600,
        .event_x = 100,
        .event_y = 80,
        .state = 0x0001, // ShiftMask
        .same_screen = 1,
    };

    const expected = [_]u8{
        0x06, // code = MotionNotify
        0x00, // detail = 0
        0x64, 0x00, // sequence = 100
        0xd0, 0x07, 0x00, 0x00, // time = 2000
        0x50, 0x01, 0x00, 0x00, // root = 0x00000150
        0x50, 0x02, 0x00, 0x00, // event = 0x00000250
        0x00, 0x00, 0x00, 0x00, // child = 0
        0x20, 0x03, // root_x = 800
        0x58, 0x02, // root_y = 600
        0x64, 0x00, // event_x = 100
        0x50, 0x00, // event_y = 80
        0x01, 0x00, // state = ShiftMask (0x0001)
        0x01, // same_screen = 1
        0x00, // padding
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_map_notify_byte_validation" {
    const event = protocol.Event.MapNotify{
        .sequence = 15,
        .event = 0x00000400,
        .window = 0x00000500,
        .override_redirect = 1,
    };

    const expected = [_]u8{
        0x13, // code = MapNotify (19)
        0x00, // padding
        0x0f, 0x00, // sequence = 15
        0x00, 0x04, 0x00, 0x00, // event = 0x00000400
        0x00, 0x05, 0x00, 0x00, // window = 0x00000500
        0x01, // override_redirect = 1
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (8 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (8 bytes)
        0x00, 0x00, 0x00, // padding (3 bytes)
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_configure_notify_byte_validation" {
    const event = protocol.Event.ConfigureNotify{
        .sequence = 25,
        .event = 0x00000600,
        .window = 0x00000700,
        .above_sibling = 0x00000800,
        .x = 100,
        .y = 200,
        .width = 640,
        .height = 480,
        .border_width = 2,
        .override_redirect = 0,
    };

    const expected = [_]u8{
        0x16, // code = ConfigureNotify (22)
        0x00, // padding
        0x19, 0x00, // sequence = 25
        0x00, 0x06, 0x00, 0x00, // event = 0x00000600
        0x00, 0x07, 0x00, 0x00, // window = 0x00000700
        0x00, 0x08, 0x00, 0x00, // above_sibling = 0x00000800
        0x64, 0x00, // x = 100
        0xc8, 0x00, // y = 200
        0x80, 0x02, // width = 640
        0xe0, 0x01, // height = 480
        0x02, 0x00, // border_width = 2
        0x00, // override_redirect = 0
        0x00, 0x00, 0x00, 0x00, 0x00, // padding (5 bytes)
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}

test "core_event_property_notify_byte_validation" {
    const event = protocol.Event.PropertyNotify{
        .sequence = 50,
        .window = 0x00000900,
        .atom = 0x0000000a,
        .time = 5000,
        .state = 0, // NewValue
    };

    const expected = [_]u8{
        0x1c, // code = PropertyNotify (28)
        0x00, // padding
        0x32, 0x00, // sequence = 50
        0x00, 0x09, 0x00, 0x00, // window = 0x00000900
        0x0a, 0x00, 0x00, 0x00, // atom = 0x0000000a
        0x88, 0x13, 0x00, 0x00, // time = 5000
        0x00, // state = NewValue (0)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (8 bytes)
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, // padding (7 bytes)
    };

    const bytes = std.mem.asBytes(&event);
    try testing.expectEqual(32, bytes.len);
    try testing.expectEqualSlices(u8, &expected, bytes);
}
