const std = @import("std");

pub const name = "XInputExtension";

pub const DeviceId = u16;

pub const DeviceUse = enum(u8) {
    master_pointer = 1,
    master_keyboard = 2,
    slave_pointer = 3,
    slave_keyboard = 4,
    floating_slave = 5,
};

pub const InputClass = enum(u8) {
    key = 0,
    button = 1,
    valuator = 2,
    scroll = 3,
    touch = 8,
};

pub const TouchMode = enum(u8) {
    direct = 1,
    dependent = 2,
};

pub const Opcode = enum(u8) {
    xi_query_version = 47,
    xi_list_input_devices = 48,
    xi_query_device = 51,
    xi_set_focus = 49,
    xi_get_focus = 50,
    xi_grab_device = 52,
    xi_ungrab_device = 53,
    xi_allow_events = 54,
    xi_passive_grab_device = 55,
    xi_passive_ungrab_device = 56,
    xi_change_hierarchy = 43,
};

pub const Request = struct {
    pub const QueryVersion = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_query_version),
        length: u16 = 3,
        major_version: u16,
        minor_version: u16,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const ListInputDevices = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_list_input_devices),
        length: u16 = 1,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 4);
        }
    };

    pub const QueryDevice = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_query_device),
        length: u16 = 2,
        deviceid: DeviceId,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const SetFocus = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_set_focus),
        length: u16 = 4,
        window: u32,
        time: u32,
        deviceid: DeviceId,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 16);
        }
    };

    pub const GetFocus = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_get_focus),
        length: u16 = 2,
        deviceid: DeviceId,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 8);
        }
    };

    pub const GrabDevice = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_grab_device),
        length: u16,
        window: u32,
        time: u32,
        num_classes: u16,
        deviceid: DeviceId,
        mode: u8,
        paired_device_mode: u8,
        owner_events: u8,
        pad: u8 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const UngrabDevice = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_ungrab_device),
        length: u16 = 3,
        time: u32,
        deviceid: DeviceId,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 12);
        }
    };

    pub const AllowEvents = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_allow_events),
        length: u16 = 4,
        time: u32,
        deviceid: DeviceId,
        event_mode: u8,
        pad: u8 = 0,
        touchid: u32,
        grab_window: u32,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const PassiveGrabDevice = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_passive_grab_device),
        length: u16,
        time: u32,
        grab_window: u32,
        cursor: u32,
        detail: u32,
        deviceid: DeviceId,
        num_modifiers: u16,
        mask_len: u16,
        grab_type: u8,
        grab_mode: u8,
        paired_device_mode: u8,
        owner_events: u8,
        pad: u16 = 0,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const PassiveUngrabDevice = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_passive_ungrab_device),
        length: u16,
        grab_window: u32,
        detail: u32,
        deviceid: DeviceId,
        num_modifiers: u16,
        grab_type: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 20);
        }
    };

    pub const ChangeHierarchy = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = @intFromEnum(Opcode.xi_change_hierarchy),
        length: u16,
        num_changes: u8,
        pad: [3]u8 = [_]u8{0} ** 3,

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
        major_version: u16,
        minor_version: u16,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListInputDevices = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        num_devices: u8,
        pad2: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryDevice = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32,
        num_infos: u16,
        pad2: [22]u8 = [_]u8{0} ** 22,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetFocus = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        focus: u32,
        pad2: [20]u8 = [_]u8{0} ** 20,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GrabDevice = extern struct {
        response_type: u8 = 1,
        pad1: u8 = 0,
        sequence: u16,
        length: u32 = 0,
        status: u8,
        pad2: [23]u8 = [_]u8{0} ** 23,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const DeviceInfo = extern struct {
    deviceid: DeviceId,
    device_type: u16,
    attachment: DeviceId,
    num_classes: u16,
    name_len: u16,
    enabled: u8,
    pad: u8 = 0,

    comptime {
        std.debug.assert(@sizeOf(@This()) == 12);
    }
};
