const std = @import("std");

pub const name = "MIT-SHM";

pub const Seg = u32;

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
    };

    pub const Attach = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
        shmseg: Seg,
        shmid: u32,
        read_only: u8,
        pad0: [3]u8,
    };

    pub const Detach = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
        shmseg: Seg,
    };

    pub const PutImage = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        drawable: u32,
        gc: u32,
        total_width: u16,
        total_height: u16,
        src_x: u16,
        src_y: u16,
        src_width: u16,
        src_height: u16,
        dst_x: i16,
        dst_y: i16,
        depth: u8,
        format: u8,
        send_event: u8,
        pad0: u8,
        shmseg: Seg,
        offset: u32,
    };

    pub const GetImage = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
        drawable: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        plane_mask: u32,
        format: u8,
        pad0: [3]u8,
        shmseg: Seg,
        offset: u32,
    };

    pub const CreatePixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
        pid: u32,
        drawable: u32,
        width: u16,
        height: u16,
        depth: u8,
        pad0: [3]u8,
        shmseg: Seg,
        offset: u32,
    };

    pub const AttachFd = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        shmseg: Seg,
        read_only: u8,
        pad0: [3]u8,
    };

    pub const CreateSegment = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
        shmseg: Seg,
        size: u32,
        read_only: u8,
        pad0: [3]u8,
    };
};

pub const Reply = struct {
    pub const QueryVersion = extern struct {
        response_type: u8,
        shared_pixmaps: u8,
        sequence: u16,
        length: u32,
        major_version: u16,
        minor_version: u16,
        uid: u16,
        gid: u16,
        pixmap_format: u8,
        pad0: [15]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetImage = extern struct {
        response_type: u8,
        depth: u8,
        sequence: u16,
        length: u32,
        visual: u32,
        size: u32,
        pad0: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CreateSegment = extern struct {
        response_type: u8,
        nfd: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const Completion = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        drawable: u32,
        minor_event: u16,
        major_event: u8,
        pad1: u8,
        shmseg: Seg,
        offset: u32,
        pad2: [12]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const BadSeg = extern struct {
        response_type: u8,
        error_code: u8,
        sequence: u16,
        bad_value: u32,
        minor_opcode: u16,
        major_opcode: u8,
        pad0: [21]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
