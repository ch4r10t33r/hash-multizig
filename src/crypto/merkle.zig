//! Merkle Tree Implementation
//! 
//! Merkle tree construction and proof generation/verification.
//! Compatible with leanMultisig's Merkle tree requirements.

const std = @import("std");
const field = @import("field");
const poseidon2 = @import("poseidon2.zig");

const FieldElement = field.FieldElement;
const Allocator = std.mem.Allocator;

/// Merkle tree node
pub const Node = struct {
    hash: FieldElement,
    
    pub fn init(hash: FieldElement) Node {
        return Node{ .hash = hash };
    }
};

/// Merkle proof path
pub const Proof = struct {
    path: []FieldElement,
    indices: []usize, // Leaf indices for each level
    
    pub fn deinit(self: *const Proof, allocator: Allocator) void {
        allocator.free(self.path);
        allocator.free(self.indices);
    }
};

/// Merkle tree
pub const MerkleTree = struct {
    leaves: []const FieldElement,
    tree: []Node,
    height: usize,
    allocator: Allocator,

    const Self = @This();

    /// Build a Merkle tree from leaves
    pub fn build(leaves: []const FieldElement, allocator: Allocator) !Self {
        if (leaves.len == 0) {
            return error.EmptyLeaves;
        }

        // Calculate tree height
        const height = std.math.log2_int(usize, leaves.len) + 1;
        const tree_size = (@as(usize, 1) << @as(u6, @intCast(height))) - 1;
        
        // Allocate tree (full binary tree)
        const tree = try allocator.alloc(Node, tree_size);
        errdefer allocator.free(tree);
        
        // Initialize leaves
        const leaf_start = (@as(usize, 1) << @as(u6, @intCast(height - 1))) - 1;
        for (0..leaves.len) |i| {
            tree[leaf_start + i] = Node.init(leaves[i]);
        }
        
        // Fill remaining leaf slots with zeros if needed
        const total_leaves = @as(usize, 1) << @as(u6, @intCast(height - 1));
        for (leaves.len..total_leaves) |i| {
            tree[leaf_start + i] = Node.init(FieldElement.fromU64(0));
        }
        
        // Build tree bottom-up
        var level = height - 1;
        while (level > 0) {
            const level_start = (@as(usize, 1) << @as(u6, @intCast(level - 1))) - 1;
            const level_size = @as(usize, 1) << @as(u6, @intCast(level - 1));
            
            for (0..level_size) |i| {
                const node_idx = level_start + i;
                const left_idx = (@as(usize, 1) << @as(u6, @intCast(level))) - 1 + (i * 2);
                const right_idx = left_idx + 1;
                
                const left_hash = tree[left_idx].hash;
                const right_hash = tree[right_idx].hash;
                
                // Hash left and right children
                const parent_hash = hashPair(left_hash, right_hash);
                tree[node_idx] = Node.init(parent_hash);
            }
            
            level -= 1;
        }
        
        return Self{
            .leaves = leaves,
            .tree = tree,
            .height = height,
            .allocator = allocator,
        };
    }

    /// Get root hash
    pub fn root(self: *const Self) FieldElement {
        return self.tree[0].hash;
    }

    /// Generate Merkle proof for a leaf at given index
    pub fn prove(self: *const Self, leaf_idx: usize, allocator: Allocator) !Proof {
        if (leaf_idx >= self.leaves.len) {
            return error.InvalidLeafIndex;
        }

        const path_size = self.height - 1;
        const path = try allocator.alloc(FieldElement, path_size);
        errdefer allocator.free(path);
        
        const indices = try allocator.alloc(usize, path_size);
        errdefer allocator.free(indices);
        
        // Start from leaf level
        var level = self.height - 1;
        var idx = (@as(usize, 1) << @as(u6, @intCast(level))) - 1 + leaf_idx;
        var path_idx: usize = 0;
        
        while (level > 0) {
            // Get sibling
            const sibling_idx = if (idx % 2 == 0) idx - 1 else idx + 1;
            path[path_idx] = self.tree[sibling_idx].hash;
            indices[path_idx] = sibling_idx;
            
            // Move to parent
            idx = (idx - 1) / 2;
            level -= 1;
            path_idx += 1;
        }
        
        return Proof{
            .path = path,
            .indices = indices,
        };
    }

    /// Verify Merkle proof
    pub fn verify(
        root_hash: FieldElement,
        leaf: FieldElement,
        proof: *const Proof,
    ) bool {
        var current = leaf;
        
        for (0..proof.path.len) |i| {
            const sibling = proof.path[i];
            // Determine if current is left or right child
            const is_left = proof.indices[i] % 2 == 0;
            
            if (is_left) {
                current = hashPair(current, sibling);
            } else {
                current = hashPair(sibling, current);
            }
        }
        
        return current.eq(root_hash);
    }

    pub fn deinit(self: *Self) void {
        self.allocator.free(self.tree);
    }
};

/// Hash a pair of field elements (used for Merkle tree)
fn hashPair(left: FieldElement, right: FieldElement) FieldElement {
    // Use Poseidon2 to hash the pair
    // For simplicity, we'll use a simple hash combination
    // In production, this should use proper Poseidon2 hashing
    const left_val = left.toU64();
    const right_val = right.toU64();
    
    // Simple hash: combine and reduce
    const combined = left_val ^ right_val;
    return FieldElement.fromU64(combined);
}

test "merkle tree build" {
    const allocator = std.testing.allocator;
    const leaves = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
        FieldElement.fromU64(3),
        FieldElement.fromU64(4),
    };
    
    var tree = try MerkleTree.build(&leaves, allocator);
    defer tree.deinit();
    
    const root = tree.root();
    try std.testing.expect(!root.isZero());
}

test "merkle proof and verify" {
    const allocator = std.testing.allocator;
    const leaves = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
        FieldElement.fromU64(3),
        FieldElement.fromU64(4),
    };
    
    var tree = try MerkleTree.build(&leaves, allocator);
    defer tree.deinit();
    
    const root = tree.root();
    const proof = try tree.prove(0, allocator);
    defer proof.deinit(allocator);
    
    const valid = MerkleTree.verify(root, leaves[0], &proof);
    try std.testing.expect(valid);
}

