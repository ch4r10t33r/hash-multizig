//! hash-multizig - A Zig port of leanMultisig
//! 
//! A minimal zkVM targeting XMSS aggregation and recursion,
//! using proving systems like WHIR, SuperSpartan, Univariate Skip, and Logup*.

const std = @import("std");

// Re-export main modules
pub const field = @import("field");
pub const crypto = @import("crypto");
pub const air = @import("air");
pub const proving = @import("proving");
pub const zkvm = @import("zkvm");
pub const xmss = @import("xmss");
pub const recursion = @import("recursion");

// Main library API
pub const HashMultizig = struct {
    // Main library interface
    // TODO: Define public API
};

test "library module loads" {
    // Placeholder test
    try std.testing.expect(true);
}
