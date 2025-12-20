//! Finite field arithmetic module
//! 
//! This module provides finite field operations for the KoalaBear field,
//! compatible with leanMultisig's field requirements.
//! 
//! Note: Inspired by hash-zig but implemented independently to match
//! leanMultisig's specific needs.

const std = @import("std");

// Export KoalaBear field implementation
pub const koalabear = @import("koalabear.zig");
pub const FieldElement = koalabear.FieldElement;
pub const MODULUS = koalabear.MODULUS;

// Re-export for convenience
pub const Field = koalabear.FieldElement;

test "field module loads" {
    const a = FieldElement.fromU64(42);
    const b = FieldElement.fromU64(10);
    const sum = a.add(b);
    try std.testing.expectEqual(@as(u64, 52), sum.toU64());
}
