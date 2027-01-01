const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{
        .preferred_optimize_mode = .ReleaseSmall,
    });

    // core
    // inherit target/optimize from import locs
    const core = b.createModule(.{
        .root_source_file = b.path("src/core/root.zig"),
    });

    const peripheral = b.createModule(.{
        .root_source_file = b.path("src/peripheral/root.zig"),
    });

    // atmega328p
    const atmega_target = b.resolveTargetQuery(.{
        .cpu_arch = .avr,
        .os_tag = .freestanding,
        .cpu_model = .{ .explicit = &std.Target.avr.cpu.atmega328p },
    });
    // avr has too few registers for debug-mode ubsan; always release-small
    const atmega = b.addExecutable(.{
        .name = "word-power",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/atmega328p/main.zig"),
            .target = atmega_target,
            .optimize = .ReleaseSmall,
        }),
    });
    atmega.root_module.addImport("core", core);
    atmega.root_module.addImport("peripheral", peripheral);
    atmega.root_module.addCSourceFile(.{ .file = b.path("src/atmega328p/vectors.S") });
    atmega.setLinkerScript(b.path("src/atmega328p/linker.ld"));
    atmega.entry = .disabled;
    atmega.bundle_compiler_rt = false;
    const atmega_hex = b.addObjCopy(atmega.getEmittedBin(), .{ .format = .hex });
    const atmega_step = b.step("atmega328p", "build atmega328p firmware");
    const atmega_hex_install = b.addInstallFileWithDir(atmega_hex.getOutput(), .{ .custom = "atmega328p" }, "word-power.hex");
    atmega_step.dependOn(&atmega_hex_install.step);

    // flash
    const atmega_flash = b.addSystemCommand(&.{
        "avrdude",
        "-p",
        "atmega328p",
        "-c",
        "arduino",
        "-P",
        "/dev/ttyACM0",
        "-b",
        "115200",
        "-U",
        "flash:w:zig-out/atmega328p/word-power.hex:i",
    });
    atmega_flash.step.dependOn(&atmega_hex_install.step);
    const flash_step = b.step("flash", "flash word-power.hex atmega328p");
    flash_step.dependOn(&atmega_flash.step);

    // serial
    const atmega_serial = b.addSystemCommand(&.{ "tio", "-b", "9600", "/dev/ttyACM0" });
    const serial_step = b.step("serial", "open atmega328p uart at 9600 baud");
    serial_step.dependOn(&atmega_serial.step);

    // tests
    const tests_target = b.graph.host;
    const tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/core/root.zig"),
            .target = tests_target,
            .optimize = optimize,
        }),
    });
    const test_step = b.step("test", "run core tests");
    const test_run = b.addRunArtifact(tests);
    test_step.dependOn(&test_run.step);
}
