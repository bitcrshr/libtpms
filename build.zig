const std = @import("std");
const Config = @import("config_header.zig");
const tests = @import("tests.zig");

pub const Opts = struct {
    disable_use_openssl_functions: bool = false,
    with_tpm1: bool = false,
    with_tpm2: bool = true,
    sys_openssl: bool = true,
};

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const upstream = b.dependency("libtpms", .{});

    const opts = Opts{
        .disable_use_openssl_functions = b.option(bool, "disable-use-openssl-functions", "Use TPM 2 crypto code rather than OpenSSL crypto functions") orelse false,
        .with_tpm1 = b.option(bool, "with-tpm1", "build libtpms with TPM 1.2 support") orelse false,
        .with_tpm2 = b.option(bool, "with-tpm2", "build libtpms with TPM2 support") orelse true,
        .sys_openssl = b.systemIntegrationOption("openssl", .{ .default = false }),
    };

    var lib = b.addLibrary(.{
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

    var openssl: ?*std.Build.Dependency = null;
    if (!opts.sys_openssl) {
        openssl = b.dependency("openssl", .{
            .target = target,
            .optimize = optimize,
        });
        const libopenssl = openssl.?.artifact("openssl");
        lib.linkLibrary(libopenssl);
    } else {
        lib.root_module.linkSystemLibrary("crypto", .{
            .needed = true,
            .preferred_link_mode = .static,
        });
    }

    const config_header = Config.default(target, opts).step(b);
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

    const test_step = try tests.run_tests(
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
        .flags = try getFlags(b, target, optimize, upstream, opts),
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

fn getFlags(b: *std.Build, target: std.Build.ResolvedTarget, optimize: std.builtin.OptimizeMode, upstream: *std.Build.Dependency, opts: Opts) ![][]const u8 {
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
        "-DTPM_LIBTPMS_CALLBACKS",
        "-DTPM_NV_DISK",
        "-D_POSIX_",
        "-DTPM_POSIX",
        "-DTPM_V12",
        "-DTPM_AES",
        "-DTPM_PCCLIENT",
        "-DOPENSSL_SUPPRESS_DEPRECATED",
    });

    if (!opts.disable_use_openssl_functions) {
        try flags.appendSlice(
            b.allocator,
            &.{
                "-DUSE_OPENSSL_FUNCTIONS_SYMMETRIC=1",
                "-DUSE_OPENSSL_FUNCTIONS_EC=1",
                "-DUSE_OPENSSL_FUNCTIONS_ECDSA=1",
                "-DUSE_OPENSSL_FUNCTIONS_RSA=1",
                "-DUSE_OPENSSL_FUNCTIONS_SSKDF=1",
                "-DUSE_EC_POINT_GET_AFFINE_COORDINATES_API=1",
            },
        );
    }

    if (optimize == .Debug) {
        try flags.appendSlice(b.allocator, &.{
            "-DTPM_DEBUG",
            "-DDEBUG",
        });
    }

    return flags.toOwnedSlice(b.allocator);
}
