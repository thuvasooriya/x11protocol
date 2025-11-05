const std = @import("std");
const x11 = @import("x11_protocol_zig");
const protocol = x11.protocol;
const testing = std.testing;

// endianness testing for both LSB (little-endian) and MSB (big-endian)
// validates byte order conversion and wire format compatibility

test "byte_order_constants" {
    try testing.expectEqual(@as(u8, 0x6c), protocol.Protocol.MAGIC_BYTE_ORDER_LSB);
    try testing.expectEqual(@as(u8, 0x42), protocol.Protocol.MAGIC_BYTE_ORDER_MSB);
}

test "u16_endian_conversion_lsb" {
    const value: u16 = 0x1234;
    const bytes = std.mem.asBytes(&value);

    if (@import("builtin").target.cpu.arch.endian() == .little) {
        try testing.expectEqual(@as(u8, 0x34), bytes[0]);
        try testing.expectEqual(@as(u8, 0x12), bytes[1]);
    } else {
        try testing.expectEqual(@as(u8, 0x12), bytes[0]);
        try testing.expectEqual(@as(u8, 0x34), bytes[1]);
    }
}

test "u32_endian_conversion_lsb" {
    const value: u32 = 0x12345678;
    const bytes = std.mem.asBytes(&value);

    if (@import("builtin").target.cpu.arch.endian() == .little) {
        try testing.expectEqual(@as(u8, 0x78), bytes[0]);
        try testing.expectEqual(@as(u8, 0x56), bytes[1]);
        try testing.expectEqual(@as(u8, 0x34), bytes[2]);
        try testing.expectEqual(@as(u8, 0x12), bytes[3]);
    } else {
        try testing.expectEqual(@as(u8, 0x12), bytes[0]);
        try testing.expectEqual(@as(u8, 0x34), bytes[1]);
        try testing.expectEqual(@as(u8, 0x56), bytes[2]);
        try testing.expectEqual(@as(u8, 0x78), bytes[3]);
    }
}

test "setup_request_lsb_byte_order" {
    const setup = protocol.Protocol.SetupRequest{
        .byte_order = protocol.Protocol.MAGIC_BYTE_ORDER_LSB,
        .protocol_major = 11,
        .protocol_minor = 0,
        .auth_proto_name_len = 0,
        .auth_proto_data_len = 0,
    };

    const bytes = std.mem.asBytes(&setup);
    try testing.expectEqual(@as(u8, 0x6c), bytes[0]);
}

test "setup_request_msb_byte_order" {
    const setup = protocol.Protocol.SetupRequest{
        .byte_order = protocol.Protocol.MAGIC_BYTE_ORDER_MSB,
        .protocol_major = 11,
        .protocol_minor = 0,
        .auth_proto_name_len = 0,
        .auth_proto_data_len = 0,
    };

    const bytes = std.mem.asBytes(&setup);
    try testing.expectEqual(@as(u8, 0x42), bytes[0]);
}

test "create_window_request_endian_independent_fields" {
    const req = protocol.Request.CreateWindow{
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

    const bytes = std.mem.asBytes(&req);

    // opcode and depth are always single bytes
    try testing.expectEqual(@as(u8, @intFromEnum(protocol.CoreOpcode.CreateWindow)), bytes[0]);
    try testing.expectEqual(@as(u8, 24), bytes[1]);
}

test "event_keypress_endian_independent_fields" {
    const event = protocol.Event.KeyPress{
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
    };

    const bytes = std.mem.asBytes(&event);

    // code and detail are always single bytes
    try testing.expectEqual(@as(u8, @intFromEnum(protocol.EventCode.KeyPress)), bytes[0]);
    try testing.expectEqual(@as(u8, 24), bytes[1]);
    // same_screen at offset 30
    try testing.expectEqual(@as(u8, 1), bytes[30]);
}

test "byte_swap_u16" {
    const value: u16 = 0x1234;
    const swapped = @byteSwap(value);
    try testing.expectEqual(@as(u16, 0x3412), swapped);
}

test "byte_swap_u32" {
    const value: u32 = 0x12345678;
    const swapped = @byteSwap(value);
    try testing.expectEqual(@as(u32, 0x78563412), swapped);
}

test "reply_structure_endian_fields" {
    const reply = protocol.Reply.GetGeometry{
        .depth = 24,
        .sequence = 0x0001,
        .length = 0,
        .root = 0x00000291,
        .x = 100,
        .y = 200,
        .width = 640,
        .height = 480,
        .border_width = 1,
    };

    const bytes = std.mem.asBytes(&reply);

    // reply_type and depth are single bytes
    try testing.expectEqual(@as(u8, 1), bytes[0]);
    try testing.expectEqual(@as(u8, 24), bytes[1]);
}

test "packed_struct_bitmask_endianness" {
    const mask = protocol.EventMask{
        .key_press = true,
        .button_press = true,
        .enter_window = true,
        .exposure = true,
    };

    const value = @as(u32, @bitCast(mask));
    const expected: u32 = 0x00008015;
    try testing.expectEqual(expected, value);
}

test "coordinate_sign_preservation_i16" {
    const neg_coord: i16 = -100;
    const bytes = std.mem.asBytes(&neg_coord);

    const reconstructed = @as(*const i16, @ptrCast(@alignCast(bytes))).*;
    try testing.expectEqual(neg_coord, reconstructed);
}

test "multi_byte_field_alignment" {
    // verify structs maintain proper alignment regardless of endianness
    try testing.expectEqual(@as(usize, 4), @alignOf(u32));
    try testing.expectEqual(@as(usize, 2), @alignOf(u16));
    try testing.expectEqual(@as(usize, 2), @alignOf(i16));
}

test "error_structure_endian_independent" {
    const err = protocol.ErrorInfo{
        .code = protocol.ErrorCode.Window,
        .sequence = 0x0010,
        .resource_id = 0x01000099,
        .minor_opcode = 0,
        .major_opcode = @intFromEnum(protocol.CoreOpcode.MapWindow),
    };

    const bytes = std.mem.asBytes(&err);

    // error code is enum backed by u8
    try testing.expectEqual(@as(u8, @intFromEnum(protocol.ErrorCode.Window)), bytes[0]);
}
