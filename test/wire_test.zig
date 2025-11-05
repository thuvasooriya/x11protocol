const std = @import("std");
const x11 = @import("x11_protocol_zig");

test "serializer roundtrip u8" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original: u8 = 0x42;
    try serializer.write(u8, original);

    stream.pos = 0;
    const result = try serializer.read(u8);

    try std.testing.expectEqual(original, result);
}

test "serializer roundtrip u16 big endian" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original: u16 = 0x1234;
    try serializer.write(u16, original);

    stream.pos = 0;
    const result = try serializer.read(u16);

    try std.testing.expectEqual(original, result);
}

test "serializer roundtrip u32 big endian" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original: u32 = 0x12345678;
    try serializer.write(u32, original);

    stream.pos = 0;
    const result = try serializer.read(u32);

    try std.testing.expectEqual(original, result);
}

test "serializer roundtrip i16" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original: i16 = -1234;
    try serializer.write(i16, original);

    stream.pos = 0;
    const result = try serializer.read(i16);

    try std.testing.expectEqual(original, result);
}

test "serializer roundtrip extern struct" {
    const TestStruct = extern struct {
        a: u8,
        b: u16,
        c: u32,
        d: i16,
    };

    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original = TestStruct{
        .a = 0x12,
        .b = 0x3456,
        .c = 0x789ABCDE,
        .d = -100,
    };

    try serializer.write(TestStruct, original);

    stream.pos = 0;
    const result = try serializer.read(TestStruct);

    try std.testing.expectEqual(original.a, result.a);
    try std.testing.expectEqual(original.b, result.b);
    try std.testing.expectEqual(original.c, result.c);
    try std.testing.expectEqual(original.d, result.d);
}

test "serializer roundtrip enum" {
    const TestEnum = enum(u8) {
        A = 1,
        B = 2,
        C = 3,
    };

    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original = TestEnum.B;
    try serializer.write(TestEnum, original);

    stream.pos = 0;
    const result = try serializer.read(TestEnum);

    try std.testing.expectEqual(original, result);
}

test "serializer roundtrip array" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original = [_]u8{ 1, 2, 3, 4, 5 };
    try serializer.write([5]u8, original);

    stream.pos = 0;
    const result = try serializer.read([5]u8);

    try std.testing.expectEqualSlices(u8, &original, &result);
}

test "serializer protocol message roundtrip" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original = x11.protocol.Request.MapWindow{
        .window = 0x00400001,
    };

    try serializer.write(x11.protocol.Request.MapWindow, original);

    stream.pos = 0;
    const result = try serializer.read(x11.protocol.Request.MapWindow);

    try std.testing.expectEqual(original.opcode, result.opcode);
    try std.testing.expectEqual(original.length, result.length);
    try std.testing.expectEqual(original.window, result.window);
}

test "padding calculation edge cases" {
    try std.testing.expectEqual(@as(usize, 0), x11.wire.paddingFor4(0));
    try std.testing.expectEqual(@as(usize, 3), x11.wire.paddingFor4(1));
    try std.testing.expectEqual(@as(usize, 2), x11.wire.paddingFor4(2));
    try std.testing.expectEqual(@as(usize, 1), x11.wire.paddingFor4(3));
    try std.testing.expectEqual(@as(usize, 0), x11.wire.paddingFor4(4));
    try std.testing.expectEqual(@as(usize, 3), x11.wire.paddingFor4(5));
    try std.testing.expectEqual(@as(usize, 0), x11.wire.paddingFor4(8));
    try std.testing.expectEqual(@as(usize, 3), x11.wire.paddingFor4(9));
}

test "padTo4 calculation" {
    try std.testing.expectEqual(@as(usize, 0), x11.wire.padTo4(0));
    try std.testing.expectEqual(@as(usize, 4), x11.wire.padTo4(1));
    try std.testing.expectEqual(@as(usize, 4), x11.wire.padTo4(2));
    try std.testing.expectEqual(@as(usize, 4), x11.wire.padTo4(3));
    try std.testing.expectEqual(@as(usize, 4), x11.wire.padTo4(4));
    try std.testing.expectEqual(@as(usize, 8), x11.wire.padTo4(5));
    try std.testing.expectEqual(@as(usize, 8), x11.wire.padTo4(6));
    try std.testing.expectEqual(@as(usize, 8), x11.wire.padTo4(7));
    try std.testing.expectEqual(@as(usize, 8), x11.wire.padTo4(8));
}

test "serializer write and read padding" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    try serializer.writePadding(4);
    try std.testing.expectEqual(@as(usize, 4), stream.pos);

    stream.pos = 0;
    try serializer.skipPadding(4);
    try std.testing.expectEqual(@as(usize, 4), stream.pos);
}

test "serializer create window request roundtrip" {
    var buf: [1024]u8 = undefined;
    var stream = std.io.fixedBufferStream(&buf);

    var serializer = x11.wire.Serializer(
        @TypeOf(stream.reader()),
        @TypeOf(stream.writer()),
    ).init(stream.reader(), stream.writer(), .big);

    const original = x11.protocol.Request.CreateWindow{
        .depth = 24,
        .length = 8,
        .wid = 0x00400001,
        .parent = 0x00000090,
        .x = 10,
        .y = 20,
        .width = 640,
        .height = 480,
        .border_width = 2,
        .class = .InputOutput,
        .visual = 0x00000021,
        .value_mask = 0x00000800,
    };

    try serializer.write(x11.protocol.Request.CreateWindow, original);

    stream.pos = 0;
    const result = try serializer.read(x11.protocol.Request.CreateWindow);

    try std.testing.expectEqual(original.opcode, result.opcode);
    try std.testing.expectEqual(original.depth, result.depth);
    try std.testing.expectEqual(original.wid, result.wid);
    try std.testing.expectEqual(original.parent, result.parent);
    try std.testing.expectEqual(original.x, result.x);
    try std.testing.expectEqual(original.y, result.y);
    try std.testing.expectEqual(original.width, result.width);
    try std.testing.expectEqual(original.height, result.height);
}
