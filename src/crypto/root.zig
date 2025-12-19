//! Cryptographic primitives module
//! 
//! This module provides cryptographic primitives including:
//! - Poseidon2 hash function (compatible with leanMultisig)
//! - Merkle trees
//! - Polynomial operations
//! 
//! Note: Implementations are inspired by hash-zig but created independently
//! to ensure compatibility with leanMultisig's requirements.

const std = @import("std");
const field = @import("field");

// Export implementations
pub const poseidon2_mod = @import("poseidon2.zig");
pub const merkle = @import("merkle.zig");
pub const polynomial = @import("polynomial.zig");

// Re-export for convenience
pub const Poseidon2 = poseidon2_mod.Poseidon2;
pub const MerkleTree = merkle.MerkleTree;
pub const Proof = merkle.Proof;

// Hash function interface
pub const Hash = struct {
    /// Hash using Poseidon2
    pub fn poseidon2(input: []const field.FieldElement, allocator: std.mem.Allocator) !poseidon2_mod.State {
        return poseidon2_mod.hash(input, allocator);
    }
};

// Polynomial operations
pub const Polynomial = polynomial;
pub const UnivariatePolynomial = polynomial.UnivariatePolynomial;
pub const MultivariatePolynomial = polynomial.MultivariatePolynomial;
pub const FFT = polynomial.FFT;
pub const NTT = polynomial.NTT;
pub const PolynomialCommitment = polynomial.PolynomialCommitment;

test "crypto module loads" {
    const allocator = std.testing.allocator;
    const input = [_]field.FieldElement{
        field.FieldElement.fromU64(1),
        field.FieldElement.fromU64(2),
    };
    
    const output = try Hash.poseidon2(&input, allocator);
    try std.testing.expect(output.len == poseidon2_mod.STATE_WIDTH);
}
