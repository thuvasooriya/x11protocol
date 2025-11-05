const std = @import("std");

pub const name = "DAMAGE";

pub const Damage = u32;

pub const ReportLevel = enum(u8) {
    raw_rectangles = 0,
    delta_rectangles = 1,
    bounding_box = 2,
    non_empty = 3,
};

pub const Opcode = enum(u8) {
    query_version = 0,
    create = 1,
    destroy = 2,
    subtract = 3,
    add = 4,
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

    pub const Create = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create),
        length: u16 = 4,
        damage: Damage,
        drawable: u32,
        level: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const Destroy = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy),
        length: u16 = 2,
        damage: Damage,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const Subtract = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.subtract),
        length: u16 = 4,
        damage: Damage,
        repair: u32,
        parts: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const Add = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.add),
        length: u16 = 4,
        drawable: u32,
        region: u32,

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
        major_version: u32,
        minor_version: u32,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const Notify = extern struct {
        response_type: u8,
        level: u8,
        sequence: u16,
        drawable: u32,
        damage: Damage,
        timestamp: u32,
        area_x: i16,
        area_y: i16,
        area_width: u16,
        area_height: u16,
        geometry_x: i16,
        geometry_y: i16,
        geometry_width: u16,
        geometry_height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const BadDamage = extern struct {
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
