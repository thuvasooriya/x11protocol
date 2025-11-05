const std = @import("std");

pub const name = "XKEYBOARD";

pub const KeyboardId = u32;
pub const LedClassId = u16;
pub const BellClassId = u16;

pub const MapPart = enum(u16) {
    KeyTypes = 1 << 0,
    KeySyms = 1 << 1,
    ModifierMap = 1 << 2,
    ExplicitComponents = 1 << 3,
    KeyActions = 1 << 4,
    KeyBehaviors = 1 << 5,
    VirtualMods = 1 << 6,
    VirtualModMap = 1 << 7,
};

pub const EventType = enum(u16) {
    NewKeyboardNotify = 1 << 0,
    MapNotify = 1 << 1,
    StateNotify = 1 << 2,
    ControlsNotify = 1 << 3,
    IndicatorStateNotify = 1 << 4,
    IndicatorMapNotify = 1 << 5,
    NamesNotify = 1 << 6,
    CompatMapNotify = 1 << 7,
    BellNotify = 1 << 8,
    ActionMessage = 1 << 9,
    AccessXNotify = 1 << 10,
    ExtensionDeviceNotify = 1 << 11,
};

pub const PerClientFlag = enum(u32) {
    DetectableAutoRepeat = 1 << 0,
    GrabsUseXKBState = 1 << 1,
    AutoResetControls = 1 << 2,
    LookupStateWhenGrabbed = 1 << 3,
    SendEventUsesXKBState = 1 << 4,
};

pub const Control = enum(u32) {
    GroupsWrap = 1 << 27,
    InternalMods = 1 << 28,
    IgnoreLockMods = 1 << 29,
    PerKeyRepeat = 1 << 30,
    ControlsEnabled = 1 << 31,
};

pub const NameDetail = enum(u32) {
    Keycodes = 1 << 0,
    Geometry = 1 << 1,
    Symbols = 1 << 2,
    PhysSymbols = 1 << 3,
    Types = 1 << 4,
    Compat = 1 << 5,
    KeyTypeNames = 1 << 6,
    KTLevelNames = 1 << 7,
    IndicatorNames = 1 << 8,
    KeyNames = 1 << 9,
    KeyAliases = 1 << 10,
    VirtualModNames = 1 << 11,
    GroupNames = 1 << 12,
    RGNames = 1 << 13,
};

pub const Request = struct {
    pub const UseExtension = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
        wanted_major: u16,
        wanted_minor: u16,
    };

    pub const SelectEvents = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
        device_spec: u16,
        affect_which: u16,
        clear: u16,
        select_all: u16,
        affect_map: u16,
        map: u16,
    };

    pub const Bell = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        device_spec: u16,
        bell_class: BellClassId,
        bell_id: u8,
        percent: i8,
        force_sound: u8,
        event_only: u8,
        pad0: u16,
        pitch: i16,
        duration: i16,
        pad1: [2]u8,
        name: u32,
        window: u32,
    };

    pub const GetState = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
        device_spec: u16,
        pad0: u16,
    };

    pub const LatchLockState = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
        device_spec: u16,
        affect_mod_locks: u8,
        mod_locks: u8,
        lock_group: u8,
        group_lock: u8,
        affect_mod_latches: u8,
        pad0: u8,
        pad1: u16,
        latch_group: u8,
        group_latch: u16,
    };

    pub const GetControls = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        device_spec: u16,
        pad0: u16,
    };

    pub const SetControls = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
        device_spec: u16,
        affect_internal_real_mods: u8,
        internal_real_mods: u8,
        affect_ignore_lock_real_mods: u8,
        ignore_lock_real_mods: u8,
        affect_internal_virtual_mods: u16,
        internal_virtual_mods: u16,
        affect_ignore_lock_virtual_mods: u16,
        ignore_lock_virtual_mods: u16,
        mouse_keys_dflt_btn: u8,
        groups_wrap: u8,
        access_x_options: u16,
        pad0: [2]u8,
        affect_enabled_controls: u32,
        enabled_controls: u32,
        change_controls: u32,
        repeat_delay: u16,
        repeat_interval: u16,
        slow_keys_delay: u16,
        debounce_delay: u16,
        mouse_keys_delay: u16,
        mouse_keys_interval: u16,
        mouse_keys_time_to_max: u16,
        mouse_keys_max_speed: u16,
        mouse_keys_curve: i16,
        access_x_timeout: u16,
        access_x_timeout_mask: u32,
        access_x_timeout_values: u32,
        access_x_timeout_options_mask: u16,
        access_x_timeout_options_values: u16,
        per_key_repeat: [32]u8,
    };

    pub const GetMap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 8,
        length: u16,
        device_spec: u16,
        full: u16,
        partial: u16,
        first_type: u8,
        n_types: u8,
        first_key_sym: u8,
        n_key_syms: u8,
        first_key_action: u8,
        n_key_actions: u8,
        first_key_behavior: u8,
        n_key_behaviors: u8,
        virtual_mods: u16,
        first_key_explicit: u8,
        n_key_explicit: u8,
        first_mod_map_key: u8,
        n_mod_map_keys: u8,
        first_v_mod_map_key: u8,
        n_v_mod_map_keys: u8,
        pad0: [2]u8,
    };

    pub const SetMap = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 9,
        length: u16,
        device_spec: u16,
        present: u16,
        flags: u16,
        min_key_code: u8,
        max_key_code: u8,
        first_type: u8,
        n_types: u8,
        first_key_sym: u8,
        n_key_syms: u8,
        total_syms: u16,
        first_key_action: u8,
        n_key_actions: u8,
        total_actions: u16,
        first_key_behavior: u8,
        n_key_behaviors: u8,
        total_key_behaviors: u8,
        first_key_explicit: u8,
        n_key_explicit: u8,
        total_key_explicit: u8,
        first_mod_map_key: u8,
        n_mod_map_keys: u8,
        total_mod_map_keys: u8,
        first_v_mod_map_key: u8,
        n_v_mod_map_keys: u8,
        total_v_mod_map_keys: u8,
        virtual_mods: u16,
    };

    pub const GetNames = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 17,
        length: u16,
        device_spec: u16,
        pad0: u16,
        which: u32,
    };

    pub const SetNames = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 18,
        length: u16,
        device_spec: u16,
        virtual_mods: u16,
        which: u32,
        first_type: u8,
        n_types: u8,
        first_kt_level: u8,
        n_kt_levels: u8,
        indicators: u32,
        group_names: u8,
        n_radio_groups: u8,
        first_key: u8,
        n_keys: u8,
        n_key_aliases: u8,
        pad0: u8,
        total_kt_level_names: u16,
    };

    pub const GetGeometry = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 13,
        length: u16,
        device_spec: u16,
        pad0: u16,
        name: u32,
    };

    pub const PerClientFlags = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 21,
        length: u16,
        device_spec: u16,
        pad0: u16,
        change: u32,
        value: u32,
        ctrls_to_change: u32,
        auto_ctrls: u32,
        auto_ctrls_values: u32,
    };
};

pub const Reply = struct {
    pub const UseExtension = extern struct {
        response_type: u8,
        supported: u8,
        sequence: u16,
        length: u32,
        server_major: u16,
        server_minor: u16,
        pad0: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetState = extern struct {
        response_type: u8,
        device_id: u8,
        sequence: u16,
        length: u32,
        mods: u8,
        base_mods: u8,
        latched_mods: u8,
        locked_mods: u8,
        group: u8,
        locked_group: u8,
        base_group: i16,
        latched_group: i16,
        compat_state: u8,
        grab_mods: u8,
        compat_grab_mods: u8,
        lookup_mods: u8,
        compat_lookup_mods: u8,
        pad0: u8,
        ptr_btn_state: u16,
        pad1: [6]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const GetControls = extern struct {
        response_type: u8,
        device_id: u8,
        sequence: u16,
        length: u32,
        mouse_keys_dflt_btn: u8,
        num_groups: u8,
        groups_wrap: u8,
        internal_mods_mask: u8,
        ignore_lock_mods_mask: u8,
        internal_mods_real_mods: u8,
        ignore_lock_mods_real_mods: u8,
        pad0: u8,
        internal_mods_vmods: u16,
        ignore_lock_mods_vmods: u16,
        repeat_delay: u16,
        repeat_interval: u16,
        slow_keys_delay: u16,
        debounce_delay: u16,
        mouse_keys_delay: u16,
        mouse_keys_interval: u16,
        mouse_keys_time_to_max: u16,
        mouse_keys_max_speed: u16,
        mouse_keys_curve: i16,
        access_x_option: u16,
        access_x_timeout: u16,
        access_x_timeout_options_mask: u16,
        access_x_timeout_options_values: u16,
        pad1: [2]u8,
        access_x_timeout_mask: u32,
        access_x_timeout_values: u32,
        enabled_controls: u32,
        per_key_repeat: [32]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32 + 64);
        }
    };

    pub const PerClientFlags = extern struct {
        response_type: u8,
        device_id: u8,
        sequence: u16,
        length: u32,
        supported: u32,
        value: u32,
        auto_ctrls: u32,
        auto_ctrls_values: u32,
        pad0: [8]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const NewKeyboardNotify = extern struct {
        response_type: u8,
        xkb_type: u8,
        sequence: u16,
        time: u32,
        device_id: u8,
        old_device_id: u8,
        min_key_code: u8,
        max_key_code: u8,
        old_min_key_code: u8,
        old_max_key_code: u8,
        request_major: u8,
        request_minor: u8,
        changed: u16,
        pad0: [14]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const StateNotify = extern struct {
        response_type: u8,
        xkb_type: u8,
        sequence: u16,
        time: u32,
        device_id: u8,
        mods: u8,
        base_mods: u8,
        latched_mods: u8,
        locked_mods: u8,
        group: u8,
        base_group: i16,
        latched_group: i16,
        locked_group: u8,
        compat_state: u8,
        grab_mods: u8,
        compat_grab_mods: u8,
        lookup_mods: u8,
        compat_lookup_mods: u8,
        ptr_btn_state: u16,
        changed: u16,
        keycode: u8,
        event_type: u8,
        request_major: u8,
        request_minor: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
