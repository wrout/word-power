const std = @import("std");

pub fn build(b: *std.Build) void {
    const optimize = b.standardOptimizeOption(.{
        .preferred_optimize_mode = .ReleaseSmall,
    });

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
