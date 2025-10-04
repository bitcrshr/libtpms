const std = @import("std");

const Test = struct {
    sources: []const []const u8,
    script: ?[]const u8 = null,
    checks: []const std.Build.Step.Run.StdIo.Check = &.{},
};

const tests_list: []const Test = &.{
    .{
        .sources = &.{"base64decode.c"},
        .script = "base64decode.sh",
        .checks = &.{
            .{
                .expect_stdout_exact =
                \\1
                \\2
                \\4
                \\8
                \\16
                \\32
                \\64
                \\128
                \\256
                \\512
                \\2048
                \\10240
                \\
                ,
            },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"tpm2_createprimary.c"},
        .script = "tpm2_createprimary.sh",
        .checks = &.{
            .{ .expect_stdout_match = "OK" },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"tpm2_selftest.c"},
        .script = "tpm2_selftest.sh",
        .checks = &.{
            .{ .expect_stdout_match = "OK" },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"tpm2_setprofile.c"},
        .script = "tpm2_setprofile.sh",
        .checks = &.{
            .{
                .expect_stderr_exact =
                \\libtpms/tpm2: The 'default-v1' profile does not allow any customization
                \\libtpms/tpm2: Requested command code 0x199 requires stateFormatLevel '3' but maximum allowed is '2'.
                \\libtpms/tpm2: Requested command code 0x19b requires stateFormatLevel '5' but maximum allowed is '4'.
                \\libtpms/tpm2: Requested attribute no-unpadded-encryption requires StateFormatLevel 7 but maximum allowed is 4.
                \\
                ,
            },
            .{
                .expect_stdout_match =
                \\Passed test case 1
                \\Passed test case 2 (failed as expected)
                \\Passed test case 3
                \\Passed test case 4
                \\Passed test case 5
                \\  Received expected response to command 1
                \\  Received expected response to command 2
                \\  Received expected response to command 3
                \\  Received expected response to command 4
                \\  Received expected response to command 5
                \\  Received expected response to command 6
                \\Passed test case 6
                \\Passed test case 7 (failed as expected)
                \\Passed test case 8
                \\Passed test case 9 (failed as expected)
                \\Passed test case 10
                \\Passed test case 11
                \\Passed test case 12 (failed as expected)
                \\Passed test case 13
                \\Passed test case 14
                \\
                ,
            },
        },
    },
    .{
        .sources = &.{"tpm2_pcr_read.c"},
        .script = "tpm2_pcr_read.sh",
        .checks = &.{
            .{ .expect_stdout_exact = "OK\n" },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"tpm2_cve-2023-1017.c"},
        .script = "tpm2_cve-2023-1017.sh",
        .checks = &.{
            .{ .expect_stdout_exact = "OK\n" },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"tpm2_cve-2023-1018.c"},
        .script = "tpm2_cve-2023-1018.sh",
        .checks = &.{
            .{ .expect_stdout_exact = "OK\n" },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"object_size.c"},
        .checks = &.{
            .{
                .expect_stdout_exact =
                \\  stateFormatLevel: 1   written = 2580  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\  stateFormatLevel: 2   written = 2580  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\  stateFormatLevel: 3   written = 2580  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\  stateFormatLevel: 4   written = 2580  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\  stateFormatLevel: 5   written = 2580  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\  stateFormatLevel: 6   written = 2584  < MAX_MARSHALLED_OBJECT_SIZE = 2640
                \\
                ,
            },
            .{ .expect_stderr_exact = "" },
        },
    },
    .{
        .sources = &.{"nvram_offsets.c"},
    },
    .{ .sources = &.{ "fuzz.cc", "fuzz-main.c" }, .script = "fuzz.sh", .checks = &.{
        .{ .expect_stdout_match = "Passing test cases 1 to 129" },
        .{ .expect_stdout_match = "Passing test cases 129 to 257" },
        .{ .expect_stdout_match = "Passing test cases 257 to 385" },
        .{ .expect_stdout_match = "Passing test cases 385 to 513" },
        .{ .expect_stdout_match = "Passing test cases 513 to 641" },
        .{ .expect_stdout_match = "Passing test cases 641 to 769" },
        .{ .expect_stdout_match = "Passing test cases 769 to 897" },
        .{ .expect_stdout_match = "Passing test cases 897 to 1025" },
        .{ .expect_stdout_match = "Passing test cases 1025 to 1153" },
    } },
};

pub fn run_tests(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
    lib: *std.Build.Step.Compile,
    upstream: *std.Build.Dependency,
    openssl: ?*std.Build.Dependency,
) !*std.Build.Step {
    const step = b.step("test", "run C integration tests");

    const copy_tests = b.addInstallDirectory(.{
        .source_dir = upstream.path("tests"),

        .include_extensions = &.{
            ".sh",
            "common",
            "get_filesize",
        },
        .install_subdir = "",
        .install_dir = .{ .custom = "tests" },
    });
    step.dependOn(&copy_tests.step);

    const copy_fuzz = b.addInstallDirectory(.{
        .source_dir = upstream.path("tests/corpus-execute-command"),
        .install_subdir = "",
        .install_dir = .{ .custom = "tests/corpus-execute-command" },
    });
    step.dependOn(&copy_fuzz.step);

    for (tests_list) |t| {
        const exe = b.addExecutable(.{
            .name = std.mem.trimEnd(u8, t.sources[0], ".c"),
            .root_module = b.createModule(.{
                .target = target,
                .optimize = optimize,
                .link_libc = true,
                .fuzz = true,
            }),
        });
        exe.linkLibrary(lib);

        for (t.sources) |source| {
            const ext = std.fs.path.extension(source);

            if (std.mem.eql(u8, ext, ".cc")) {
                exe.addCSourceFiles(.{
                    .files = &.{source},
                    .root = upstream.path("tests"),
                    .language = .cpp,
                });
            } else {
                exe.addCSourceFiles(.{
                    .files = &.{source},
                    .root = upstream.path("tests"),
                    .language = .c,
                });
            }
        }

        exe.root_module.addIncludePath(upstream.path(""));
        exe.root_module.addIncludePath(upstream.path("src"));
        exe.root_module.addIncludePath(upstream.path("include/libtpms"));
        exe.root_module.addIncludePath(upstream.path("src/tpm2"));
        exe.root_module.addIncludePath(upstream.path("src/tpm2/crypto"));
        exe.root_module.addIncludePath(upstream.path("src/tpm2/crypto/openssl"));

        if (openssl) |ossl| {
            exe.root_module.addIncludePath(ossl.artifact("openssl").getEmittedIncludeTree());
        }

        const install = b.addInstallArtifact(exe, .{
            .dest_dir = .{
                .override = .{ .custom = "tests" },
            },
        });

        var run = if (t.script) |script| b.addSystemCommand(&.{b.pathJoin(&.{ "./", script })}) else b.addRunArtifact(exe);
        run.setCwd(b.path("./zig-out/tests"));
        for (t.checks) |check| {
            run.addCheck(check);
        }
        run.step.dependOn(&install.step);
        step.dependOn(&run.step);
    }

    return step;
}
