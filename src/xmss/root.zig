//! XMSS (Extended Merkle Signature Scheme) module
//! 
//! This module provides XMSS signature operations and aggregation,
//! compatible with leanMultisig's XMSS implementation.
//! 
//! Note: leanMultisig uses a different version of XMSS than hash-zig.
//! This implementation is inspired by hash-zig but created independently
//! to match leanMultisig's specific XMSS requirements.

const std = @import("std");
const field = @import("field");
const crypto = @import("crypto");

// Export XMSS scheme implementation
pub const scheme = @import("scheme.zig");
pub const KeyPair = scheme.KeyPair;
pub const PublicKey = scheme.PublicKey;
pub const PrivateKey = scheme.PrivateKey;
pub const Signature = scheme.Signature;
pub const Aggregation = scheme.Aggregation;

// Re-export for convenience
pub const XMSS = scheme;

test "xmss module loads" {
    // Placeholder test
    try std.testing.expect(true);
}

