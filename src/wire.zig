const std = @import("std");

const MAX_MESSAGE_SIZE = 65536;

pub fn Serializer(comptime Reader: type, comptime Writer: type) type {
    return struct {
        reader: Reader,
        writer: Writer,
        endian: std.builtin.Endian,

        const Self = @This();

        pub fn init(reader: Reader, writer: Writer, endian: std.builtin.Endian) Self {
            std.debug.assert(endian == .big or endian == .little);
            return .{
                .reader = reader,
                .writer = writer,
                .endian = endian,
            };
        }

        pub fn write(self: *Self, comptime T: type, value: T) !void {
            std.debug.assert(self.endian == .big or self.endian == .little);

            const type_info = @typeInfo(T);
            switch (type_info) {
                .int => {
                    const bytes = std.mem.toBytes(value);
                    if (self.endian != @import("builtin").target.cpu.arch.endian()) {
                        var swapped_bytes: [@sizeOf(T)]u8 = undefined;
                        var i: usize = 0;
                        while (i < @sizeOf(T)) : (i += 1) {
                            swapped_bytes[i] = bytes[@sizeOf(T) - 1 - i];
                        }
                        try self.writer.writeAll(&swapped_bytes);
                    } else {
                        try self.writer.writeAll(&bytes);
                    }
                },
                .@"enum" => |enum_info| {
                    try self.write(enum_info.tag_type, @intFromEnum(value));
                },
                .@"struct" => |struct_info| {
                    if (struct_info.layout == .@"extern" or struct_info.layout == .@"packed") {
                        const bytes = std.mem.asBytes(&value);
                        std.debug.assert(bytes.len <= MAX_MESSAGE_SIZE);
                        try self.writer.writeAll(bytes);
                    } else {
                        inline for (struct_info.fields) |field| {
                            try self.write(field.type, @field(value, field.name));
                        }
                    }
                },
                .array => |array_info| {
                    std.debug.assert(array_info.len <= MAX_MESSAGE_SIZE);
                    var i: usize = 0;
                    while (i < array_info.len) : (i += 1) {
                        try self.write(array_info.child, value[i]);
                    }
                },
                else => @compileError("Unsupported type for serialization: " ++ @typeName(T)),
            }
        }

        pub fn read(self: *Self, comptime T: type) !T {
            std.debug.assert(self.endian == .big or self.endian == .little);

            const type_info = @typeInfo(T);
            switch (type_info) {
                .int => {
                    var bytes: [@sizeOf(T)]u8 = undefined;
                    try self.reader.readNoEof(&bytes);
                    return std.mem.readInt(T, &bytes, self.endian);
                },
                .@"enum" => |enum_info| {
                    const tag_value = try self.read(enum_info.tag_type);
                    return @enumFromInt(tag_value);
                },
                .@"struct" => |struct_info| {
                    if (struct_info.layout == .@"extern" or struct_info.layout == .@"packed") {
                        var result: T = undefined;
                        const bytes = std.mem.asBytes(&result);
                        std.debug.assert(bytes.len <= MAX_MESSAGE_SIZE);
                        try self.reader.readNoEof(bytes);
                        return result;
                    } else {
                        var result: T = undefined;
                        inline for (struct_info.fields) |field| {
                            @field(result, field.name) = try self.read(field.type);
                        }
                        return result;
                    }
                },
                .array => |array_info| {
                    std.debug.assert(array_info.len <= MAX_MESSAGE_SIZE);
                    var result: T = undefined;
                    var i: usize = 0;
                    while (i < array_info.len) : (i += 1) {
                        result[i] = try self.read(array_info.child);
                    }
                    return result;
                },
                else => @compileError("Unsupported type for deserialization: " ++ @typeName(T)),
            }
        }

        pub fn skipPadding(self: *Self, n: usize) !void {
            std.debug.assert(n <= 256);
            if (n == 0) return;

            var i: usize = 0;
            while (i < n) : (i += 1) {
                _ = try self.reader.readByte();
            }
        }

        pub fn writePadding(self: *Self, n: usize) !void {
            std.debug.assert(n <= 256);
            if (n == 0) return;

            const padding = [_]u8{0} ** 256;
            try self.writer.writeAll(padding[0..n]);
        }
    };
}

pub fn padTo4(len: usize) usize {
    std.debug.assert(len <= MAX_MESSAGE_SIZE);
    return ((len + 3) / 4) * 4;
}

pub fn paddingFor4(len: usize) usize {
    const padded = padTo4(len);
    std.debug.assert(padded >= len);
    return padded - len;
}

test "serializer write/read int" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    try serializer.write(u32, 0x12345678);
    stream.pos = 0;

    const value = try serializer.read(u32);
    try std.testing.expectEqual(@as(u32, 0x12345678), value);
}

test "serializer write/read struct" {
    const TestStruct = extern struct {
        a: u8,
        b: u16,
        c: u32,
    };

    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const test_val = TestStruct{ .a = 0x12, .b = 0x3456, .c = 0x789ABCDE };
    try serializer.write(TestStruct, test_val);
    stream.pos = 0;

    const read_val = try serializer.read(TestStruct);
    try std.testing.expectEqual(test_val.a, read_val.a);
    try std.testing.expectEqual(test_val.b, read_val.b);
    try std.testing.expectEqual(test_val.c, read_val.c);
}

test "padding calculations" {
    try std.testing.expectEqual(@as(usize, 0), paddingFor4(0));
    try std.testing.expectEqual(@as(usize, 3), paddingFor4(1));
    try std.testing.expectEqual(@as(usize, 2), paddingFor4(2));
    try std.testing.expectEqual(@as(usize, 1), paddingFor4(3));
    try std.testing.expectEqual(@as(usize, 0), paddingFor4(4));
    try std.testing.expectEqual(@as(usize, 3), paddingFor4(5));
}

test "padTo4" {
    try std.testing.expectEqual(@as(usize, 0), padTo4(0));
    try std.testing.expectEqual(@as(usize, 4), padTo4(1));
    try std.testing.expectEqual(@as(usize, 4), padTo4(2));
    try std.testing.expectEqual(@as(usize, 4), padTo4(3));
    try std.testing.expectEqual(@as(usize, 4), padTo4(4));
    try std.testing.expectEqual(@as(usize, 8), padTo4(5));
}
