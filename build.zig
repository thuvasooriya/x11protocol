const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const mod = b.addModule("x11_protocol_zig", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    const exe = b.addExecutable(.{
        .name = "x11_protocol_zig",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "x11_protocol_zig", .module = mod },
            },
        }),
    });

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    // validation tests
    const validation_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("test/validation/protocol_validation_test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "x11_protocol_zig", .module = mod },
            },
        }),
    });

    const run_validation_tests = b.addRunArtifact(validation_tests);

    // endianness tests
    const endianness_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("test/validation/endianness_test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "x11_protocol_zig", .module = mod },
            },
        }),
    });

    const run_endianness_tests = b.addRunArtifact(endianness_tests);

    // fuzzing tests
    const fuzzing_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("test/validation/fuzzing_test.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "x11_protocol_zig", .module = mod },
            },
        }),
    });

    const run_fuzzing_tests = b.addRunArtifact(fuzzing_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
    test_step.dependOn(&run_exe_tests.step);
    test_step.dependOn(&run_validation_tests.step);
    test_step.dependOn(&run_endianness_tests.step);
    test_step.dependOn(&run_fuzzing_tests.step);
}
