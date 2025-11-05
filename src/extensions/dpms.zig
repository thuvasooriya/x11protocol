const std = @import("std");

pub const name = "DPMS";

pub const DPMSMode = enum(u16) {
    On = 0,
    Standby = 1,
    Suspend = 2,
    Off = 3,
};

pub const Request = struct {
    pub const GetVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
        client_major_version: u16,
        client_minor_version: u16,
    };

    pub const Capable = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
    };

    pub const GetTimeouts = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
    };

    pub const SetTimeouts = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        standby_timeout: u16,
        suspend_timeout: u16,
        off_timeout: u16,
        pad0: u16,
    };

    pub const Enable = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
    };

    pub const Disable = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
    };

    pub const ForceLevel = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        power_level: u16,
        pad0: u16,
    };

    pub const Info = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
    };
};

pub const Reply = struct {
    pub const GetVersion = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        server_major_version: u16,
        server_minor_version: u16,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Capable = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        capable: u8,
        pad1: [23]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetTimeouts = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        standby_timeout: u16,
        suspend_timeout: u16,
        off_timeout: u16,
        pad1: [18]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Info = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        power_level: u16,
        state: u8,
        pad1: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
