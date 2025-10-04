const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("libtpms", .{});
    const openssl = b.dependency("openssl", .{
        .target = target,
        .optimize = optimize,
    });

    const lib = b.addLibrary(.{
        .name = "tpms",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .sanitize_c = .full,
            .pic = true,
        }),
    });
    lib.bundle_ubsan_rt = true;

    const libopenssl = openssl.artifact("openssl");
    lib.linkLibrary(libopenssl);

    const config_header = configure(b, target);
    lib.addConfigHeader(config_header);
    lib.installHeader(config_header.getOutputFile(), "config.h");

    lib.root_module.addIncludePath(upstream.path(""));
    lib.root_module.addIncludePath(upstream.path("src"));
    lib.root_module.addIncludePath(upstream.path("include/libtpms"));
    lib.root_module.addIncludePath(upstream.path("src/tpm2"));
    lib.root_module.addIncludePath(upstream.path("src/tpm2/crypto"));
    lib.root_module.addIncludePath(upstream.path("src/tpm2/crypto/openssl"));

    lib.installHeadersDirectory(upstream.path("include/libtpms"), "libtpms", .{});

    const install = b.addInstallArtifact(lib, .{});
    install.step.dependOn(&lib.step);
    b.install_tls.step.dependOn(&install.step);

    const test_step = try run_tests(
        b,
        target,
        optimize,
        lib,
        upstream,
        openssl,
    );
    test_step.dependOn(&install.step);

    lib.root_module.addCSourceFiles(.{
        .root = upstream.path("src"),
        .language = .c,
        .flags = try getFlags(b, target, optimize, upstream),
        .files = &.{
            "disabled_interface.c",
            "tpm_debug.c",
            "tpm_library.c",
            "tpm_memory.c",
            "tpm_nvfile.c",
            "tpm_tpm12_interface.c",
            "tpm_tpm12_tis.c",
            "tpm_tpm2_interface.c",
            "tpm_tpm2_tis.c",

            // TPM 1.2
            "tpm12/tpm_admin.c",
            "tpm12/tpm_audit.c",
            "tpm12/tpm_auth.c",
            "tpm12/tpm_counter.c",
            "tpm12/tpm_crypto.c",
            // "tpm12/tpm_crypto_freebl.c",
            "tpm12/tpm_cryptoh.c",
            "tpm12/tpm_daa.c",
            "tpm12/tpm_delegate.c",
            "tpm12/tpm_digest.c",
            "tpm12/tpm_error.c",
            "tpm12/tpm_global.c",
            "tpm12/tpm_identity.c",
            "tpm12/tpm_init.c",
            "tpm12/tpm_key.c",
            "tpm12/tpm_libtpms_io.c",
            "tpm12/tpm_load.c",
            "tpm12/tpm_maint.c",
            "tpm12/tpm_migration.c",
            "tpm12/tpm_nonce.c",
            "tpm12/tpm_nvram.c",
            "tpm12/tpm_openssl_helpers.c",
            "tpm12/tpm_owner.c",
            "tpm12/tpm_pcr.c",
            "tpm12/tpm_permanent.c",
            "tpm12/tpm_platform.c",
            "tpm12/tpm_process.c",
            "tpm12/tpm_secret.c",
            "tpm12/tpm_session.c",
            "tpm12/tpm_sizedbuffer.c",
            "tpm12/tpm_startup.c",
            "tpm12/tpm_storage.c",
            "tpm12/tpm_store.c",
            "tpm12/tpm_svnrevision.c",
            "tpm12/tpm_ticks.c",
            "tpm12/tpm_time.c",
            "tpm12/tpm_transport.c",
            "tpm12/tpm_ver.c",

            // TPM 2.0
            "tpm2/ACTCommands.c",
            "tpm2/ACT_spt.c",
            "tpm2/AlgorithmCap.c",
            "tpm2/AlgorithmTests.c",
            "tpm2/AsymmetricCommands.c",
            "tpm2/AttestationCommands.c",
            "tpm2/Attest_spt.c",
            "tpm2/AuditCommands.c",
            "tpm2/BackwardsCompatibilityBitArray.c",
            "tpm2/BackwardsCompatibilityObject.c",
            "tpm2/Bits.c",
            "tpm2/BnConvert.c",
            "tpm2/BnEccConstants.c",
            "tpm2/BnMath.c",
            "tpm2/BnMemory.c",
            "tpm2/Cancel.c",
            "tpm2/CapabilityCommands.c",
            "tpm2/Clock.c",
            "tpm2/ClockCommands.c",
            "tpm2/CommandAudit.c",
            "tpm2/CommandCodeAttributes.c",
            "tpm2/CommandDispatcher.c",
            "tpm2/ContextCommands.c",
            "tpm2/Context_spt.c",
            "tpm2/CryptEccData.c",
            "tpm2/CryptSelfTest.c",
            "tpm2/CryptUtil.c",
            "tpm2/DA.c",
            "tpm2/DebugHelpers.c",
            "tpm2/DictionaryCommands.c",
            "tpm2/DuplicationCommands.c",
            "tpm2/EACommands.c",
            "tpm2/EncryptDecrypt_spt.c",
            "tpm2/Entity.c",
            "tpm2/Entropy.c",
            "tpm2/EphemeralCommands.c",
            "tpm2/ExecCommand.c",
            "tpm2/ExtraData.c",
            "tpm2/Global.c",
            "tpm2/Handle.c",
            "tpm2/HashCommands.c",
            "tpm2/Hierarchy.c",
            "tpm2/HierarchyCommands.c",
            "tpm2/IntegrityCommands.c",
            "tpm2/IoBuffers.c",
            "tpm2/LibtpmsCallbacks.c",
            "tpm2/Locality.c",
            "tpm2/LocalityPlat.c",
            "tpm2/ManagementCommands.c",
            "tpm2/Manufacture.c",
            "tpm2/Marshal.c",
            "tpm2/MathOnByteBuffers.c",
            "tpm2/Memory.c",
            "tpm2/NVCommands.c",
            "tpm2/NVDynamic.c",
            "tpm2/NVMarshal.c",
            "tpm2/NVMem.c",
            "tpm2/NVReserved.c",
            "tpm2/NV_spt.c",
            "tpm2/Object.c",
            "tpm2/ObjectCommands.c",
            "tpm2/Object_spt.c",
            "tpm2/PCR.c",
            "tpm2/PlatformACT.c",
            "tpm2/PlatformData.c",
            "tpm2/PlatformPCR.c",
            "tpm2/Policy_spt.c",
            "tpm2/Power.c",
            "tpm2/PowerPlat.c",
            "tpm2/PP.c",
            "tpm2/PPPlat.c",
            "tpm2/PrimeData.c",
            "tpm2/PropertyCap.c",
            "tpm2/RandomCommands.c",
            "tpm2/Response.c",
            "tpm2/ResponseCodeProcessing.c",
            "tpm2/RunCommand.c",
            "tpm2/RuntimeAlgorithm.c",
            "tpm2/RuntimeAttributes.c",
            "tpm2/RuntimeCommands.c",
            "tpm2/RuntimeProfile.c",
            "tpm2/Session.c",
            "tpm2/SessionCommands.c",
            "tpm2/SessionProcess.c",
            "tpm2/SigningCommands.c",
            "tpm2/StartupCommands.c",
            "tpm2/StateMarshal.c",
            "tpm2/SymmetricCommands.c",
            "tpm2/TestingCommands.c",
            "tpm2/Ticket.c",
            "tpm2/Time.c",
            "tpm2/TpmAsn1.c",
            "tpm2/TpmBigNumThunks.c",
            "tpm2/TPMCmdp.c",
            "tpm2/TpmEcc_Signature_ECDAA.c",
            "tpm2/TpmEcc_Signature_ECDSA.c",
            "tpm2/TpmEcc_Signature_Schnorr.c",
            "tpm2/TpmEcc_Signature_SM2.c",
            "tpm2/TpmEcc_Signature_Util.c",
            "tpm2/TpmEcc_Util.c",
            "tpm2/TpmFail.c",
            "tpm2/TpmMath_Debug.c",
            "tpm2/TpmMath_Util.c",
            "tpm2/TpmSizeChecks.c",
            "tpm2/Unique.c",
            "tpm2/Unmarshal.c",
            "tpm2/VendorInfo.c",
            "tpm2/Vendor_TCG_Test.c",
            "tpm2/Volatile.c",
            "tpm2/X509_ECC.c",
            "tpm2/X509_RSA.c",
            "tpm2/X509_spt.c",

            // Crypto
            "tpm2/crypto/CryptRsa.c",

            // OpenSSL
            "tpm2/crypto/openssl/BnToOsslMath.c",
            "tpm2/crypto/openssl/CryptCmac.c",
            "tpm2/crypto/openssl/CryptDes.c",
            "tpm2/crypto/openssl/CryptEccCrypt.c",
            "tpm2/crypto/openssl/CryptEccKeyExchange.c",
            "tpm2/crypto/openssl/CryptEccMain.c",
            "tpm2/crypto/openssl/CryptEccSignature.c",
            "tpm2/crypto/openssl/CryptHash.c",
            "tpm2/crypto/openssl/CryptPrime.c",
            "tpm2/crypto/openssl/CryptPrimeSieve.c",
            "tpm2/crypto/openssl/CryptRand.c",
            "tpm2/crypto/openssl/CryptRsa.c",
            "tpm2/crypto/openssl/CryptSmac.c",
            "tpm2/crypto/openssl/CryptSym.c",
            "tpm2/crypto/openssl/ExpDCache.c",
            "tpm2/crypto/openssl/Helpers.c",
            "tpm2/crypto/openssl/TpmToOsslDesSupport.c",
            "tpm2/crypto/openssl/TpmToOsslSupport.c",
        },
    });
}

fn configure(b: *std.Build, target: std.Build.ResolvedTarget) *std.Build.Step.ConfigHeader {
    return b.addConfigHeader(.{
        .style = .{ .autoconf_undef = b.path("config.h.in") },
    }, Config.default(target));
}

const Config = struct {
    // Configuration,
    WITH_TPM1: ?bool = null,
    WITH_TPM2: ?bool = null,
    USE_FREEBL_CRYPTO_LIBRARY: ?bool = null,
    USE_OPENSSL_CRYPTO_LIBRARY: ?bool = null,

    // Headers
    HAVE_BLAPI_H: ?bool = null,
    HAVE_DLFCN_H: ?bool = null,
    HAVE_GMP_H: ?bool = null,
    HAVE_INTTYPES_H: ?bool = null,
    HAVE_OPENSSL_AES_H: ?bool = null,
    HAVE_PLBASE64_H: ?bool = null,
    HAVE_SSLERR_H: ?bool = null,
    HAVE_STDINT_H: ?bool = null,
    HAVE_STDIO_H: ?bool = null,
    HAVE_STDLIB_H: ?bool = null,
    HAVE_STRINGS_H: ?bool = null,
    HAVE_STRING_H: ?bool = null,
    HAVE_SYS_STAT_H: ?bool = null,
    HAVE_SYS_TYPES_H: ?bool = null,
    HAVE_UNISTD_H: ?bool = null,

    // Libraries
    HAVE_LIBCRYPTO: ?bool = null,

    // Package Info
    PACKAGE: ?[]const u8 = "libtpms",
    PACKAGE_BUGREPORT: ?[]const u8 = "https://github.com/bitcrshr/libtpms/issues",
    PACKAGE_NAME: ?[]const u8 = "libtpms",
    PACKAGE_STRING: ?[]const u8 = "libtpms 0.10.1",
    PACKAGE_TARNAME: ?[]const u8 = "libtpms",
    PACKAGE_URL: ?[]const u8 = "https://github.com/bitcrshr/libtpms",
    PACKAGE_VERSION: ?[]const u8 = "0.10.1",
    VERSION: ?[]const u8 = "0.10.1",

    // Build System
    LT_OBJDIR: ?[]const u8 = "",
    STDC_HEADERS: ?bool = null,

    // Portability
    @"const": ?[]const u8 = null,
    @"inline": ?[]const u8 = null,
    size_t: ?[]const u8 = null,

    pub fn default(target: std.Build.ResolvedTarget) Config {
        var cfg = Config{
            .WITH_TPM1 = true,
            .WITH_TPM2 = true,
            .USE_OPENSSL_CRYPTO_LIBRARY = true,
            .HAVE_STDIO_H = true,
            .HAVE_STDLIB_H = true,
            .HAVE_STRING_H = true,
            .HAVE_STDINT_H = true,
            .HAVE_INTTYPES_H = true,
            .HAVE_OPENSSL_AES_H = true,
            .HAVE_LIBCRYPTO = true,
            .STDC_HEADERS = true,
        };

        switch (target.result.os.tag) {
            .freebsd, .openbsd, .netbsd, .macos, .solaris, .linux => {
                cfg.HAVE_UNISTD_H = true;
                cfg.HAVE_SYS_TYPES_H = true;
                cfg.HAVE_SYS_STAT_H = true;
                cfg.HAVE_STRINGS_H = true;
                cfg.HAVE_DLFCN_H = true;
            },
            else => {},
        }

        return cfg;
    }
};

fn getFlags(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode, upstream: *std.Build.Dependency) ![][]const u8 {
    var flags = std.ArrayList([]const u8).empty;

    switch (target.result.os.tag) {
        .windows => try flags.append(b.allocator, "-DTPM_WINDOWS"),
        .linux, .solaris, .freebsd, .openbsd, .netbsd => try flags.appendSlice(b.allocator, &.{ "-DTPM_POSIX", "-D_POSIX_" }),
        else => {},
    }

    const src_path = upstream.path("src").getPath3(b, null);

    try flags.appendSlice(b.allocator, &.{
        try std.fmt.allocPrint(b.allocator, "-include{f}", .{try src_path.join(b.allocator, "tpm_library_conf.h")}),
        "-DHAVE_CONFIG_H",
        "-DUSE_OPENSSL_FUNCTIONS_SYMMETRIC=1",
        "-DUSE_OPENSSL_FUNCTIONS_EC=1",
        "-DUSE_OPENSSL_FUNCTIONS_ECDSA=1",
        "-DUSE_OPENSSL_FUNCTIONS_RSA=1",
        "-DUSE_OPENSSL_FUNCTIONS_SSKDF=1",
        "-DUSE_EC_POINT_GET_AFFINE_COORDINATES_API=1",
        "-DOPENSSL_SUPPRESS_DEPRECATED",
        "-DTPM_LIBTPMS_CALLBACKS",
        "-DTPM_NV_DISK",
        "-D_POSIX_",
        "-DTPM_POSIX",
        "-DTPM_V12",
        "-DTPM_AES",
        "-DTPM_PCCLIENT",
    });

    if (optimize == .Debug) {
        try flags.appendSlice(b.allocator, &.{
            "-DTPM_DEBUG",
            "-DDEBUG",
        });
    }

    return flags.toOwnedSlice(b.allocator);
}

const Test = struct {
    sources: []const []const u8,
    script: ?[]const u8 = null,
    checks: []const std.Build.Step.Run.StdIo.Check = &.{},
    flags: []const []const u8 = &.{},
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

fn run_tests(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
    lib: *std.Build.Step.Compile,
    upstream: *std.Build.Dependency,
    openssl: *std.Build.Dependency,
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
                    .flags = t.flags,
                    .root = upstream.path("tests"),
                    .language = .cpp,
                });
            } else {
                exe.addCSourceFiles(.{
                    .files = &.{source},
                    .flags = t.flags,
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
        exe.root_module.addIncludePath(openssl.artifact("openssl").getEmittedIncludeTree());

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
