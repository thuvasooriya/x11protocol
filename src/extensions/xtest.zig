const std = @import("std");

pub const name = "XTEST";

pub const Cursor = u32;

pub const Request = struct {
    pub const GetVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
        major_version: u8,
        pad0: u8,
        minor_version: u16,
    };

    pub const CompareCursor = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
        window: u32,
        cursor: Cursor,
    };

    pub const FakeInput = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
        event_type: u8,
        detail: u8,
        pad0: u16,
        time: u32,
        root: u32,
        pad1: [8]u8,
        root_x: i16,
        root_y: i16,
        pad2: [7]u8,
        deviceid: u8,
    };

    pub const GrabControl = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        impervious: u8,
        pad0: [3]u8,
    };
};

pub const Reply = struct {
    pub const GetVersion = extern struct {
        response_type: u8,
        major_version: u8,
        sequence: u16,
        length: u32,
        minor_version: u16,
        pad0: [22]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CompareCursor = extern struct {
        response_type: u8,
        same: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
