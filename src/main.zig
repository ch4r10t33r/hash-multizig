//! hash-multizig CLI and main entry point

const std = @import("std");
const hash_multizig = @import("hash_multizig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.io.getStdOut().writer();

    try stdout.print("hash-multizig - A Zig port of leanMultisig\n", .{});
    try stdout.print("Minimal zkVM targeting XMSS aggregation and recursion\n\n", .{});

    // TODO: Add CLI argument parsing
    // TODO: Add subcommands for:
    //   - prove: Generate proofs
    //   - verify: Verify proofs
    //   - benchmark: Run benchmarks
    //   - test: Run tests

    _ = allocator;
}
