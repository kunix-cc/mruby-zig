const std = @import("std");

const FeatureOption = enum {
    default,
    minimal,
};
const Example = enum {
    hello,
    arithmetic,
};

fn generateDefaultOption(b: *std.Build) std.Build.LazyPath {
    var script: std.Io.Writer.Allocating = .init(b.allocator);
    const writer = &script.writer;
    writer.writeAll(
        \\MRuby::Build.new do |conf|
        \\  conf.toolchain
        \\  conf.gembox 'default'
        \\end
    ) catch @panic("OOM");
    return b.addWriteFiles().add("mruby_config.rb", script.written());
}

fn generateMinimalOption(b: *std.Build) std.Build.LazyPath {
    var script: std.Io.Writer.Allocating = .init(b.allocator);
    const writer = &script.writer;
    writer.writeAll(
        \\MRuby::Build.new do |conf|
        \\  conf.toolchain
        \\  conf.gem core: 'mruby-compiler'
        \\end
    ) catch @panic("OOM");
    return b.addWriteFiles().add("mruby_config.rb", script.written());
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const example = b.option(Example, "example", "Example to run: hello or arithmetic") orelse .hello;
    const feature_option = b.option(FeatureOption, "feature-option", "mruby feature option: default or minimal") orelse .default;
    const config = switch (feature_option) {
        .default => generateDefaultOption(b),
        .minimal => generateMinimalOption(b),
    };

    const mruby = b.dependency("mruby", .{});
    const generate = b.addSystemCommand(&.{ "rake", "amalgam" });
    generate.setCwd(mruby.path(""));
    generate.addPrefixedFileArg("MRUBY_CONFIG=", config);
    const build_dir = generate.addOutputDirectoryArg2("mruby-build", .{ .prefix = "MRUBY_BUILD_DIR=" });
    const amalgam = build_dir.path(b, "host/amalgam");

    const translated = b.addTranslateC(.{
        .root_source_file = amalgam.path(b, "mruby.h"),
        .target = target,
        .optimize = optimize,
    });

    const mod = b.addModule("mruby_zig", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    mod.addImport("mruby", translated.createModule());
    mod.addIncludePath(amalgam);
    mod.addCSourceFile(.{
        .file = amalgam.path(b, "mruby.c"),
        .flags = &.{ "-std=gnu99", "-DMRB_NO_DEFAULT_RO_DATA_P", "-Wno-return-type", "-Wno-macro-redefined" },
    });
    mod.linkSystemLibrary("m", .{});

    const exe = b.addExecutable(.{
        .name = "example",
        .root_module = b.createModule(.{
            .root_source_file = b.path(switch (example) {
                .hello => "examples/hello/hello.zig",
                .arithmetic => "examples/arithmetic/arithmetic.zig",
            }),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "mruby_zig", .module = mod },
            },
        }),
    });

    const run_step = b.step("run", "Run the example");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.addPassthruArgs();

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
}
