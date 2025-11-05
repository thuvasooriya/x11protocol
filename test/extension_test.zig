const std = @import("std");
const x11 = @import("x11_protocol_zig");

test "extension protocol with RENDER" {
    const P = x11.extension.Protocol(&.{x11.extension.RENDER});

    try std.testing.expectEqual(@as(usize, 1), P.Extensions.len);

    const render = P.getExtension("RENDER");
    try std.testing.expect(render != null);
    try std.testing.expectEqualStrings("RENDER", render.?.name);
}

test "extension protocol with multiple extensions" {
    const P = x11.extension.Protocol(&.{
        x11.extension.RENDER,
        x11.extension.RANDR,
        x11.extension.XFIXES,
    });

    try std.testing.expectEqual(@as(usize, 3), P.Extensions.len);

    const render = P.getExtension("RENDER");
    try std.testing.expect(render != null);

    const randr = P.getExtension("RANDR");
    try std.testing.expect(randr != null);

    const xfixes = P.getExtension("XFIXES");
    try std.testing.expect(xfixes != null);
}

test "RENDER extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.RENDER.PictType.Indexed));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.RENDER.PictType.Direct));

    try std.testing.expectEqual(3, @intFromEnum(x11.extension.RENDER.PictOp.Over));
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.RENDER.Repeat.None));
}

test "RANDR extension constants" {
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.RANDR.Rotation.Rotate_0));
    try std.testing.expectEqual(2, @intFromEnum(x11.extension.RANDR.Rotation.Rotate_90));
    try std.testing.expectEqual(4, @intFromEnum(x11.extension.RANDR.Rotation.Rotate_180));

    try std.testing.expectEqual(0, @intFromEnum(x11.extension.RANDR.Connection.Connected));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.RANDR.Connection.Disconnected));
}

test "XFIXES extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.XFIXES.SaveSetMode.Insert));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.XFIXES.SaveSetMode.Delete));

    try std.testing.expectEqual(0, @intFromEnum(x11.extension.XFIXES.RegionEnum.CreateNone));
}

test "DAMAGE extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.DAMAGE.ReportLevel.RawRectangles));
    try std.testing.expectEqual(3, @intFromEnum(x11.extension.DAMAGE.ReportLevel.NonEmpty));
}

test "SHAPE extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.SHAPE.Kind.Bounding));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.SHAPE.Kind.Clip));

    try std.testing.expectEqual(0, @intFromEnum(x11.extension.SHAPE.Op.Set));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.SHAPE.Op.Union));
}

test "COMPOSITE extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.COMPOSITE.Redirect.Automatic));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.COMPOSITE.Redirect.Manual));
}

test "XINPUT2 extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.XINPUT2.DeviceUse.IsXPointer));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.XINPUT2.DeviceUse.IsXKeyboard));

    try std.testing.expectEqual(0, @intFromEnum(x11.extension.XINPUT2.InputClass.Key));
    try std.testing.expectEqual(8, @intFromEnum(x11.extension.XINPUT2.InputClass.Touch));
}

test "GLX extension constants" {
    try std.testing.expectEqual(0x00000001, @intFromEnum(x11.extension.GLX.DrawableType.Window));
    try std.testing.expectEqual(0x00000002, @intFromEnum(x11.extension.GLX.DrawableType.Pixmap));
    try std.testing.expectEqual(0x00000004, @intFromEnum(x11.extension.GLX.DrawableType.Pbuffer));
}

test "all common extensions in protocol" {
    const P = x11.extension.Protocol(&.{
        x11.extension.RENDER,
        x11.extension.RANDR,
        x11.extension.XFIXES,
        x11.extension.DAMAGE,
        x11.extension.SHAPE,
        x11.extension.COMPOSITE,
        x11.extension.XINPUT2,
        x11.extension.GLX,
        x11.extension.XKB,
        x11.extension.SYNC,
        x11.extension.MIT_SHM,
        x11.extension.XTEST,
        x11.extension.DPMS,
        x11.extension.XVIDEO,
        x11.extension.DRI2,
    });

    try std.testing.expectEqual(@as(usize, 15), P.Extensions.len);
}

test "RENDER request structures" {
    const query_version = x11.extension.RENDER.Request.QueryVersion{
        .client_major = 0,
        .client_minor = 11,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.RENDER.Opcode.QueryVersion));

    const create_picture = x11.extension.RENDER.Request.CreatePicture{
        .length = 5,
        .pid = 0x12345678,
        .drawable = 0xabcdef00,
        .format = 0x00000021,
        .value_mask = 0,
    };
    try std.testing.expectEqual(@as(usize, 20), @sizeOf(@TypeOf(create_picture)));

    const composite = x11.extension.RENDER.Request.Composite{
        .op = .Over,
        .src = 0x100,
        .mask = 0x200,
        .dst = 0x300,
        .src_x = 10,
        .src_y = 20,
        .mask_x = 0,
        .mask_y = 0,
        .dst_x = 100,
        .dst_y = 200,
        .width = 400,
        .height = 300,
    };
    try std.testing.expectEqual(@as(usize, 36), @sizeOf(@TypeOf(composite)));
}

test "RENDER reply structures" {
    const query_version_reply = x11.extension.RENDER.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 0,
        .minor_version = 11,
        .pad2 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));
}

test "RANDR request structures" {
    const query_version = x11.extension.RANDR.Request.QueryVersion{
        .major_version = 1,
        .minor_version = 5,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));

    const get_screen_resources = x11.extension.RANDR.Request.GetScreenResources{
        .window = 0x00000291,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(get_screen_resources)));

    const set_crtc_config = x11.extension.RANDR.Request.SetCrtcConfig{
        .length = 7,
        .crtc = 0x63,
        .timestamp = 0,
        .config_timestamp = 12345,
        .x = 0,
        .y = 0,
        .mode = 0x4d,
        .rotation = @intFromEnum(x11.extension.RANDR.Rotation.Rotate_0),
    };
    try std.testing.expectEqual(@as(usize, 28), @sizeOf(@TypeOf(set_crtc_config)));
}

test "RANDR reply structures" {
    const query_version_reply = x11.extension.RANDR.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 1,
        .minor_version = 5,
        .pad2 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));

    const get_crtc_info_reply = x11.extension.RANDR.Reply.GetCrtcInfo{
        .response_type = 1,
        .status = 0,
        .sequence = 1,
        .length = 0,
        .timestamp = 12345,
        .x = 0,
        .y = 0,
        .width = 1920,
        .height = 1080,
        .mode = 0x4d,
        .rotation = @intFromEnum(x11.extension.RANDR.Rotation.Rotate_0),
        .rotations = 0x0f,
        .num_outputs = 1,
        .num_possible_outputs = 1,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(get_crtc_info_reply)));
}

test "XFIXES request structures" {
    const query_version = x11.extension.XFIXES.Request.QueryVersion{
        .client_major = 5,
        .client_minor = 0,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));

    const create_region = x11.extension.XFIXES.Request.CreateRegion{
        .length = 2,
        .region = 0x12345678,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(create_region)));

    const destroy_region = x11.extension.XFIXES.Request.DestroyRegion{
        .region = 0x12345678,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(destroy_region)));

    const hide_cursor = x11.extension.XFIXES.Request.HideCursor{
        .window = 0x00000291,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(hide_cursor)));

    const create_barrier = x11.extension.XFIXES.Request.CreatePointerBarrier{
        .length = 7,
        .barrier = 0x100,
        .window = 0x200,
        .x1 = 0,
        .y1 = 0,
        .x2 = 1920,
        .y2 = 1080,
        .directions = 0,
    };
    try std.testing.expectEqual(@as(usize, 28), @sizeOf(@TypeOf(create_barrier)));
}

test "XFIXES reply structures" {
    const query_version_reply = x11.extension.XFIXES.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 5,
        .minor_version = 0,
        .pad2 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));
}

test "DAMAGE request structures" {
    const query_version = x11.extension.DAMAGE.Request.QueryVersion{
        .client_major = 1,
        .client_minor = 1,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));

    const create = x11.extension.DAMAGE.Request.Create{
        .damage = 0x100,
        .drawable = 0x200,
        .level = .BoundingBox,
    };
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(@TypeOf(create)));

    const destroy = x11.extension.DAMAGE.Request.Destroy{
        .damage = 0x100,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(destroy)));

    const subtract = x11.extension.DAMAGE.Request.Subtract{
        .damage = 0x100,
        .repair = 0x200,
        .parts = 0x300,
    };
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(@TypeOf(subtract)));
}

test "DAMAGE reply structures" {
    const query_version_reply = x11.extension.DAMAGE.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 1,
        .minor_version = 1,
        .pad2 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));
}

test "SHAPE request structures" {
    const query_version = x11.extension.SHAPE.Request.QueryVersion{};
    try std.testing.expectEqual(@as(usize, 4), @sizeOf(@TypeOf(query_version)));

    const rectangles = x11.extension.SHAPE.Request.Rectangles{
        .length = 4,
        .operation = .Set,
        .destination_kind = .Bounding,
        .ordering = 0,
        .destination_window = 0x291,
        .x_offset = 0,
        .y_offset = 0,
    };
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(@TypeOf(rectangles)));

    const mask = x11.extension.SHAPE.Request.Mask{
        .operation = .Set,
        .destination_kind = .Bounding,
        .destination_window = 0x291,
        .x_offset = 0,
        .y_offset = 0,
        .source_bitmap = 0x100,
    };
    try std.testing.expectEqual(@as(usize, 20), @sizeOf(@TypeOf(mask)));

    const combine = x11.extension.SHAPE.Request.Combine{
        .operation = .Union,
        .destination_kind = .Bounding,
        .source_kind = .Bounding,
        .destination_window = 0x291,
        .x_offset = 0,
        .y_offset = 0,
        .source_window = 0x292,
    };
    try std.testing.expectEqual(@as(usize, 20), @sizeOf(@TypeOf(combine)));
}

test "SHAPE reply structures" {
    const query_version_reply = x11.extension.SHAPE.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 1,
        .minor_version = 1,
        .pad2 = [_]u8{0} ** 20,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));

    const query_extents_reply = x11.extension.SHAPE.Reply.QueryExtents{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .bounding_shaped = 1,
        .clip_shaped = 0,
        .pad2 = 0,
        .bounding_shape_extents_x = 0,
        .bounding_shape_extents_y = 0,
        .bounding_shape_extents_width = 100,
        .bounding_shape_extents_height = 100,
        .clip_shape_extents_x = 0,
        .clip_shape_extents_y = 0,
        .clip_shape_extents_width = 0,
        .clip_shape_extents_height = 0,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_extents_reply)));
}

test "COMPOSITE request structures" {
    const query_version = x11.extension.COMPOSITE.Request.QueryVersion{
        .client_major = 0,
        .client_minor = 4,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));

    const redirect_window = x11.extension.COMPOSITE.Request.RedirectWindow{
        .window = 0x291,
        .update = .Manual,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(redirect_window)));

    const redirect_subwindows = x11.extension.COMPOSITE.Request.RedirectSubwindows{
        .window = 0x291,
        .update = .Automatic,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(redirect_subwindows)));

    const name_window_pixmap = x11.extension.COMPOSITE.Request.NameWindowPixmap{
        .window = 0x291,
        .pixmap = 0x100,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(name_window_pixmap)));

    const get_overlay_window = x11.extension.COMPOSITE.Request.GetOverlayWindow{
        .window = 0x291,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(get_overlay_window)));
}

test "COMPOSITE reply structures" {
    const query_version_reply = x11.extension.COMPOSITE.Reply.QueryVersion{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 0,
        .minor_version = 4,
        .pad2 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));

    const get_overlay_window_reply = x11.extension.COMPOSITE.Reply.GetOverlayWindow{
        .response_type = 1,
        .pad1 = 0,
        .sequence = 1,
        .length = 0,
        .overlay_win = 0x300,
        .pad2 = [_]u8{0} ** 20,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(get_overlay_window_reply)));
}

test "XKB extension constants" {
    try std.testing.expectEqual(1 << 0, @intFromEnum(x11.extension.XKB.MapPart.KeyTypes));
    try std.testing.expectEqual(1 << 1, @intFromEnum(x11.extension.XKB.MapPart.KeySyms));
}

test "XKB request structures" {
    const use_extension = x11.extension.XKB.Request.UseExtension{
        .major_opcode = 135,
        .length = 2,
        .wanted_major = 1,
        .wanted_minor = 0,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(use_extension)));

    const get_state = x11.extension.XKB.Request.GetState{
        .major_opcode = 135,
        .length = 2,
        .device_spec = 0,
        .pad0 = 0,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(get_state)));
}

test "XKB reply structures" {
    const use_extension_reply = x11.extension.XKB.Reply.UseExtension{
        .response_type = 1,
        .supported = 1,
        .sequence = 1,
        .length = 0,
        .server_major = 1,
        .server_minor = 0,
        .pad0 = [_]u8{0} ** 20,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(use_extension_reply)));
}

test "SYNC extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.SYNC.ValueType.Absolute));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.SYNC.ValueType.Relative));
}

test "SYNC request structures" {
    const initialize = x11.extension.SYNC.Request.Initialize{
        .major_opcode = 135,
        .length = 2,
        .desired_major = 3,
        .desired_minor = 1,
        .pad0 = 0,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(initialize)));

    const create_counter = x11.extension.SYNC.Request.CreateCounter{
        .major_opcode = 135,
        .length = 4,
        .id = 0x100,
        .initial_value = .{ .lo = 0, .hi = 0 },
    };
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(@TypeOf(create_counter)));
}

test "SYNC reply structures" {
    const initialize_reply = x11.extension.SYNC.Reply.Initialize{
        .response_type = 1,
        .pad0 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 3,
        .minor_version = 1,
        .pad1 = [_]u8{0} ** 22,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(initialize_reply)));
}

test "MIT_SHM request structures" {
    const query_version = x11.extension.MIT_SHM.Request.QueryVersion{
        .major_opcode = 135,
        .length = 1,
    };
    try std.testing.expectEqual(@as(usize, 4), @sizeOf(@TypeOf(query_version)));

    const attach = x11.extension.MIT_SHM.Request.Attach{
        .major_opcode = 135,
        .length = 4,
        .shmseg = 0x100,
        .shmid = 12345,
        .read_only = 0,
        .pad0 = [_]u8{0} ** 3,
    };
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(@TypeOf(attach)));
}

test "MIT_SHM reply structures" {
    const query_version_reply = x11.extension.MIT_SHM.Reply.QueryVersion{
        .response_type = 1,
        .shared_pixmaps = 1,
        .sequence = 1,
        .length = 0,
        .major_version = 1,
        .minor_version = 2,
        .uid = 1000,
        .gid = 1000,
        .pixmap_format = 2,
        .pad0 = [_]u8{0} ** 15,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));
}

test "XTEST request structures" {
    const get_version = x11.extension.XTEST.Request.GetVersion{
        .major_opcode = 135,
        .length = 2,
        .major_version = 2,
        .pad0 = 0,
        .minor_version = 2,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(get_version)));

    const fake_input = x11.extension.XTEST.Request.FakeInput{
        .major_opcode = 135,
        .length = 9,
        .event_type = 2,
        .detail = 1,
        .pad0 = 0,
        .time = 0,
        .root = 0,
        .pad1 = [_]u8{0} ** 8,
        .root_x = 100,
        .root_y = 200,
        .pad2 = [_]u8{0} ** 7,
        .deviceid = 0,
    };
    try std.testing.expectEqual(@as(usize, 36), @sizeOf(@TypeOf(fake_input)));
}

test "XTEST reply structures" {
    const get_version_reply = x11.extension.XTEST.Reply.GetVersion{
        .response_type = 1,
        .major_version = 2,
        .sequence = 1,
        .length = 0,
        .minor_version = 2,
        .pad0 = [_]u8{0} ** 22,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(get_version_reply)));
}

test "DPMS extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.DPMS.DPMSMode.On));
    try std.testing.expectEqual(3, @intFromEnum(x11.extension.DPMS.DPMSMode.Off));
}

test "DPMS request structures" {
    const get_version = x11.extension.DPMS.Request.GetVersion{
        .major_opcode = 135,
        .length = 2,
        .client_major_version = 1,
        .client_minor_version = 1,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(get_version)));

    const force_level = x11.extension.DPMS.Request.ForceLevel{
        .major_opcode = 135,
        .length = 2,
        .power_level = 0,
        .pad0 = 0,
    };
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(@TypeOf(force_level)));
}

test "DPMS reply structures" {
    const get_version_reply = x11.extension.DPMS.Reply.GetVersion{
        .response_type = 1,
        .pad0 = 0,
        .sequence = 1,
        .length = 0,
        .server_major_version = 1,
        .server_minor_version = 1,
        .pad1 = [_]u8{0} ** 20,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(get_version_reply)));
}

test "XVIDEO extension constants" {
    try std.testing.expectEqual(1 << 0, @intFromEnum(x11.extension.XVIDEO.VideoType.InputMask));
    try std.testing.expectEqual(1 << 4, @intFromEnum(x11.extension.XVIDEO.VideoType.ImageMask));
}

test "XVIDEO request structures" {
    const query_extension = x11.extension.XVIDEO.Request.QueryExtension{
        .major_opcode = 135,
        .length = 1,
    };
    try std.testing.expectEqual(@as(usize, 4), @sizeOf(@TypeOf(query_extension)));

    const grab_port = x11.extension.XVIDEO.Request.GrabPort{
        .major_opcode = 135,
        .length = 3,
        .port = 0x100,
        .time = 0,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(grab_port)));
}

test "XVIDEO reply structures" {
    const query_extension_reply = x11.extension.XVIDEO.Reply.QueryExtension{
        .response_type = 1,
        .pad0 = 0,
        .sequence = 1,
        .length = 0,
        .major = 2,
        .minor = 2,
        .pad1 = [_]u8{0} ** 20,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_extension_reply)));
}

test "DRI2 extension constants" {
    try std.testing.expectEqual(0, @intFromEnum(x11.extension.DRI2.Attachment.BufferFrontLeft));
    try std.testing.expectEqual(1, @intFromEnum(x11.extension.DRI2.EventType.ExchangeComplete));
}

test "DRI2 request structures" {
    const query_version = x11.extension.DRI2.Request.QueryVersion{
        .major_opcode = 135,
        .length = 3,
        .major_version = 1,
        .minor_version = 4,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(query_version)));

    const connect = x11.extension.DRI2.Request.Connect{
        .major_opcode = 135,
        .length = 3,
        .window = 0x291,
        .driver_type = 0,
    };
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(@TypeOf(connect)));
}

test "DRI2 reply structures" {
    const query_version_reply = x11.extension.DRI2.Reply.QueryVersion{
        .response_type = 1,
        .pad0 = 0,
        .sequence = 1,
        .length = 0,
        .major_version = 1,
        .minor_version = 4,
        .pad1 = [_]u8{0} ** 16,
    };
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(@TypeOf(query_version_reply)));
}
