const std = @import("std");

const tpms = @cImport({
    @cInclude("libtpms/tpm_types.h");
    @cInclude("libtpms/tpm_library.h");
    @cInclude("libtpms/tpm_error.h");

    @cInclude("config.h");
});

test "base64decode" {
    const t = std.testing;

    const sseq_result = try sseq(t.allocator, 1, 1024);
    defer t.allocator.free(sseq_result);

    const init_state_start = "-----BEGIN INITSTATE-----";
    const init_state_end = "-----END INITSTATE-----";

    const values = try std.mem.concat(
        t.allocator,
        usize,
        &.{
            sseq_result,
            &.{ 2048, 10240 },
        },
    );
    defer t.allocator.free(values);

    const b64_enc = std.base64.standard.Encoder;

    var rand = std.Random.DefaultPrng.init(t.random_seed);
    for (values) |i| {
        const expected = try t.allocator.alloc(u8, i);
        defer t.allocator.free(expected);

        rand.random().bytes(expected);

        const b64_buf = try t.allocator.alloc(u8, b64_enc.calcSize(expected.len) + init_state_start.len + init_state_end.len);
        defer t.allocator.free(b64_buf);

        const b64_str = b64_enc.encode(b64_buf, expected);

        const b64_full = try std.mem.concat(t.allocator, u8, &.{
            init_state_start,
            b64_str,
            init_state_end,
        });
        defer t.allocator.free(b64_full);

        const b64_cstr = try t.allocator.dupeZ(u8, b64_full);
        defer t.allocator.free(b64_cstr);

        var result: [*c]u8 = undefined;
        defer if (result != null) std.c.free(result);

        var result_len: usize = 0;

        try t.expectEqual(0, tpms.TPMLIB_DecodeBlob(b64_cstr.ptr, tpms.TPMLIB_BLOB_TYPE_INITSTATE, &result, &result_len));
    }
}

fn sseq(alloc: std.mem.Allocator, start: usize, end: usize) ![]usize {
    var values = std.ArrayList(usize).empty;

    var v = start;
    while (v < end) : (v <<= 1) {
        try values.append(alloc, v);
    }
    return values.toOwnedSlice(alloc);
}
