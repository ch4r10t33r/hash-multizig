//! Benchmark suite for hash-multizig
//! 
//! Benchmarks:
//! - Poseidon2 (log-n-perms 20)
//! - Recursion (1-to-1 and n-to-1)
//! - XMSS aggregation (n-signatures 1775)
//! - Fibonacci (n = 2,000,000)

const std = @import("std");
const hash_multizig = @import("hash_multizig");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const stdout = std.io.getStdOut().writer();

    try stdout.print("hash-multizig Benchmarks\n", .{});
    try stdout.print("========================\n\n", .{});

    // TODO: Implement Poseidon2 benchmark
    // TODO: Implement recursion benchmarks
    // TODO: Implement XMSS aggregation benchmark
    // TODO: Implement Fibonacci benchmark
    // TODO: Compare with Rust leanMultisig implementation

    _ = allocator;
}

