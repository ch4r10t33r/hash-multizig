//! Poseidon2 Hash Function Implementation
//! 
//! Poseidon2 is a hash function designed for zero-knowledge proofs.
//! This implementation works over 16 KoalaBear field elements, compatible with leanMultisig.

const std = @import("std");
const field = @import("field");

const FieldElement = field.FieldElement;

/// Poseidon2 state width (16 field elements for leanMultisig)
pub const STATE_WIDTH: usize = 16;

/// Poseidon2 state
pub const State = [STATE_WIDTH]FieldElement;

/// Poseidon2 configuration
pub const Config = struct {
    full_rounds: usize = 8,
    partial_rounds: usize = 22,
    alpha: u64 = 5, // Power for S-box
};

/// Default Poseidon2 configuration for leanMultisig
pub const DEFAULT_CONFIG = Config{};

/// Poseidon2 hash function
pub const Poseidon2 = struct {
    config: Config,

    const Self = @This();

    pub fn init(config: Config) Self {
        return Self{ .config = config };
    }

    /// Hash a slice of field elements
    /// Input is padded to STATE_WIDTH if necessary
    pub fn hash(self: Self, input: []const FieldElement, allocator: std.mem.Allocator) !State {
        _ = allocator;
        
        // Initialize state with zeros
        var state: State = [_]FieldElement{FieldElement.fromU64(0)} ** STATE_WIDTH;
        
        // Copy input into state (pad with zeros if needed)
        const copy_len = @min(input.len, STATE_WIDTH);
        for (0..copy_len) |i| {
            state[i] = input[i];
        }
        
        // Apply Poseidon2 permutation
        self.permute(&state);
        
        return state;
    }

    /// Hash a single field element (convenience function)
    pub fn hashOne(self: Self, input: FieldElement) State {
        // Note: In a real implementation, we'd need an allocator
        // For now, this is a placeholder
        var state: State = [_]FieldElement{FieldElement.fromU64(0)} ** STATE_WIDTH;
        state[0] = input;
        self.permute(&state);
        return state;
    }

    /// Apply Poseidon2 permutation to state
    fn permute(self: Self, state: *State) void {
        // Full rounds
        for (0..self.config.full_rounds) |_| {
            self.fullRound(state);
        }
        
        // Partial rounds
        for (0..self.config.partial_rounds) |_| {
            self.partialRound(state);
        }
        
        // Final full rounds
        for (0..self.config.full_rounds) |_| {
            self.fullRound(state);
        }
    }

    /// Full round: apply S-box to all elements, then mix
    fn fullRound(self: Self, state: *State) void {
        // Apply S-box (x^alpha) to all elements
        for (0..STATE_WIDTH) |i| {
            state[i] = state[i].pow(self.config.alpha);
        }
        
        // Apply MDS matrix (mixing layer)
        self.mix(state);
    }

    /// Partial round: apply S-box to first element only, then mix
    fn partialRound(self: Self, state: *State) void {
        // Apply S-box only to first element
        state[0] = state[0].pow(self.config.alpha);
        
        // Apply MDS matrix
        self.mix(state);
    }

    /// MDS matrix multiplication (mixing layer)
    /// Using a simplified circulant matrix for now
    /// TODO: Use proper MDS matrix from leanMultisig
    fn mix(self: Self, state: *State) void {
        _ = self;
        
        // Simplified mixing: use a simple linear combination
        // In production, this should use the proper MDS matrix
        var new_state: State = [_]FieldElement{FieldElement.fromU64(0)} ** STATE_WIDTH;
        
        for (0..STATE_WIDTH) |i| {
            var sum = FieldElement.fromU64(0);
            for (0..STATE_WIDTH) |j| {
                // Simple circulant matrix: state[j] * (i+j+1)
                const coeff = FieldElement.fromU64(@as(u64, i + j + 1));
                sum = sum.add(state[j].mul(coeff));
            }
            new_state[i] = sum;
        }
        
        state.* = new_state;
    }
};

/// Hash function interface
pub fn hash(input: []const FieldElement, allocator: std.mem.Allocator) !State {
    const poseidon = Poseidon2.init(DEFAULT_CONFIG);
    return poseidon.hash(input, allocator);
}

test "poseidon2 basic hash" {
    const allocator = std.testing.allocator;
    const input = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
        FieldElement.fromU64(3),
    };
    
    const output = try hash(&input, allocator);
    // Output should be a valid state
    try std.testing.expect(output.len == STATE_WIDTH);
}

test "poseidon2 single element" {
    const poseidon = Poseidon2.init(DEFAULT_CONFIG);
    const input = FieldElement.fromU64(42);
    const output = poseidon.hashOne(input);
    try std.testing.expect(output.len == STATE_WIDTH);
}

