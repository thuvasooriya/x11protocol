const std = @import("std");

pub const name = "SYNC";

pub const Alarm = u32;
pub const Counter = u32;
pub const Fence = u32;

pub const ValueType = enum(u8) {
    Absolute = 0,
    Relative = 1,
};

pub const TestType = enum(u8) {
    PositiveTransition = 0,
    NegativeTransition = 1,
    PositiveComparison = 2,
    NegativeComparison = 3,
};

pub const AlarmState = enum(u8) {
    Active = 0,
    Inactive = 1,
    Destroyed = 2,
};

pub const Int64 = extern struct {
    lo: u32,
    hi: i32,
};

pub const SystemCounter = extern struct {
    counter: Counter,
    resolution: Int64,
    name_len: u16,
};

pub const Trigger = extern struct {
    counter: Counter,
    wait_type: u32,
    wait_value: Int64,
    test_type: u32,
};

pub const Waitcondition = extern struct {
    trigger: Trigger,
    event_threshold: Int64,
};

pub const Request = struct {
    pub const Initialize = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 0,
        length: u16,
        desired_major: u8,
        desired_minor: u8,
        pad0: u16,
    };

    pub const ListSystemCounters = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 1,
        length: u16,
    };

    pub const CreateCounter = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 2,
        length: u16,
        id: Counter,
        initial_value: Int64,
    };

    pub const DestroyCounter = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 6,
        length: u16,
        counter: Counter,
    };

    pub const QueryCounter = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 5,
        length: u16,
        counter: Counter,
    };

    pub const Await = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 7,
        length: u16,
    };

    pub const ChangeCounter = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 4,
        length: u16,
        counter: Counter,
        amount: Int64,
    };

    pub const SetCounter = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 3,
        length: u16,
        counter: Counter,
        value: Int64,
    };

    pub const CreateAlarm = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 8,
        length: u16,
        id: Alarm,
        value_mask: u32,
    };

    pub const ChangeAlarm = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 9,
        length: u16,
        id: Alarm,
        value_mask: u32,
    };

    pub const DestroyAlarm = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 11,
        length: u16,
        alarm: Alarm,
    };

    pub const QueryAlarm = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 10,
        length: u16,
        alarm: Alarm,
    };

    pub const SetPriority = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 12,
        length: u16,
        id: u32,
        priority: i32,
    };

    pub const GetPriority = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 13,
        length: u16,
        id: u32,
    };

    pub const CreateFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 14,
        length: u16,
        drawable: u32,
        fence: Fence,
        initially_triggered: u8,
        pad0: [3]u8,
    };

    pub const TriggerFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 15,
        length: u16,
        fence: Fence,
    };

    pub const ResetFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 16,
        length: u16,
        fence: Fence,
    };

    pub const DestroyFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 17,
        length: u16,
        fence: Fence,
    };

    pub const QueryFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 18,
        length: u16,
        fence: Fence,
    };

    pub const AwaitFence = extern struct {
        major_opcode: u8,
        minor_opcode: u8 = 19,
        length: u16,
    };
};

pub const Reply = struct {
    pub const Initialize = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        major_version: u8,
        minor_version: u8,
        pad1: [22]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const ListSystemCounters = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        counters_len: u32,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryCounter = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        counter_value: Int64,
        pad1: [16]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryAlarm = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        trigger: Trigger,
        delta: Int64,
        events: u8,
        state: u8,
        pad1: [2]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32 + 8);
        }
    };

    pub const GetPriority = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        priority: i32,
        pad1: [20]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const QueryFence = extern struct {
        response_type: u8,
        pad0: u8,
        sequence: u16,
        length: u32,
        triggered: u8,
        pad1: [23]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};

pub const Event = struct {
    pub const CounterNotify = extern struct {
        response_type: u8,
        kind: u8,
        sequence: u16,
        counter: Counter,
        wait_value: Int64,
        counter_value: Int64,
        timestamp: u32,
        count: u16,
        destroyed: u8,
        pad0: u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };

    pub const AlarmNotify = extern struct {
        response_type: u8,
        kind: u8,
        sequence: u16,
        alarm: Alarm,
        counter_value: Int64,
        alarm_value: Int64,
        timestamp: u32,
        state: u8,
        pad0: [3]u8,

        comptime {
            std.debug.assert(@sizeOf(@This()) == 32);
        }
    };
};
