const std = @import("std");

pub const name = "XVideo";

pub const Port = u32;
pub const Encoding = u32;

pub const VideoType = enum(u8) {
    InputMask = 1 << 0,
    OutputMask = 1 << 1,
    VideoMask = 1 << 2,
    StillMask = 1 << 3,
    ImageMask = 1 << 4,
};

pub const ImageFormatInfoType = enum(u8) {
    RGB = 0,
    YUV = 1,
};

pub const ImageFormatInfoFormat = enum(u8) {
    Packed = 0,
    Planar = 1,
};

pub const AttributeFlag = enum(u32) {
    Gettable = 1 << 0,
    Settable = 1 << 1,
};

pub const VideoNotifyReason = enum(u8) {
    Started = 0,
    Stopped = 1,
    Busy = 2,
    Preempted = 3,
    HardError = 4,
};

pub const ScanlineOrder = enum(u8) {
    TopToBottom = 0,
    BottomToTop = 1,
};

pub const GrabPortStatus = enum(u8) {
    Success = 0,
    BadExtension = 1,
    AlreadyGrabbed = 2,
    InvalidTime = 3,
    BadReply = 4,
    BadAlloc = 5,
};

pub const AdaptorInfo = extern struct {
    base_id: Port,
    name_size: u16,
    num_ports: u16,
    num_formats: u16,
    type: u8,
    pad0: u8,
};

pub const EncodingInfo = extern struct {
    encoding: Encoding,
    name_size: u16,
    width: u16,
    height: u16,
    pad0: u16,
    rate: Rational,
};

pub const Rational = extern struct {
    numerator: i32,
    denominator: i32,
};

pub const Format = extern struct {
    visual: u32,
    depth: u8,
    pad0: [3]u8,
};

pub const Image = extern struct {
    id: u32,
    width: u16,
    height: u16,
    data_size: u32,
    num_planes: u32,
};

pub const AttributeInfo = extern struct {
    flags: u32,
    min: i32,
    max: i32,
    size: u32,
};

pub const ImageFormatInfo = extern struct {
    id: u32,
    type: u8,
    byte_order: u8,
    pad0: [2]u8,
    guid: [16]u8,
    bpp: u8,
    num_planes: u8,
    pad1: [2]u8,
    depth: u8,
    pad2: [3]u8,
    red_mask: u32,
    green_mask: u32,
    blue_mask: u32,
    format: u8,
    pad3: [3]u8,
    y_sample_bits: u32,
    u_sample_bits: u32,
    v_sample_bits: u32,
    vhorz_y_period: u32,
    vhorz_u_period: u32,
    vhorz_v_period: u32,
    vvert_y_period: u32,
    vvert_u_period: u32,
    vvert_v_period: u32,
    vcomp_order: [32]u8,
    vscanline_order: u8,
    pad4: [11]u8,
};

pub const Request = struct {
    pub const QueryExtension = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
    };

    pub const QueryAdaptors = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
        window: u32,
    };

    pub const QueryEncodings = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
        port: Port,
    };

    pub const GrabPort = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        port: Port,
        time: u32,
    };

    pub const UngrabPort = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
        port: Port,
        time: u32,
    };

    pub const PutVideo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        vid_x: i16,
        vid_y: i16,
        vid_w: u16,
        vid_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
    };

    pub const PutStill = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        vid_x: i16,
        vid_y: i16,
        vid_w: u16,
        vid_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
    };

    pub const GetVideo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        vid_x: i16,
        vid_y: i16,
        vid_w: u16,
        vid_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
    };

    pub const GetStill = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 8,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        vid_x: i16,
        vid_y: i16,
        vid_w: u16,
        vid_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
    };

    pub const StopVideo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 9,
        length: u16,
        port: Port,
        drawable: u32,
    };

    pub const SelectVideoNotify = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 10,
        length: u16,
        drawable: u32,
        onoff: u8,
        pad0: [3]u8,
    };

    pub const SelectPortNotify = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 11,
        length: u16,
        port: Port,
        onoff: u8,
        pad0: [3]u8,
    };

    pub const QueryBestSize = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 12,
        length: u16,
        port: Port,
        vid_w: u16,
        vid_h: u16,
        drw_w: u16,
        drw_h: u16,
        motion: u8,
        pad0: [3]u8,
    };

    pub const SetPortAttribute = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 13,
        length: u16,
        port: Port,
        attribute: u32,
        value: i32,
    };

    pub const GetPortAttribute = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 14,
        length: u16,
        port: Port,
        attribute: u32,
    };

    pub const QueryPortAttributes = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 15,
        length: u16,
        port: Port,
    };

    pub const ListImageFormats = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 16,
        length: u16,
        port: Port,
    };

    pub const QueryImageAttributes = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 17,
        length: u16,
        port: Port,
        id: u32,
        width: u16,
        height: u16,
    };

    pub const PutImage = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 18,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        id: u32,
        src_x: i16,
        src_y: i16,
        src_w: u16,
        src_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
        width: u16,
        height: u16,
    };

    pub const ShmPutImage = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 19,
        length: u16,
        port: Port,
        drawable: u32,
        gc: u32,
        shmseg: u32,
        id: u32,
        offset: u32,
        src_x: i16,
        src_y: i16,
        src_w: u16,
        src_h: u16,
        drw_x: i16,
        drw_y: i16,
        drw_w: u16,
        drw_h: u16,
        width: u16,
        height: u16,
        send_event: u8,
        pad0: [3]u8,
    };
};

pub const Reply = struct {
    pub const QueryExtension = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        major: u16,
        minor: u16,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryAdaptors = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        num_adaptors: u16,
        pad1: [22]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryEncodings = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        num_encodings: u16,
        pad1: [22]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GrabPort = extern struct {
        response_type: u8,
        result: u8,
        sequence: u16,
        length: u32,
        pad0: [24]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryBestSize = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        actual_width: u16,
        actual_height: u16,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetPortAttribute = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        value: i32,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryPortAttributes = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        num_attributes: u32,
        text_size: u32,
        pad1: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListImageFormats = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        num_formats: u32,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryImageAttributes = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        num_planes: u32,
        data_size: u32,
        width: u16,
        height: u16,
        pad1: [12]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const VideoNotify = extern struct {
        response_type: u8,
        reason: u8,
        sequence: u16,
        time: u32,
        drawable: u32,
        port: Port,
        pad0: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const PortNotify = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        time: u32,
        port: Port,
        attribute: u32,
        value: i32,
        pad1: [12]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
