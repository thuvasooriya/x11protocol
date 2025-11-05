const std = @import("std");

pub const name = "DRI2";

pub const Attachment = enum(u32) {
    BufferFrontLeft = 0,
    BufferBackLeft = 1,
    BufferFrontRight = 2,
    BufferBackRight = 3,
    BufferDepth = 4,
    BufferStencil = 5,
    BufferAccum = 6,
    BufferFakeFrontLeft = 7,
    BufferFakeFrontRight = 8,
    BufferDepthStencil = 9,
    BufferHiz = 10,
};

pub const DriverType = enum(u32) {
    DRI = 0,
    VDPAU = 1,
};

pub const EventType = enum(u32) {
    ExchangeComplete = 1,
    BlitComplete = 2,
    FlipComplete = 3,
};

pub const DRI2Buffer = extern struct {
    attachment: u32,
    name: u32,
    pitch: u32,
    cpp: u32,
    flags: u32,
};

pub const AttachFormat = extern struct {
    attachment: u32,
    format: u32,
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
        major_version: u32,
        minor_version: u32,
    };

    pub const Connect = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
        window: u32,
        driver_type: u32,
    };

    pub const Authenticate = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
        window: u32,
        magic: u32,
    };

    pub const CreateDrawable = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        drawable: u32,
    };

    pub const DestroyDrawable = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
        drawable: u32,
    };

    pub const GetBuffers = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
        drawable: u32,
        count: u32,
    };

    pub const CopyRegion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        drawable: u32,
        region: u32,
        dest: u32,
        src: u32,
    };

    pub const GetBuffersWithFormat = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
        drawable: u32,
        count: u32,
    };

    pub const SwapBuffers = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 8,
        length: u16,
        drawable: u32,
        target_msc_hi: u32,
        target_msc_lo: u32,
        divisor_hi: u32,
        divisor_lo: u32,
        remainder_hi: u32,
        remainder_lo: u32,
    };

    pub const GetMSC = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 9,
        length: u16,
        drawable: u32,
    };

    pub const WaitMSC = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 10,
        length: u16,
        drawable: u32,
        target_msc_hi: u32,
        target_msc_lo: u32,
        divisor_hi: u32,
        divisor_lo: u32,
        remainder_hi: u32,
        remainder_lo: u32,
    };

    pub const WaitSBC = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 11,
        length: u16,
        drawable: u32,
        target_sbc_hi: u32,
        target_sbc_lo: u32,
    };

    pub const SwapInterval = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 12,
        length: u16,
        drawable: u32,
        interval: u32,
    };

    pub const GetParam = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 13,
        length: u16,
        drawable: u32,
        param: u32,
    };
};

pub const Reply = struct {
    pub const QueryVersion = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        major_version: u32,
        minor_version: u32,
        pad1: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Connect = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        driver_name_length: u32,
        device_name_length: u32,
        pad1: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const Authenticate = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        authenticated: u32,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetBuffers = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        width: u32,
        height: u32,
        count: u32,
        pad1: [12]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CopyRegion = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        pad1: [24]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetBuffersWithFormat = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        width: u32,
        height: u32,
        count: u32,
        pad1: [12]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SwapBuffers = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        swap_hi: u32,
        swap_lo: u32,
        pad1: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetMSC = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        ust_hi: u32,
        ust_lo: u32,
        msc_hi: u32,
        msc_lo: u32,
        sbc_hi: u32,
        sbc_lo: u32,
        pad1: [4]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const WaitMSC = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        ust_hi: u32,
        ust_lo: u32,
        msc_hi: u32,
        msc_lo: u32,
        sbc_hi: u32,
        sbc_lo: u32,
        pad1: [4]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const WaitSBC = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        ust_hi: u32,
        ust_lo: u32,
        msc_hi: u32,
        msc_lo: u32,
        sbc_hi: u32,
        sbc_lo: u32,
        pad1: [4]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetParam = extern struct {
        response_type: u8,
        is_param_recognized: u8,
        sequence: u16,
        length: u32,
        value_hi: u32,
        value_lo: u32,
        pad0: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const BufferSwapComplete = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        event_type: u16,
        pad1: u16,
        drawable: u32,
        ust_hi: u32,
        ust_lo: u32,
        msc_hi: u32,
        msc_lo: u32,
        sbc: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const InvalidateBuffers = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        drawable: u32,
        pad1: [24]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
