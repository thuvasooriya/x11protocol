const std = @import("std");

pub const name = "COMPOSITE";

pub const Redirect = enum(u8) {
    automatic = 0,
    manual = 1,
};

pub const Opcode = enum(u8) {
    query_version = 0,
    redirect_window = 1,
    redirect_subwindows = 2,
    unredirect_window = 3,
    unredirect_subwindows = 4,
    create_region_from_border_clip = 5,
    name_window_pixmap = 6,
    get_overlay_window = 7,
    release_overlay_window = 8,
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

    pub const RedirectWindow = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.redirect_window),
        length: u16 = 3,
        window: u32,
        update: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const RedirectSubwindows = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.redirect_subwindows),
        length: u16 = 3,
        window: u32,
        update: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const UnredirectWindow = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.unredirect_window),
        length: u16 = 3,
        window: u32,
        update: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const UnredirectSubwindows = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.unredirect_subwindows),
        length: u16 = 3,
        window: u32,
        update: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CreateRegionFromBorderClip = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_region_from_border_clip),
        length: u16 = 3,
        region: u32,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const NameWindowPixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.name_window_pixmap),
        length: u16 = 3,
        window: u32,
        pixmap: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetOverlayWindow = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_overlay_window),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ReleaseOverlayWindow = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.release_overlay_window),
        length: u16 = 2,
        window: u32,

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

    pub const GetOverlayWindow = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        overlay_win: u32,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
