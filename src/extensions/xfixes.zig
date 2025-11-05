const std = @import("std");

pub const name = "XFIXES";

pub const Region = u32;
pub const Barrier = u32;

pub const SaveSetMode = enum(u8) {
    insert = 0,
    delete = 1,
};

pub const SaveSetTarget = enum(u8) {
    nearest = 0,
    root = 1,
};

pub const SaveSetMapping = enum(u8) {
    map = 0,
    unmap = 1,
};

pub const SelectionEvent = enum(u32) {
    set_selection_owner = 1,
    selection_window_destroy = 2,
    selection_client_close = 4,
};

pub const CursorNotify = enum(u32) {
    display_cursor = 1,
};

pub const BarrierDirections = enum(u32) {
    positive_x = 1,
    positive_y = 2,
    negative_x = 4,
    negative_y = 8,
};

pub const Opcode = enum(u8) {
    query_version = 0,
    change_save_set = 1,
    select_selection_input = 2,
    select_cursor_input = 3,
    get_cursor_image = 4,
    create_region = 5,
    create_region_from_bitmap = 6,
    create_region_from_window = 7,
    create_region_from_gc = 8,
    create_region_from_picture = 9,
    destroy_region = 10,
    set_region = 11,
    copy_region = 12,
    union_region = 13,
    intersect_region = 14,
    subtract_region = 15,
    invert_region = 16,
    translate_region = 17,
    region_extents = 18,
    fetch_region = 19,
    set_gc_clip_region = 20,
    set_window_shape_region = 21,
    set_picture_clip_region = 22,
    set_cursor_name = 23,
    get_cursor_name = 24,
    get_cursor_image_and_name = 25,
    change_cursor = 26,
    change_cursor_by_name = 27,
    expand_region = 28,
    hide_cursor = 29,
    show_cursor = 30,
    create_pointer_barrier = 31,
    delete_pointer_barrier = 32,
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_version),
        length: u16 = 3,
        client_major_version: u32,
        client_minor_version: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ChangeSaveSet = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.change_save_set),
        length: u16 = 3,
        mode: u8,
        target: u8,
        map: u8,
        pad: u8 = 0,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SelectSelectionInput = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.select_selection_input),
        length: u16 = 4,
        window: u32,
        selection: u32,
        event_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const SelectCursorInput = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.select_cursor_input),
        length: u16 = 3,
        window: u32,
        event_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetCursorImage = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_cursor_image),
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const CreateRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region),
        length: u16,
        region: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreateRegionFromBitmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region_from_bitmap),
        length: u16 = 3,
        region: Region,
        bitmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CreateRegionFromWindow = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region_from_window),
        length: u16 = 4,
        region: Region,
        window: u32,
        kind: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const CreateRegionFromGC = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region_from_gc),
        length: u16 = 3,
        region: Region,
        gc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CreateRegionFromPicture = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region_from_picture),
        length: u16 = 3,
        region: Region,
        picture: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const DestroyRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_region),
        length: u16 = 2,
        region: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_region),
        length: u16,
        region: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CopyRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.copy_region),
        length: u16 = 3,
        source: Region,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const UnionRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.union_region),
        length: u16 = 4,
        source1: Region,
        source2: Region,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const IntersectRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.intersect_region),
        length: u16 = 4,
        source1: Region,
        source2: Region,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const SubtractRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.subtract_region),
        length: u16 = 4,
        source1: Region,
        source2: Region,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const InvertRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.invert_region),
        length: u16 = 6,
        source: Region,
        bounds_x: i16,
        bounds_y: i16,
        bounds_width: u16,
        bounds_height: u16,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const TranslateRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.translate_region),
        length: u16 = 3,
        region: Region,
        dx: i16,
        dy: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const RegionExtents = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.region_extents),
        length: u16 = 3,
        source: Region,
        destination: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FetchRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.fetch_region),
        length: u16 = 2,
        region: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetGCClipRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_gc_clip_region),
        length: u16 = 4,
        gc: u32,
        region: Region,
        x_origin: i16,
        y_origin: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const SetWindowShapeRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_window_shape_region),
        length: u16 = 5,
        dest: u32,
        dest_kind: u8,
        pad: [3]u8 = [_]u8{0} ** 3,
        x_offset: i16,
        y_offset: i16,
        region: Region,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const SetPictureClipRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_picture_clip_region),
        length: u16 = 4,
        picture: u32,
        region: Region,
        x_origin: i16,
        y_origin: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const SetCursorName = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_cursor_name),
        length: u16,
        cursor: u32,
        nbytes: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetCursorName = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_cursor_name),
        length: u16 = 2,
        cursor: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetCursorImageAndName = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_cursor_image_and_name),
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const ChangeCursor = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.change_cursor),
        length: u16 = 3,
        source: u32,
        destination: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ChangeCursorByName = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.change_cursor_by_name),
        length: u16,
        src: u32,
        nbytes: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ExpandRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.expand_region),
        length: u16 = 5,
        source: Region,
        destination: Region,
        left: u16,
        right: u16,
        top: u16,
        bottom: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const HideCursor = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.hide_cursor),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ShowCursor = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.show_cursor),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreatePointerBarrier = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_pointer_barrier),
        length: u16,
        barrier: Barrier,
        window: u32,
        x1: u16,
        y1: u16,
        x2: u16,
        y2: u16,
        directions: u32,
        pad: u16 = 0,
        num_devices: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const DeletePointerBarrier = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.delete_pointer_barrier),
        length: u16 = 2,
        barrier: Barrier,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };
};

pub const Reply = struct {
    pub const QueryVersion = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        major_version: u32,
        minor_version: u32,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetCursorImage = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        xhot: u16,
        yhot: u16,
        cursor_serial: u32,
        pad2: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const FetchRegion = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        extents_x: i16,
        extents_y: i16,
        extents_width: u16,
        extents_height: u16,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetCursorName = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        atom: u32,
        nbytes: u16,
        pad2: [18]u8 = [_]u8{0} ** 18,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetCursorImageAndName = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        xhot: u16,
        yhot: u16,
        cursor_serial: u32,
        cursor_atom: u32,
        nbytes: u16,
        pad2: [2]u8 = [_]u8{0} ** 2,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const SelectionNotify = extern struct {
        response_type: u8,
        subtype: u8,
        sequence: u16,
        window: u32,
        owner: u32,
        selection: u32,
        timestamp: u32,
        selection_timestamp: u32,
        pad: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CursorNotifyEvent = extern struct {
        response_type: u8,
        subtype: u8,
        sequence: u16,
        window: u32,
        cursor_serial: u32,
        timestamp: u32,
        name: u32,
        pad: [12]u8 = [_]u8{0} ** 12,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const BadRegion = extern struct {
        response_type: u8 = 0,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8 = [_]u8{0} ** 21,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
