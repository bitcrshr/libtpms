const std = @import("std");

const Config = @This();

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

pub fn default(target: std.Build.ResolvedTarget, opts: @import("build.zig").Opts) Config {
    var cfg = Config{
        .WITH_TPM1 = opts.with_tpm1,
        .WITH_TPM2 = opts.with_tpm2,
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

pub fn step(self: Config, b: *std.Build) *std.Build.Step.ConfigHeader {
    return b.addConfigHeader(.{
        .style = .{ .autoconf_undef = b.path("config.h.in") },
    }, self);
}
