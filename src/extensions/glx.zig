const std = @import("std");

pub const name = "GLX";

pub const Context = u32;
pub const Pixmap = u32;
pub const Drawable = u32;
pub const FBConfig = u32;
pub const Window = u32;
pub const Pbuffer = u32;

pub const ContextTag = u32;

pub const Opcode = enum(u8) {
    render = 1,
    create_context = 3,
    destroy_context = 4,
    make_current = 5,
    is_direct = 6,
    query_version = 7,
    wait_gl = 8,
    wait_x = 9,
    copy_context = 10,
    swap_buffers = 11,
    get_visual_configs = 14,
    create_glx_pixmap = 13,
    destroy_glx_pixmap = 15,
    query_extensions_string = 18,
    query_server_string = 19,
    get_fb_configs = 21,
    create_pixmap = 22,
    destroy_pixmap = 23,
    create_new_context = 24,
    create_pbuffer = 27,
    destroy_pbuffer = 28,
};

pub const Request = struct {
    pub const Render = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.render),
        length: u16,
        context_tag: ContextTag,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreateContext = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_context),
        length: u16 = 6,
        context: Context,
        visual: u32,
        screen: u32,
        share_list: Context,
        is_direct: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const DestroyContext = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_context),
        length: u16 = 2,
        context: Context,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const MakeCurrent = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.make_current),
        length: u16 = 4,
        drawable: Drawable,
        context: Context,
        old_context_tag: ContextTag,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const IsDirect = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.is_direct),
        length: u16 = 2,
        context: Context,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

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

    pub const WaitGL = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.wait_gl),
        length: u16 = 2,
        context_tag: ContextTag,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const WaitX = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.wait_x),
        length: u16 = 2,
        context_tag: ContextTag,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CopyContext = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.copy_context),
        length: u16 = 5,
        src: Context,
        dest: Context,
        mask: u32,
        src_context_tag: ContextTag,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const SwapBuffers = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.swap_buffers),
        length: u16 = 3,
        context_tag: ContextTag,
        drawable: Drawable,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetVisualConfigs = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_visual_configs),
        length: u16 = 2,
        screen: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreateGLXPixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_glx_pixmap),
        length: u16 = 5,
        screen: u32,
        visual: u32,
        pixmap: u32,
        glx_pixmap: Pixmap,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const DestroyGLXPixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_glx_pixmap),
        length: u16 = 2,
        glx_pixmap: Pixmap,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const QueryExtensionsString = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_extensions_string),
        length: u16 = 2,
        screen: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const QueryServerString = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.query_server_string),
        length: u16 = 3,
        screen: u32,
        name: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const GetFBConfigs = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.get_fb_configs),
        length: u16 = 2,
        screen: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreatePixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_pixmap),
        length: u16,
        screen: u32,
        fbconfig: FBConfig,
        pixmap: u32,
        glx_pixmap: Pixmap,
        num_attribs: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 24);
        }
    };

    pub const DestroyPixmap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_pixmap),
        length: u16 = 2,
        glx_pixmap: Pixmap,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const CreateNewContext = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_new_context),
        length: u16 = 6,
        context: Context,
        fbconfig: FBConfig,
        screen: u32,
        render_type: u32,
        share_list: Context,
        is_direct: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 28);
        }
    };

    pub const CreatePbuffer = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.create_pbuffer),
        length: u16,
        screen: u32,
        fbconfig: FBConfig,
        pbuffer: Pbuffer,
        num_attribs: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const DestroyPbuffer = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.destroy_pbuffer),
        length: u16 = 2,
        pbuffer: Pbuffer,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };
};

pub const Reply = struct {
    pub const MakeCurrent = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        context_tag: ContextTag,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const IsDirect = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        is_direct: u8,
        pad2: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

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

    pub const GetVisualConfigs = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        num_visuals: u32,
        num_properties: u32,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryExtensionsString = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        pad2: u32 = 0,
        n: u32,
        pad3: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetFBConfigs = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        num_fb_configs: u32,
        num_properties: u32,
        pad2: [16]u8 = [_]u8{0} ** 16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Error = struct {
    pub const BadContext = extern struct {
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

    pub const BadDrawable = extern struct {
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

    pub const BadPixmap = extern struct {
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
