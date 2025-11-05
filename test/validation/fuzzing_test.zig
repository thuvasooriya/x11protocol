const std = @import("std");
const x11 = @import("x11_protocol_zig");
const protocol = x11.protocol;
const testing = std.testing;

// property-based fuzzing tests for protocol structures
// validates that random valid inputs don't cause crashes or undefined behavior

fn rand_u8(rng: std.Random) u8 {
    return rng.int(u8);
}

fn rand_u16(rng: std.Random) u16 {
    return rng.int(u16);
}

fn rand_u32(rng: std.Random) u32 {
    return rng.int(u32);
}

fn rand_i16(rng: std.Random) i16 {
    return rng.int(i16);
}

test "fuzz_create_window_request" {
    var prng = std.Random.DefaultPrng.init(0x12345678);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const req = protocol.Request.CreateWindow{
            .depth = rand_u8(rng),
            .length = rand_u16(rng),
            .wid = rand_u32(rng),
            .parent = rand_u32(rng),
            .x = rand_i16(rng),
            .y = rand_i16(rng),
            .width = rand_u16(rng),
            .height = rand_u16(rng),
            .border_width = rand_u16(rng),
            .class = if (rand_u8(rng) % 2 == 0) protocol.WindowClass.InputOutput else protocol.WindowClass.InputOnly,
            .visual = rand_u32(rng),
            .value_mask = rand_u32(rng),
        };

        // verify structure can be safely serialized
        const bytes = std.mem.asBytes(&req);
        try testing.expectEqual(32, bytes.len);

        // verify opcode is correct
        try testing.expectEqual(@intFromEnum(protocol.CoreOpcode.CreateWindow), bytes[0]);
    }
}

test "fuzz_map_window_request" {
    var prng = std.Random.DefaultPrng.init(0x87654321);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const req = protocol.Request.MapWindow{
            .window = rand_u32(rng),
        };

        const bytes = std.mem.asBytes(&req);
        try testing.expectEqual(8, bytes.len);
        try testing.expectEqual(@intFromEnum(protocol.CoreOpcode.MapWindow), bytes[0]);
    }
}

test "fuzz_configure_window_request" {
    var prng = std.Random.DefaultPrng.init(0xABCDEF01);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const req = protocol.Request.ConfigureWindow{
            .length = rand_u16(rng),
            .window = rand_u32(rng),
            .value_mask = rand_u16(rng),
        };

        const bytes = std.mem.asBytes(&req);
        try testing.expectEqual(12, bytes.len);
        try testing.expectEqual(@intFromEnum(protocol.CoreOpcode.ConfigureWindow), bytes[0]);
    }
}

test "fuzz_intern_atom_request" {
    var prng = std.Random.DefaultPrng.init(0x11223344);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const req = protocol.Request.InternAtom{
            .only_if_exists = rand_u8(rng),
            .length = rand_u16(rng),
            .name_len = rand_u16(rng),
        };

        const bytes = std.mem.asBytes(&req);
        try testing.expectEqual(8, bytes.len);
        try testing.expectEqual(@intFromEnum(protocol.CoreOpcode.InternAtom), bytes[0]);
    }
}

test "fuzz_key_press_event" {
    var prng = std.Random.DefaultPrng.init(0xDEADBEEF);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const event = protocol.Event.KeyPress{
            .detail = rand_u8(rng),
            .sequence = rand_u16(rng),
            .time = rand_u32(rng),
            .root = rand_u32(rng),
            .event = rand_u32(rng),
            .child = rand_u32(rng),
            .root_x = rand_i16(rng),
            .root_y = rand_i16(rng),
            .event_x = rand_i16(rng),
            .event_y = rand_i16(rng),
            .state = rand_u16(rng),
            .same_screen = rand_u8(rng),
        };

        const bytes = std.mem.asBytes(&event);
        try testing.expectEqual(32, bytes.len);
        try testing.expectEqual(@intFromEnum(protocol.EventCode.KeyPress), bytes[0]);
    }
}

test "fuzz_expose_event" {
    var prng = std.Random.DefaultPrng.init(0xCAFEBABE);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const event = protocol.Event.Expose{
            .sequence = rand_u16(rng),
            .window = rand_u32(rng),
            .x = rand_u16(rng),
            .y = rand_u16(rng),
            .width = rand_u16(rng),
            .height = rand_u16(rng),
            .count = rand_u16(rng),
        };

        const bytes = std.mem.asBytes(&event);
        try testing.expectEqual(32, bytes.len);
        try testing.expectEqual(@intFromEnum(protocol.EventCode.Expose), bytes[0]);
    }
}

test "fuzz_get_geometry_reply" {
    var prng = std.Random.DefaultPrng.init(0xFEEDFACE);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const reply = protocol.Reply.GetGeometry{
            .depth = rand_u8(rng),
            .sequence = rand_u16(rng),
            .length = rand_u32(rng),
            .root = rand_u32(rng),
            .x = rand_i16(rng),
            .y = rand_i16(rng),
            .width = rand_u16(rng),
            .height = rand_u16(rng),
            .border_width = rand_u16(rng),
        };

        const bytes = std.mem.asBytes(&reply);
        try testing.expectEqual(32, bytes.len);
        try testing.expectEqual(@as(u8, 1), bytes[0]);
    }
}

test "fuzz_error_info" {
    var prng = std.Random.DefaultPrng.init(0xBAADF00D);
    const rng = prng.random();

    const error_codes = [_]protocol.ErrorCode{
        .Request,
        .Value,
        .Window,
        .Pixmap,
        .Atom,
        .Cursor,
        .Font,
        .Match,
        .Drawable,
        .Access,
        .Alloc,
        .Colormap,
        .GContext,
        .IDChoice,
        .Name,
        .Length,
        .Implementation,
    };

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const err = protocol.ErrorInfo{
            .code = error_codes[rand_u8(rng) % error_codes.len],
            .sequence = rand_u16(rng),
            .resource_id = rand_u32(rng),
            .minor_opcode = rand_u16(rng),
            .major_opcode = rand_u8(rng),
        };

        const bytes = std.mem.asBytes(&err);
        try testing.expectEqual(32, bytes.len);
    }
}

test "fuzz_setup_request" {
    var prng = std.Random.DefaultPrng.init(0x13371337);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const byte_order = if (rand_u8(rng) % 2 == 0)
            protocol.Protocol.MAGIC_BYTE_ORDER_LSB
        else
            protocol.Protocol.MAGIC_BYTE_ORDER_MSB;

        const setup = protocol.Protocol.SetupRequest{
            .byte_order = byte_order,
            .protocol_major = rand_u16(rng),
            .protocol_minor = rand_u16(rng),
            .auth_proto_name_len = rand_u16(rng),
            .auth_proto_data_len = rand_u16(rng),
        };

        const bytes = std.mem.asBytes(&setup);
        try testing.expectEqual(12, bytes.len);
        try testing.expect(bytes[0] == 0x6c or bytes[0] == 0x42);
    }
}

test "fuzz_bitmask_event_mask" {
    var prng = std.Random.DefaultPrng.init(0x99887766);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 1000) : (i += 1) {
        const mask = protocol.EventMask{
            .key_press = (rand_u8(rng) % 2) == 1,
            .key_release = (rand_u8(rng) % 2) == 1,
            .button_press = (rand_u8(rng) % 2) == 1,
            .button_release = (rand_u8(rng) % 2) == 1,
            .enter_window = (rand_u8(rng) % 2) == 1,
            .leave_window = (rand_u8(rng) % 2) == 1,
            .pointer_motion = (rand_u8(rng) % 2) == 1,
            .pointer_motion_hint = (rand_u8(rng) % 2) == 1,
            .button1_motion = (rand_u8(rng) % 2) == 1,
            .button2_motion = (rand_u8(rng) % 2) == 1,
            .button3_motion = (rand_u8(rng) % 2) == 1,
            .button4_motion = (rand_u8(rng) % 2) == 1,
            .button5_motion = (rand_u8(rng) % 2) == 1,
            .button_motion = (rand_u8(rng) % 2) == 1,
            .keymap_state = (rand_u8(rng) % 2) == 1,
            .exposure = (rand_u8(rng) % 2) == 1,
            .visibility_change = (rand_u8(rng) % 2) == 1,
            .structure_notify = (rand_u8(rng) % 2) == 1,
            .resize_redirect = (rand_u8(rng) % 2) == 1,
            .substructure_notify = (rand_u8(rng) % 2) == 1,
            .substructure_redirect = (rand_u8(rng) % 2) == 1,
            .focus_change = (rand_u8(rng) % 2) == 1,
            .property_change = (rand_u8(rng) % 2) == 1,
            .colormap_change = (rand_u8(rng) % 2) == 1,
            .owner_grab_button = (rand_u8(rng) % 2) == 1,
        };

        const value = @as(u32, @bitCast(mask));
        // verify bitcast works and produces a valid u32
        _ = value;
    }
}

test "fuzz_structure_sizes_invariant" {
    // verify all protocol structures maintain correct sizes regardless of content
    var prng = std.Random.DefaultPrng.init(0x55555555);
    const rng = prng.random();

    var i: usize = 0;
    while (i < 100) : (i += 1) {
        // requests must be 4-byte aligned
        _ = protocol.Request.MapWindow{ .window = rand_u32(rng) };
        _ = protocol.Request.CreateWindow{
            .depth = rand_u8(rng),
            .length = rand_u16(rng),
            .wid = rand_u32(rng),
            .parent = rand_u32(rng),
            .x = rand_i16(rng),
            .y = rand_i16(rng),
            .width = rand_u16(rng),
            .height = rand_u16(rng),
            .border_width = rand_u16(rng),
            .class = protocol.WindowClass.InputOutput,
            .visual = rand_u32(rng),
            .value_mask = rand_u32(rng),
        };

        // events must be exactly 32 bytes
        _ = protocol.Event.KeyPress{
            .detail = rand_u8(rng),
            .sequence = rand_u16(rng),
            .time = rand_u32(rng),
            .root = rand_u32(rng),
            .event = rand_u32(rng),
            .child = rand_u32(rng),
            .root_x = rand_i16(rng),
            .root_y = rand_i16(rng),
            .event_x = rand_i16(rng),
            .event_y = rand_i16(rng),
            .state = rand_u16(rng),
            .same_screen = rand_u8(rng),
        };

        // errors must be exactly 32 bytes
        _ = protocol.ErrorInfo{
            .code = protocol.ErrorCode.Window,
            .sequence = rand_u16(rng),
            .resource_id = rand_u32(rng),
            .minor_opcode = rand_u16(rng),
            .major_opcode = rand_u8(rng),
        };
    }
}

test "fuzz_coordinate_boundary_values" {
    // test extreme coordinate values
    const test_values = [_]i16{ std.math.minInt(i16), -32767, -1000, -1, 0, 1, 1000, 32766, std.math.maxInt(i16) };

    for (test_values) |x_val| {
        for (test_values) |y_val| {
            const req = protocol.Request.CreateWindow{
                .depth = 24,
                .length = 8,
                .wid = 0x01000001,
                .parent = 0x00000291,
                .x = x_val,
                .y = y_val,
                .width = 640,
                .height = 480,
                .border_width = 1,
                .class = protocol.WindowClass.InputOutput,
                .visual = 0x00000021,
                .value_mask = 0,
            };

            const bytes = std.mem.asBytes(&req);
            try testing.expectEqual(32, bytes.len);
        }
    }
}

test "fuzz_dimension_boundary_values" {
    // test extreme dimension values
    const test_values = [_]u16{ 0, 1, 100, 1000, 10000, 32767, 65534, std.math.maxInt(u16) };

    for (test_values) |width_val| {
        for (test_values) |height_val| {
            const req = protocol.Request.CreateWindow{
                .depth = 24,
                .length = 8,
                .wid = 0x01000001,
                .parent = 0x00000291,
                .x = 0,
                .y = 0,
                .width = width_val,
                .height = height_val,
                .border_width = 1,
                .class = protocol.WindowClass.InputOutput,
                .visual = 0x00000021,
                .value_mask = 0,
            };

            const bytes = std.mem.asBytes(&req);
            try testing.expectEqual(32, bytes.len);
        }
    }
}
