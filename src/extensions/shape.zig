const std = @import("std");

pub const name = "SHAPE";

pub const Kind = enum(u8) {
    bounding = 0,
    clip = 1,
    input = 2,
};

pub const Op = enum(u8) {
    set = 0,
    union_ = 1,
    intersect = 2,
    subtract = 3,
    invert = 4,
};

pub const Opcode = enum(u8) {
    query_version = 0,
    rectangles = 1,
    mask = 2,
    combine = 3,
    offset = 4,
    query_extents = 5,
    select_input = 6,
    input_selected = 7,
    get_rectangles = 8,
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_version),
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const Rectangles = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.rectangles),
        length: u16,
        operation: u8,
        destination_kind: u8,
        ordering: u8,
        pad: u8 = 0,
        destination_window: u32,
        x_offset: i16,
        y_offset: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const Mask = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.mask),
        length: u16 = 5,
        operation: u8,
        destination_kind: u8,
        pad: u16 = 0,
        destination_window: u32,
        x_offset: i16,
        y_offset: i16,
        source_bitmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const Combine = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.combine),
        length: u16 = 5,
        operation: u8,
        destination_kind: u8,
        source_kind: u8,
        pad: u8 = 0,
        destination_window: u32,
        x_offset: i16,
        y_offset: i16,
        source_window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const Offset = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.offset),
        length: u16 = 4,
        destination_kind: u8,
        pad: [3]u8 = [_]u8{0} ** 3,
        destination_window: u32,
        x_offset: i16,
        y_offset: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const QueryExtents = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_extents),
        length: u16 = 2,
        destination_window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SelectInput = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.select_input),
        length: u16 = 3,
        destination_window: u32,
        enable: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const InputSelected = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.input_selected),
        length: u16 = 2,
        destination_window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetRectangles = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_rectangles),
        length: u16 = 3,
        window: u32,
        source_kind: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };
};

pub const Reply = struct {
    pub const QueryVersion = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        major_version: u16,
        minor_version: u16,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryExtents = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        bounding_shaped: u8,
        clip_shaped: u8,
        pad2: u16 = 0,
        bounding_shape_extents_x: i16,
        bounding_shape_extents_y: i16,
        bounding_shape_extents_width: u16,
        bounding_shape_extents_height: u16,
        clip_shape_extents_x: i16,
        clip_shape_extents_y: i16,
        clip_shape_extents_width: u16,
        clip_shape_extents_height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const InputSelected = extern struct {
        response_type: u8 = 1,
        enabled: u8,
        sequence: u16,
        length: u32 = 0,
        pad: [24]u8 = [_]u8{0} ** 24,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetRectangles = extern struct {
        response_type: u8 = 1,
        ordering: u8,
        sequence: u16,
        length: u32,
        rectangles_len: u32,
        pad: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const Notify = extern struct {
        response_type: u8,
        shape_kind: u8,
        sequence: u16,
        affected_window: u32,
        extents_x: i16,
        extents_y: i16,
        extents_width: u16,
        extents_height: u16,
        server_time: u32,
        shaped: u8,
        pad: [11]u8 = [_]u8{0} ** 11,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
