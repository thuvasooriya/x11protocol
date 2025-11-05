const std = @import("std");

pub const name = "RANDR";

pub const Mode = u32;
pub const Crtc = u32;
pub const Output = u32;
pub const Provider = u32;
pub const Lease = u32;

pub const Rotation = enum(u16) {
    rotate_0 = 1,
    rotate_90 = 2,
    rotate_180 = 4,
    rotate_270 = 8,
    reflect_x = 16,
    reflect_y = 32,
};

pub const Connection = enum(u8) {
    connected = 0,
    disconnected = 1,
    unknown = 2,
};

pub const Notify = enum(u8) {
    crtc_change = 0,
    output_change = 1,
    output_property = 2,
    provider_change = 3,
    provider_property = 4,
    resource_change = 5,
    lease = 6,
};

pub const Opcode = enum(u8) {
    query_version = 0,
    set_screen_config = 2,
    select_input = 4,
    get_screen_info = 5,
    get_screen_size_range = 6,
    set_screen_size = 7,
    get_screen_resources = 8,
    get_output_info = 9,
    list_output_properties = 10,
    query_output_property = 11,
    configure_output_property = 12,
    change_output_property = 13,
    delete_output_property = 14,
    get_output_property = 15,
    create_mode = 16,
    destroy_mode = 17,
    add_output_mode = 18,
    delete_output_mode = 19,
    get_crtc_info = 20,
    set_crtc_config = 21,
    get_crtc_gamma_size = 22,
    get_crtc_gamma = 23,
    set_crtc_gamma = 24,
    get_screen_resources_current = 25,
    set_crtc_transform = 26,
    get_crtc_transform = 27,
    get_panning = 28,
    set_panning = 29,
    set_output_primary = 30,
    get_output_primary = 31,
    get_providers = 32,
    get_provider_info = 33,
    set_provider_offload_sink = 34,
    set_provider_output_source = 35,
    list_provider_properties = 36,
    query_provider_property = 37,
    configure_provider_property = 38,
    change_provider_property = 39,
    delete_provider_property = 40,
    get_provider_property = 41,
    create_lease = 42,
    free_lease = 43,
};

pub const ModeInfo = extern struct {
    id: Mode,
    width: u16,
    height: u16,
    dot_clock: u32,
    hsync_start: u16,
    hsync_end: u16,
    htotal: u16,
    hskew: u16,
    vsync_start: u16,
    vsync_end: u16,
    vtotal: u16,
    name_len: u16,
    mode_flags: u32,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 32);
    }
};

pub const ScreenSize = extern struct {
    width: u16,
    height: u16,
    mwidth: u16,
    mheight: u16,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 8);
    }
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_version),
        length: u16 = 3,
        major_version: u32,
        minor_version: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SetScreenConfig = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_screen_config),
        length: u16,
        window: u32,
        timestamp: u32,
        config_timestamp: u32,
        size_id: u16,
        rotation: u16,
        rate: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const SelectInput = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.select_input),
        length: u16 = 3,
        window: u32,
        enable: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetScreenInfo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_screen_info),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetScreenSizeRange = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_screen_size_range),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetScreenSize = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_screen_size),
        length: u16 = 5,
        window: u32,
        width: u16,
        height: u16,
        mm_width: u32,
        mm_height: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const GetScreenResources = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_screen_resources),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetOutputInfo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_output_info),
        length: u16 = 3,
        output: Output,
        config_timestamp: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const ListOutputProperties = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.list_output_properties),
        length: u16 = 2,
        output: Output,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetOutputProperty = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_output_property),
        length: u16 = 7,
        output: Output,
        property: u32,
        type: u32,
        long_offset: u32,
        long_length: u32,
        delete: u8,
        pending: u8,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const CreateMode = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_mode),
        length: u16,
        window: u32,
        mode_info: ModeInfo,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 40);
        }
    };

    pub const DestroyMode = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_mode),
        length: u16 = 2,
        mode: Mode,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const AddOutputMode = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.add_output_mode),
        length: u16 = 3,
        output: Output,
        mode: Mode,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const DeleteOutputMode = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.delete_output_mode),
        length: u16 = 3,
        output: Output,
        mode: Mode,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetCrtcInfo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_crtc_info),
        length: u16 = 3,
        crtc: Crtc,
        config_timestamp: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const SetCrtcConfig = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_crtc_config),
        length: u16,
        crtc: Crtc,
        timestamp: u32,
        config_timestamp: u32,
        x: i16,
        y: i16,
        mode: Mode,
        rotation: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const GetCrtcGammaSize = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_crtc_gamma_size),
        length: u16 = 2,
        crtc: Crtc,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetCrtcGamma = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_crtc_gamma),
        length: u16 = 2,
        crtc: Crtc,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetCrtcGamma = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_crtc_gamma),
        length: u16,
        crtc: Crtc,
        size: u16,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetScreenResourcesCurrent = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_screen_resources_current),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetPanning = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_panning),
        length: u16 = 2,
        crtc: Crtc,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetPanning = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_panning),
        length: u16 = 9,
        crtc: Crtc,
        timestamp: u32,
        left: u16,
        top: u16,
        width: u16,
        height: u16,
        track_left: u16,
        track_top: u16,
        track_width: u16,
        track_height: u16,
        border_left: i16,
        border_top: i16,
        border_right: i16,
        border_bottom: i16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 36);
        }
    };

    pub const SetOutputPrimary = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.set_output_primary),
        length: u16 = 3,
        window: u32,
        output: Output,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetOutputPrimary = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_output_primary),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetProviders = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_providers),
        length: u16 = 2,
        window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GetProviderInfo = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_provider_info),
        length: u16 = 3,
        provider: Provider,
        config_timestamp: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const CreateLease = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_lease),
        length: u16,
        window: u32,
        lid: Lease,
        num_crtcs: u16,
        num_outputs: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const FreeLease = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.free_lease),
        length: u16 = 2,
        lid: Lease,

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
        length: u32,
        major_version: u32,
        minor_version: u32,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SetScreenConfig = extern struct {
        response_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        new_timestamp: u32,
        config_timestamp: u32,
        root: u32,
        subpixel_order: u16,
        pad: [10]u8 = [_]u8{0} ** 10,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetScreenInfo = extern struct {
        response_type: u8 = 1,
        rotation: u8,
        sequence: u16,
        length: u32,
        root: u32,
        timestamp: u32,
        config_timestamp: u32,
        num_sizes: u16,
        size_id: u16,
        rate: u16,
        rotation_mask: u16,
        pad: [2]u8 = [_]u8{0} ** 2,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetScreenSizeRange = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        min_width: u16,
        min_height: u16,
        max_width: u16,
        max_height: u16,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetScreenResources = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        timestamp: u32,
        config_timestamp: u32,
        num_crtcs: u16,
        num_outputs: u16,
        num_modes: u16,
        names_len: u16,
        pad2: [8]u8 = [_]u8{0} ** 8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetOutputInfo = extern struct {
        response_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32,
        timestamp: u32,
        crtc: Crtc,
        mm_width: u32,
        mm_height: u32,
        connection: u8,
        subpixel_order: u8,
        num_crtcs: u16,
        num_modes: u16,
        num_preferred: u16,
        num_clones: u16,
        name_len: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 36);
        }
    };

    pub const GetCrtcInfo = extern struct {
        response_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32,
        timestamp: u32,
        x: i16,
        y: i16,
        width: u16,
        height: u16,
        mode: Mode,
        rotation: u16,
        rotations: u16,
        num_outputs: u16,
        num_possible_outputs: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const SetCrtcConfig = extern struct {
        response_type: u8 = 1,
        status: u8,
        sequence: u16,
        length: u32 = 0,
        new_timestamp: u32,
        pad: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetOutputPrimary = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        output: Output,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const ScreenChangeNotify = extern struct {
        response_type: u8,
        rotation: u8,
        sequence: u16,
        timestamp: u32,
        config_timestamp: u32,
        root: u32,
        request_window: u32,
        size_id: u16,
        subpixel_order: u16,
        width: u16,
        height: u16,
        mwidth: u16,
        mheight: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const CrtcChangeNotify = extern struct {
        response_type: u8,
        sub_code: u8 = @intFromEnum(Notify.crtc_change),
        sequence: u16,
        timestamp: u32,
        window: u32,
        crtc: Crtc,
        mode: Mode,
        rotation: u16,
        pad1: u16 = 0,
        x: i16,
        y: i16,
        width: u16,
        height: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const OutputChangeNotify = extern struct {
        response_type: u8,
        sub_code: u8 = @intFromEnum(Notify.output_change),
        sequence: u16,
        timestamp: u32,
        config_timestamp: u32,
        window: u32,
        output: Output,
        crtc: Crtc,
        mode: Mode,
        rotation: u16,
        connection: u8,
        subpixel_order: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const BadOutput = extern struct {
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

    pub const BadCrtc = extern struct {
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

    pub const BadMode = extern struct {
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
