const std = @import("std");
const x11 = @import("x11_protocol_zig");

test "protocol message size validation" {
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.ErrorInfo));
    try std.testing.expectEqual(4, @sizeOf(x11.protocol.Request.Header));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Request.CreateWindow));
    try std.testing.expectEqual(8, @sizeOf(x11.protocol.Request.MapWindow));
    try std.testing.expectEqual(8, @sizeOf(x11.protocol.Request.GetGeometry));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Reply.GetGeometry));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.KeyPress));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ButtonPress));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.Expose));
}

test "protocol opcode values" {
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.CoreOpcode.CreateWindow));
    try std.testing.expectEqual(8, @intFromEnum(x11.protocol.CoreOpcode.MapWindow));
    try std.testing.expectEqual(14, @intFromEnum(x11.protocol.CoreOpcode.GetGeometry));
    try std.testing.expectEqual(127, @intFromEnum(x11.protocol.CoreOpcode.NoOperation));
}

test "event code values" {
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.EventCode.KeyPress));
    try std.testing.expectEqual(4, @intFromEnum(x11.protocol.EventCode.ButtonPress));
    try std.testing.expectEqual(12, @intFromEnum(x11.protocol.EventCode.Expose));
}

test "error code values" {
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.ErrorCode.Request));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.ErrorCode.Window));
    try std.testing.expectEqual(17, @intFromEnum(x11.protocol.ErrorCode.Implementation));
}

test "error info conversion" {
    const error_info = x11.protocol.ErrorInfo{
        .code = .Window,
        .sequence = 100,
        .resource_id = 0x12345,
        .minor_opcode = 0,
        .major_opcode = 1,
    };

    const err = error_info.toError();
    try std.testing.expectEqual(error.Window, err);
}

test "window class enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.WindowClass.CopyFromParent));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.WindowClass.InputOutput));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.WindowClass.InputOnly));
}

test "setup request structure" {
    const setup = x11.protocol.Protocol.SetupRequest{
        .byte_order = x11.protocol.Protocol.MAGIC_BYTE_ORDER_LSB,
        .protocol_major = 11,
        .protocol_minor = 0,
        .auth_proto_name_len = 0,
        .auth_proto_data_len = 0,
    };

    try std.testing.expectEqual(@as(u8, 0x6c), setup.byte_order);
    try std.testing.expectEqual(@as(u16, 11), setup.protocol_major);
    try std.testing.expectEqual(@as(u16, 0), setup.protocol_minor);
}

test "create window request initialization" {
    const req = x11.protocol.Request.CreateWindow{
        .depth = 24,
        .length = 8,
        .wid = 0x00400001,
        .parent = 0x00000090,
        .x = 10,
        .y = 20,
        .width = 640,
        .height = 480,
        .border_width = 2,
        .class = .InputOutput,
        .visual = 0x00000021,
        .value_mask = 0x00000800,
    };

    try std.testing.expectEqual(@as(u8, 1), req.opcode);
    try std.testing.expectEqual(@as(u8, 24), req.depth);
    try std.testing.expectEqual(@as(u32, 0x00400001), req.wid);
    try std.testing.expectEqual(@as(i16, 10), req.x);
    try std.testing.expectEqual(@as(u16, 640), req.width);
}

test "map window request initialization" {
    const req = x11.protocol.Request.MapWindow{
        .window = 0x00400001,
    };

    try std.testing.expectEqual(@as(u8, 8), req.opcode);
    try std.testing.expectEqual(@as(u16, 2), req.length);
    try std.testing.expectEqual(@as(u32, 0x00400001), req.window);
}

test "get geometry reply initialization" {
    const reply = x11.protocol.Reply.GetGeometry{
        .depth = 24,
        .sequence = 1,
        .root = 0x90,
        .x = 10,
        .y = 20,
        .width = 800,
        .height = 600,
        .border_width = 1,
    };

    try std.testing.expectEqual(@as(u8, 1), reply.reply_type);
    try std.testing.expectEqual(@as(u8, 24), reply.depth);
    try std.testing.expectEqual(@as(u16, 1), reply.sequence);
    try std.testing.expectEqual(@as(u16, 800), reply.width);
}

test "key press event initialization" {
    const event = x11.protocol.Event.KeyPress{
        .detail = 24,
        .sequence = 100,
        .time = 12345,
        .root = 0x90,
        .event = 0x00400001,
        .child = 0,
        .root_x = 500,
        .root_y = 300,
        .event_x = 10,
        .event_y = 20,
        .state = 0,
        .same_screen = 1,
    };

    try std.testing.expectEqual(@as(u8, 2), event.code);
    try std.testing.expectEqual(@as(u8, 24), event.detail);
    try std.testing.expectEqual(@as(u32, 12345), event.time);
}

test "expose event initialization" {
    const event = x11.protocol.Event.Expose{
        .sequence = 50,
        .window = 0x00400001,
        .x = 10,
        .y = 20,
        .width = 100,
        .height = 80,
        .count = 0,
    };

    try std.testing.expectEqual(@as(u8, 12), event.code);
    try std.testing.expectEqual(@as(u32, 0x00400001), event.window);
    try std.testing.expectEqual(@as(u16, 100), event.width);
}

test "all 34 event structures are 32 bytes" {
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.KeyPress));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.KeyRelease));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ButtonPress));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ButtonRelease));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.MotionNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.EnterNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.LeaveNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.FocusIn));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.FocusOut));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.KeymapNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.Expose));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.GraphicsExposure));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.NoExposure));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.VisibilityNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.CreateNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.DestroyNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.UnmapNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.MapNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.MapRequest));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ReparentNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ConfigureNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ConfigureRequest));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.GravityNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ResizeRequest));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.CirculateNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.CirculateRequest));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.PropertyNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.SelectionClear));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.SelectionRequest));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.SelectionNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ColormapNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.ClientMessage));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.MappingNotify));
    try std.testing.expectEqual(32, @sizeOf(x11.protocol.Event.GenericEvent));
}

test "selection events initialization" {
    const clear_event = x11.protocol.Event.SelectionClear{
        .sequence = 10,
        .time = 1000,
        .owner = 0x400001,
        .selection = 1,
    };
    try std.testing.expectEqual(@as(u8, 29), clear_event.code);
    try std.testing.expectEqual(@as(u32, 1000), clear_event.time);

    const request_event = x11.protocol.Event.SelectionRequest{
        .sequence = 11,
        .time = 1001,
        .owner = 0x400001,
        .requestor = 0x400002,
        .selection = 1,
        .target = 2,
        .property = 3,
    };
    try std.testing.expectEqual(@as(u8, 30), request_event.code);
    try std.testing.expectEqual(@as(u32, 0x400002), request_event.requestor);

    const notify_event = x11.protocol.Event.SelectionNotify{
        .sequence = 12,
        .time = 1002,
        .requestor = 0x400002,
        .selection = 1,
        .target = 2,
        .property = 3,
    };
    try std.testing.expectEqual(@as(u8, 31), notify_event.code);
    try std.testing.expectEqual(@as(u32, 3), notify_event.property);
}

test "window manager events initialization" {
    const map_request = x11.protocol.Event.MapRequest{
        .sequence = 20,
        .parent = 0x90,
        .window = 0x400001,
    };
    try std.testing.expectEqual(@as(u8, 20), map_request.code);
    try std.testing.expectEqual(@as(u32, 0x90), map_request.parent);

    const configure_request = x11.protocol.Event.ConfigureRequest{
        .sequence = 21,
        .parent = 0x90,
        .window = 0x400001,
        .sibling = 0,
        .x = 10,
        .y = 20,
        .width = 640,
        .height = 480,
        .border_width = 2,
        .value_mask = 0x000F,
    };
    try std.testing.expectEqual(@as(u8, 23), configure_request.code);
    try std.testing.expectEqual(@as(u16, 640), configure_request.width);

    const reparent_notify = x11.protocol.Event.ReparentNotify{
        .sequence = 22,
        .event = 0x90,
        .window = 0x400001,
        .parent = 0x90,
        .x = 0,
        .y = 0,
        .override_redirect = 0,
    };
    try std.testing.expectEqual(@as(u8, 21), reparent_notify.code);
}

test "visibility and exposure events" {
    const visibility = x11.protocol.Event.VisibilityNotify{
        .sequence = 30,
        .window = 0x400001,
        .state = 0,
    };
    try std.testing.expectEqual(@as(u8, 15), visibility.code);

    const graphics_exposure = x11.protocol.Event.GraphicsExposure{
        .sequence = 31,
        .drawable = 0x400001,
        .x = 10,
        .y = 20,
        .width = 100,
        .height = 80,
        .minor_opcode = 62,
        .count = 0,
        .major_opcode = 0,
    };
    try std.testing.expectEqual(@as(u8, 13), graphics_exposure.code);
    try std.testing.expectEqual(@as(u16, 62), graphics_exposure.minor_opcode);

    const no_exposure = x11.protocol.Event.NoExposure{
        .sequence = 32,
        .drawable = 0x400001,
        .minor_opcode = 62,
        .major_opcode = 0,
    };
    try std.testing.expectEqual(@as(u8, 14), no_exposure.code);
}

test "colormap and client message events" {
    const colormap = x11.protocol.Event.ColormapNotify{
        .sequence = 40,
        .window = 0x400001,
        .colormap = 0x20,
        .new = 1,
        .state = 0,
    };
    try std.testing.expectEqual(@as(u8, 32), colormap.code);
    try std.testing.expectEqual(@as(u8, 1), colormap.new);

    const client_msg = x11.protocol.Event.ClientMessage{
        .sequence = 41,
        .window = 0x400001,
        .type = 1,
        .data = undefined,
    };
    try std.testing.expectEqual(@as(u8, 33), client_msg.code);
}

test "mapping notify event" {
    const mapping = x11.protocol.Event.MappingNotify{
        .sequence = 50,
        .request = 0,
        .first_keycode = 8,
        .count = 248,
    };
    try std.testing.expectEqual(@as(u8, 34), mapping.code);
    try std.testing.expectEqual(@as(u8, 8), mapping.first_keycode);
    try std.testing.expectEqual(@as(u8, 248), mapping.count);
}

test "reply structures for queries" {
    const query_tree = x11.protocol.Reply.QueryTree{
        .sequence = 1,
        .root = 0x90,
        .parent = 0x90,
        .children_len = 0,
    };
    try std.testing.expectEqual(@as(u8, 1), query_tree.reply_type);
    try std.testing.expectEqual(@as(u32, 0x90), query_tree.root);

    const query_pointer = x11.protocol.Reply.QueryPointer{
        .same_screen = 1,
        .sequence = 2,
        .root = 0x90,
        .child = 0,
        .root_x = 500,
        .root_y = 300,
        .win_x = 10,
        .win_y = 20,
        .mask = 0,
    };
    try std.testing.expectEqual(@as(i16, 500), query_pointer.root_x);
    try std.testing.expectEqual(@as(i16, 10), query_pointer.win_x);
}

test "grab replies" {
    const grab_pointer = x11.protocol.Reply.GrabPointer{
        .status = 0,
        .sequence = 1,
    };
    try std.testing.expectEqual(@as(u8, 0), grab_pointer.status);

    const grab_keyboard = x11.protocol.Reply.GrabKeyboard{
        .status = 0,
        .sequence = 1,
    };
    try std.testing.expectEqual(@as(u8, 0), grab_keyboard.status);
}

test "font query replies" {
    const list_fonts = x11.protocol.Reply.ListFonts{
        .sequence = 1,
        .names_len = 5,
    };
    try std.testing.expectEqual(@as(u16, 5), list_fonts.names_len);

    const query_font = x11.protocol.Reply.QueryFont{
        .sequence = 2,
        .min_bounds = undefined,
        .max_bounds = undefined,
        .min_char_or_byte2 = 32,
        .max_char_or_byte2 = 126,
        .default_char = 0,
        .properties_len = 0,
        .draw_direction = 0,
        .min_byte1 = 0,
        .max_byte1 = 0,
        .all_chars_exist = 0,
        .font_ascent = 12,
        .font_descent = 3,
        .char_infos_len = 95,
    };
    try std.testing.expectEqual(@as(u16, 32), query_font.min_char_or_byte2);
    try std.testing.expectEqual(@as(i16, 12), query_font.font_ascent);
}

test "color allocation replies" {
    const alloc_color = x11.protocol.Reply.AllocColor{
        .sequence = 1,
        .red = 0xFFFF,
        .green = 0x0000,
        .blue = 0x0000,
        .pixel = 0xFF0000,
    };
    try std.testing.expectEqual(@as(u16, 0xFFFF), alloc_color.red);
    try std.testing.expectEqual(@as(u32, 0xFF0000), alloc_color.pixel);

    const alloc_named = x11.protocol.Reply.AllocNamedColor{
        .sequence = 2,
        .pixel = 0xFF0000,
        .exact_red = 0xFFFF,
        .exact_green = 0x0000,
        .exact_blue = 0x0000,
        .visual_red = 0xFF00,
        .visual_green = 0x0000,
        .visual_blue = 0x0000,
    };
    try std.testing.expectEqual(@as(u16, 0xFFFF), alloc_named.exact_red);
    try std.testing.expectEqual(@as(u16, 0xFF00), alloc_named.visual_red);

    const lookup = x11.protocol.Reply.LookupColor{
        .sequence = 3,
        .exact_red = 0xFFFF,
        .exact_green = 0x8000,
        .exact_blue = 0x0000,
        .visual_red = 0xFF00,
        .visual_green = 0x8000,
        .visual_blue = 0x0000,
    };
    try std.testing.expectEqual(@as(u16, 0x8000), lookup.exact_green);
}

test "keyboard and pointer control replies" {
    const get_keyboard_control = x11.protocol.Reply.GetKeyboardControl{
        .global_auto_repeat = 1,
        .sequence = 1,
        .led_mask = 0,
        .key_click_percent = 0,
        .bell_percent = 50,
        .bell_pitch = 400,
        .bell_duration = 100,
        .auto_repeats = undefined,
    };
    try std.testing.expectEqual(@as(u8, 50), get_keyboard_control.bell_percent);
    try std.testing.expectEqual(@as(u16, 400), get_keyboard_control.bell_pitch);

    const get_pointer_control = x11.protocol.Reply.GetPointerControl{
        .sequence = 1,
        .acceleration_numerator = 2,
        .acceleration_denominator = 1,
        .threshold = 4,
    };
    try std.testing.expectEqual(@as(u16, 2), get_pointer_control.acceleration_numerator);
    try std.testing.expectEqual(@as(u16, 4), get_pointer_control.threshold);
}

test "extension system replies" {
    const query_extension = x11.protocol.Reply.QueryExtension{
        .sequence = 1,
        .present = 1,
        .major_opcode = 128,
        .first_event = 64,
        .first_error = 0,
    };
    try std.testing.expectEqual(@as(u8, 1), query_extension.present);
    try std.testing.expectEqual(@as(u8, 128), query_extension.major_opcode);
    try std.testing.expectEqual(@as(u8, 64), query_extension.first_event);

    const list_extensions = x11.protocol.Reply.ListExtensions{
        .names_count = 20,
        .sequence = 2,
    };
    try std.testing.expectEqual(@as(u8, 20), list_extensions.names_count);
}

test "grab mode enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.GrabMode.Sync));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.GrabMode.Async));
}

test "visual class enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.VisualClass.StaticGray));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.VisualClass.GrayScale));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.VisualClass.StaticColor));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.VisualClass.PseudoColor));
    try std.testing.expectEqual(4, @intFromEnum(x11.protocol.VisualClass.TrueColor));
    try std.testing.expectEqual(5, @intFromEnum(x11.protocol.VisualClass.DirectColor));
}

test "image format enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.ImageFormat.Bitmap));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.ImageFormat.XYPixmap));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.ImageFormat.ZPixmap));
}

test "line style enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.LineStyle.Solid));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.LineStyle.OnOffDash));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.LineStyle.DoubleDash));
}

test "cap style enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.CapStyle.NotLast));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.CapStyle.Butt));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.CapStyle.Round));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.CapStyle.Projecting));
}

test "join style enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.JoinStyle.Miter));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.JoinStyle.Round));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.JoinStyle.Bevel));
}

test "fill style and rule enums" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.FillStyle.Solid));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.FillStyle.Tiled));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.FillStyle.Stippled));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.FillStyle.OpaqueStippled));

    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.FillRule.EvenOdd));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.FillRule.Winding));
}

test "coordinate mode enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.CoordMode.Origin));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.CoordMode.Previous));
}

test "polygon shape enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.PolyShape.Complex));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.PolyShape.Nonconvex));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.PolyShape.Convex));
}

test "colormap allocation enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.ColormapAlloc.None));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.ColormapAlloc.All));
}

test "mapping request enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.MappingRequest.Modifier));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.MappingRequest.Keyboard));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.MappingRequest.Pointer));
}

test "place enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.Place.Top));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.Place.Bottom));
}

test "visibility enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.Visibility.Unobscured));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.Visibility.PartiallyObscured));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.Visibility.FullyObscured));
}

test "focus mode and detail enums" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.FocusMode.Normal));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.FocusMode.WhileGrabbed));
    try std.testing.expectEqual(2, @intFromEnum(x11.protocol.FocusMode.Grab));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.FocusMode.Ungrab));

    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.FocusDetail.Ancestor));
    try std.testing.expectEqual(5, @intFromEnum(x11.protocol.FocusDetail.Pointer));
    try std.testing.expectEqual(7, @intFromEnum(x11.protocol.FocusDetail.None));
}

test "input focus enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.InputFocus.None));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.InputFocus.PointerRoot));
}

test "allow events mode enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.AllowEventsMode.AsyncPointer));
    try std.testing.expectEqual(3, @intFromEnum(x11.protocol.AllowEventsMode.AsyncKeyboard));
    try std.testing.expectEqual(6, @intFromEnum(x11.protocol.AllowEventsMode.AsyncBoth));
}

test "host mode and family enums" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.HostMode.Insert));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.HostMode.Delete));

    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.HostFamily.Internet));
    try std.testing.expectEqual(6, @intFromEnum(x11.protocol.HostFamily.InternetV6));
}

test "access control enum" {
    try std.testing.expectEqual(0, @intFromEnum(x11.protocol.AccessControl.Disable));
    try std.testing.expectEqual(1, @intFromEnum(x11.protocol.AccessControl.Enable));
}

test "button mask packed struct" {
    var mask = x11.protocol.ButtonMask{};
    try std.testing.expectEqual(false, mask.button1);
    try std.testing.expectEqual(false, mask.shift);

    mask.button1 = true;
    mask.button2 = true;
    mask.shift = true;
    mask.control = true;

    try std.testing.expectEqual(true, mask.button1);
    try std.testing.expectEqual(true, mask.button2);
    try std.testing.expectEqual(true, mask.shift);
    try std.testing.expectEqual(true, mask.control);
    try std.testing.expectEqual(false, mask.button3);
}
