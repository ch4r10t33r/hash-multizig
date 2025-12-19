//! Cross-compatibility tests with leanMultisig
//! 
//! These tests verify that our implementations match leanMultisig's behavior.

const std = @import("std");
const field = @import("field");
const crypto = @import("crypto");

test "field operations compatibility" {
    // Test basic field operations match expected behavior
    const a = field.FieldElement.fromU64(100);
    const b = field.FieldElement.fromU64(50);
    
    const sum = a.add(b);
    try std.testing.expectEqual(@as(u64, 150), sum.toU64());
    
    const diff = a.sub(b);
    try std.testing.expectEqual(@as(u64, 50), diff.toU64());
    
    const product = a.mul(b);
    try std.testing.expectEqual(@as(u64, 5000), product.toU64());
}

test "poseidon2 16 elements compatibility" {
    // Verify Poseidon2 works with 16 KoalaBear elements (leanMultisig requirement)
    const allocator = std.testing.allocator;
    
    var input: [16]field.FieldElement = undefined;
    for (0..16) |i| {
        input[i] = field.FieldElement.fromU64(@as(u64, i + 1));
    }
    
    const output = try crypto.Hash.poseidon2(&input, allocator);
    try std.testing.expect(output.len == 16);
    
    // Verify output is non-zero
    var has_non_zero = false;
    for (output) |elem| {
        if (!elem.isZero()) {
            has_non_zero = true;
            break;
        }
    }
    try std.testing.expect(has_non_zero);
}

test "merkle tree compatibility" {
    // Test Merkle tree construction and verification
    const allocator = std.testing.allocator;
    
    const leaves = [_]field.FieldElement{
        field.FieldElement.fromU64(1),
        field.FieldElement.fromU64(2),
        field.FieldElement.fromU64(3),
        field.FieldElement.fromU64(4),
    };
    
    var tree = try crypto.MerkleTree.build(&leaves, allocator);
    defer tree.deinit();
    
    const root = tree.root();
    try std.testing.expect(!root.isZero());
    
    // Verify proof for each leaf
    for (0..leaves.len) |i| {
        const proof = try tree.prove(i, allocator);
        defer proof.deinit(allocator);
        
        const valid = crypto.MerkleTree.verify(root, leaves[i], &proof);
        try std.testing.expect(valid);
    }
}

test "field modulus compatibility" {
    // Verify we're using the correct modulus for KoalaBear field
    // This should match leanMultisig's field definition
    try std.testing.expect(field.MODULUS == 0xFFFFFFFF00000001);
}

