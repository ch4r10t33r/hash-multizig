const std = @import("std");

// Build options
const BuildOptions = struct {
    simd_width: ?u32 = null, // 4 or 8 (AVX-512)
    debug_logs: bool = false,
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Parse build options
    const simd_width_option = b.option(u32, "simd-width", "SIMD width (4 or 8 for AVX-512)") orelse null;
    const debug_logs = b.option(bool, "debug-logs", "Enable debug logging") orelse false;

    // Create build options module
    const build_options = b.addOptions();
    build_options.addOption(?u32, "simd_width", simd_width_option);
    build_options.addOption(bool, "debug_logs", debug_logs);
    const build_options_module = build_options.createModule();

    // Core modules
    const field_mod = b.addModule("field", .{
        .root_source_file = b.path("src/field/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    field_mod.addImport("build_options", build_options_module);

    const crypto_mod = b.addModule("crypto", .{
        .root_source_file = b.path("src/crypto/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    crypto_mod.addImport("field", field_mod);
    crypto_mod.addImport("build_options", build_options_module);

    const air_mod = b.addModule("air", .{
        .root_source_file = b.path("src/air/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    air_mod.addImport("field", field_mod);
    air_mod.addImport("crypto", crypto_mod);
    air_mod.addImport("build_options", build_options_module);

    const proving_mod = b.addModule("proving", .{
        .root_source_file = b.path("src/proving/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    proving_mod.addImport("field", field_mod);
    proving_mod.addImport("crypto", crypto_mod);
    proving_mod.addImport("air", air_mod);
    proving_mod.addImport("build_options", build_options_module);

    const zkvm_mod = b.addModule("zkvm", .{
        .root_source_file = b.path("src/zkvm/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    zkvm_mod.addImport("field", field_mod);
    zkvm_mod.addImport("crypto", crypto_mod);
    zkvm_mod.addImport("air", air_mod);
    zkvm_mod.addImport("build_options", build_options_module);

    const xmss_mod = b.addModule("xmss", .{
        .root_source_file = b.path("src/xmss/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    xmss_mod.addImport("field", field_mod);
    xmss_mod.addImport("crypto", crypto_mod);
    xmss_mod.addImport("build_options", build_options_module);

    const recursion_mod = b.addModule("recursion", .{
        .root_source_file = b.path("src/recursion/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    recursion_mod.addImport("proving", proving_mod);
    recursion_mod.addImport("zkvm", zkvm_mod);
    recursion_mod.addImport("build_options", build_options_module);

    // Main library module
    const lib_mod = b.addModule("hash_multizig", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    lib_mod.addImport("field", field_mod);
    lib_mod.addImport("crypto", crypto_mod);
    lib_mod.addImport("air", air_mod);
    lib_mod.addImport("proving", proving_mod);
    lib_mod.addImport("zkvm", zkvm_mod);
    lib_mod.addImport("xmss", xmss_mod);
    lib_mod.addImport("recursion", recursion_mod);
    lib_mod.addImport("build_options", build_options_module);

    // Static library
    const lib = b.addStaticLibrary(.{
        .name = "hash_multizig",
        .root_module = lib_mod,
    });
    b.installArtifact(lib);

    // Main executable (for CLI tools, benchmarks, etc.)
    const exe_mod = b.addModule("main", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    exe_mod.addImport("hash_multizig", lib_mod);
    exe_mod.addImport("build_options", build_options_module);

    const exe = b.addExecutable(.{
        .name = "hash_multizig",
        .root_module = exe_mod,
    });
    b.installArtifact(exe);

    // Run step
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
    const run_step = b.step("run", "Run the application");
    run_step.dependOn(&run_cmd.step);

    // Test steps
    const lib_tests = b.addTest(.{
        .root_module = lib_mod,
        .target = target,
        .optimize = optimize,
    });
    const run_lib_tests = b.addRunArtifact(lib_tests);

    const exe_tests = b.addTest(.{
        .root_module = exe_mod,
        .target = target,
        .optimize = optimize,
    });
    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_lib_tests.step);
    test_step.dependOn(&run_exe_tests.step);

    // Module-specific test steps
    const field_tests = b.addTest(.{
        .root_module = field_mod,
        .target = target,
        .optimize = optimize,
    });
    const run_field_tests = b.addRunArtifact(field_tests);
    const field_test_step = b.step("test-field", "Run field arithmetic tests");
    field_test_step.dependOn(&run_field_tests.step);

    const crypto_tests = b.addTest(.{
        .root_module = crypto_mod,
        .target = target,
        .optimize = optimize,
    });
    const run_crypto_tests = b.addRunArtifact(crypto_tests);
    const crypto_test_step = b.step("test-crypto", "Run cryptographic primitive tests");
    crypto_test_step.dependOn(&run_crypto_tests.step);

    // Benchmark executable
    const benchmark_exe = b.addExecutable(.{
        .name = "benchmark",
        .root_source_file = b.path("benchmark/main.zig"),
        .target = target,
        .optimize = .ReleaseFast,
    });
    benchmark_exe.root_module.addImport("hash_multizig", lib_mod);
    benchmark_exe.root_module.addImport("build_options", build_options_module);
    b.installArtifact(benchmark_exe);

    const benchmark_cmd = b.addRunArtifact(benchmark_exe);
    const benchmark_step = b.step("benchmark", "Run benchmarks");
    benchmark_step.dependOn(&benchmark_cmd.step);

    // Lint step (format check)
    const lint_step = b.step("lint", "Check code formatting");
    const fmt_cmd = b.addFmt(.{
        .paths = &.{ "src", "benchmark", "build.zig" },
        .check = true,
    });
    lint_step.dependOn(&fmt_cmd.step);

    // Format step
    const fmt_step = b.step("fmt", "Format code");
    const fmt_cmd_write = b.addFmt(.{
        .paths = &.{ "src", "benchmark", "build.zig", "tests" },
        .check = false,
    });
    fmt_step.dependOn(&fmt_cmd_write.step);

    // Compatibility tests
    const compat_tests = b.addTest(.{
        .root_source_file = b.path("tests/compatibility.zig"),
        .target = target,
        .optimize = optimize,
    });
    compat_tests.root_module.addImport("field", field_mod);
    compat_tests.root_module.addImport("crypto", crypto_mod);
    const run_compat_tests = b.addRunArtifact(compat_tests);
    const compat_test_step = b.step("test-compat", "Run compatibility tests with leanMultisig");
    compat_test_step.dependOn(&run_compat_tests.step);
}
