const std = @import("std");

pub const name = "RENDER";

pub const Picture = u32;
pub const PictFormat = u32;
pub const Glyph = u32;
pub const GlyphSet = u32;
pub const Fixed = i32;

pub const PictOp = enum(u8) {
    Clear = 0,
    Src = 1,
    Dst = 2,
    Over = 3,
    OverReverse = 4,
    In = 5,
    InReverse = 6,
    Out = 7,
    OutReverse = 8,
    Atop = 9,
    AtopReverse = 10,
    Xor = 11,
    Add = 12,
    Saturate = 13,
    _,
};

pub const PictType = enum(u8) {
    Indexed = 0,
    Direct = 1,
    _,
};

pub const Repeat = enum(u8) {
    None = 0,
    Normal = 1,
    Pad = 2,
    Reflect = 3,
    _,
};

pub const Opcode = enum(u8) {
    QueryVersion = 0,
    QueryPictFormats = 1,
    QueryPictIndexValues = 2,
    CreatePicture = 4,
    ChangePicture = 5,
    SetPictureClipRectangles = 6,
    FreePicture = 7,
    Composite = 8,
    Trapezoids = 10,
    Triangles = 11,
    TriStrip = 12,
    TriFan = 13,
    CreateGlyphSet = 17,
    ReferenceGlyphSet = 18,
    FreeGlyphSet = 19,
    AddGlyphs = 20,
    FreeGlyphs = 22,
    CompositeGlyphs8 = 23,
    CompositeGlyphs16 = 24,
    CompositeGlyphs32 = 25,
    FillRectangles = 26,
    CreateCursor = 27,
    SetPictureTransform = 28,
    QueryFilters = 29,
    SetPictureFilter = 30,
    CreateAnimCursor = 31,
    AddTraps = 32,
    CreateSolidFill = 33,
    CreateLinearGradient = 34,
    CreateRadialGradient = 35,
    CreateConicalGradient = 36,
    _,
};

pub const PictureAttributes = packed struct(u32) {
    repeat: bool = false,
    alpha_map: bool = false,
    alpha_x_origin: bool = false,
    alpha_y_origin: bool = false,
    clip_x_origin: bool = false,
    clip_y_origin: bool = false,
    clip_mask: bool = false,
    graphics_exposure: bool = false,
    subwindow_mode: bool = false,
    poly_edge: bool = false,
    poly_mode: bool = false,
    dither: bool = false,
    component_alpha: bool = false,
    _padding: u19 = 0,
};

pub const Color = extern struct {
    red: u16,
    green: u16,
    blue: u16,
    alpha: u16,
};

pub const PointFix = extern struct {
    x: Fixed,
    y: Fixed,
};

pub const LineFix = extern struct {
    p1: PointFix,
    p2: PointFix,
};

pub const Triangle = extern struct {
    p1: PointFix,
    p2: PointFix,
    p3: PointFix,
};

pub const Trapezoid = extern struct {
    top: Fixed,
    bottom: Fixed,
    left: LineFix,
    right: LineFix,
};

pub const Transform = extern struct {
    matrix11: Fixed,
    matrix12: Fixed,
    matrix13: Fixed,
    matrix21: Fixed,
    matrix22: Fixed,
    matrix23: Fixed,
    matrix31: Fixed,
    matrix32: Fixed,
    matrix33: Fixed,
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        client_major_version: u32,
        client_minor_version: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const QueryPictFormats = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const CreatePicture = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        pid: Picture,
        drawable: u32,
        format: PictFormat,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const ChangePicture = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        picture: Picture,
        value_mask: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SetPictureClipRectangles = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        picture: Picture,
        clip_x_origin: i16,
        clip_y_origin: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FreePicture = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        picture: Picture,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const Composite = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        op: PictOp,
        pad1: [3]u8,
        src: Picture,
        mask: Picture,
        dst: Picture,
        src_x: i16,
        src_y: i16,
        mask_x: i16,
        mask_y: i16,
        dst_x: i16,
        dst_y: i16,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 36);
        }
    };

    pub const FillRectangles = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        op: PictOp,
        pad1: [3]u8,
        dst: Picture,
        color: Color,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const Trapezoids = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        op: PictOp,
        pad1: [3]u8,
        src: Picture,
        dst: Picture,
        mask_format: PictFormat,
        src_x: i16,
        src_y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const Triangles = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        op: PictOp,
        pad1: [3]u8,
        src: Picture,
        dst: Picture,
        mask_format: PictFormat,
        src_x: i16,
        src_y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const CreateGlyphSet = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        gsid: GlyphSet,
        format: PictFormat,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FreeGlyphSet = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        glyphset: GlyphSet,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const AddGlyphs = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        glyphset: GlyphSet,
        glyphs_len: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const FreeGlyphs = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        glyphset: GlyphSet,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CompositeGlyphs8 = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        op: PictOp,
        pad1: [3]u8,
        src: Picture,
        dst: Picture,
        mask_format: PictFormat,
        glyphset: GlyphSet,
        src_x: i16,
        src_y: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const SetPictureTransform = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        picture: Picture,
        transform: Transform,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 44);
        }
    };

    pub const CreateCursor = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        cid: u32,
        source: Picture,
        x: u16,
        y: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const CreateSolidFill = extern struct {
        major_opcode: u8,
        minor_opcode: u8,
        length: u16,
        picture: Picture,
        color: Color,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };
};

pub const Reply = struct {
    pub const QueryVersion = extern struct {
        response_type: u8,
        pad1: u8,
        sequence: u16,
        length: u32,
        major_version: u32,
        minor_version: u32,
        pad2: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryPictFormats = extern struct {
        response_type: u8,
        pad1: u8,
        sequence: u16,
        length: u32,
        num_formats: u32,
        num_screens: u32,
        num_depths: u32,
        num_visuals: u32,
        num_subpixel: u32,
        pad2: [4]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryPictIndexValues = extern struct {
        response_type: u8,
        pad1: u8,
        sequence: u16,
        length: u32,
        num_values: u32,
        pad2: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryFilters = extern struct {
        response_type: u8,
        pad1: u8,
        sequence: u16,
        length: u32,
        num_aliases: u32,
        num_filters: u32,
        pad2: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const PictFormat = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Picture = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const PictOp = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GlyphSet = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Glyph = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
