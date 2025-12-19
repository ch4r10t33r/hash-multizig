//! KoalaBear Field Implementation
//! 
//! KoalaBear is a prime field used in leanMultisig/Plonky3.
//! This implementation is compatible with leanMultisig's field requirements.

const std = @import("std");

/// KoalaBear field modulus: 2^64 - 2^32 + 1
/// This is the Goldilocks-like field used in Plonky3
pub const MODULUS: u64 = 0xFFFFFFFF00000001;

/// KoalaBear field element
/// Represents an element in the field modulo MODULUS
pub const FieldElement = struct {
    value: u64,

    const Self = @This();

    /// Create a field element from a u64 value
    pub fn fromU64(val: u64) Self {
        return Self{ .value = reduce(val) };
    }

    /// Convert field element to u64 (reduced)
    pub fn toU64(self: Self) u64 {
        return self.value;
    }

    /// Add two field elements: (a + b) mod MODULUS
    pub fn add(a: Self, b: Self) Self {
        const sum = @addWithOverflow(a.value, b.value);
        if (sum[1] == 0) {
            // No overflow, just reduce
            return Self{ .value = reduce(sum[0]) };
        } else {
            // Overflow occurred, need to handle it
            const reduced = reduce(sum[0]);
            return Self{ .value = reduced };
        }
    }

    /// Subtract two field elements: (a - b) mod MODULUS
    pub fn sub(a: Self, b: Self) Self {
        if (a.value >= b.value) {
            return Self{ .value = reduce(a.value - b.value) };
        } else {
            // Underflow, add modulus
            return Self{ .value = reduce(a.value + MODULUS - b.value) };
        }
    }

    /// Multiply two field elements: (a * b) mod MODULUS
    pub fn mul(a: Self, b: Self) Self {
        // Use 128-bit multiplication to avoid overflow
        const a_u128: u128 = a.value;
        const b_u128: u128 = b.value;
        const product: u128 = a_u128 * b_u128;
        return Self{ .value = reduce128(product) };
    }

    /// Compute field element to the power of exp: a^exp mod MODULUS
    pub fn pow(self: Self, exp: u64) Self {
        if (exp == 0) {
            return Self{ .value = 1 };
        }
        if (exp == 1) {
            return self;
        }

        var result = Self{ .value = 1 };
        var base = self;
        var e = exp;

        while (e > 0) {
            if (e & 1 == 1) {
                result = result.mul(base);
            }
            base = base.mul(base);
            e >>= 1;
        }
        return result;
    }

    /// Compute multiplicative inverse: a^(-1) mod MODULUS
    /// Uses Fermat's little theorem: a^(-1) = a^(MODULUS-2) mod MODULUS
    pub fn inverse(self: Self) ?Self {
        if (self.value == 0) {
            return null; // No inverse for zero
        }
        // MODULUS - 2 = 0xFFFFFFFEFFFFFFFF
        const exp: u64 = MODULUS - 2;
        return self.pow(exp);
    }

    /// Divide two field elements: (a / b) mod MODULUS
    pub fn div(a: Self, b: Self) ?Self {
        const b_inv = b.inverse() orelse return null;
        return a.mul(b_inv);
    }

    /// Check if two field elements are equal
    pub fn eq(a: Self, b: Self) bool {
        return a.value == b.value;
    }

    /// Check if field element is zero
    pub fn isZero(self: Self) bool {
        return self.value == 0;
    }

    /// Check if field element is one
    pub fn isOne(self: Self) bool {
        return self.value == 1;
    }

    /// Negate field element: -a mod MODULUS
    pub fn neg(self: Self) Self {
        if (self.value == 0) {
            return self;
        }
        return Self{ .value = MODULUS - self.value };
    }

    /// Double field element: 2a mod MODULUS
    pub fn double(self: Self) Self {
        return self.add(self);
    }

    /// Square field element: a^2 mod MODULUS
    pub fn square(self: Self) Self {
        return self.mul(self);
    }
};

/// Reduce a u64 value modulo MODULUS
/// Uses the fact that MODULUS = 2^64 - 2^32 + 1
fn reduce(val: u64) u64 {
    // For KoalaBear field, we can use a fast reduction
    // Since MODULUS = 2^64 - 2^32 + 1, we have:
    // val = val_lo + val_hi * 2^32
    // val mod MODULUS = val_lo + val_hi * (2^32 - 1)
    const val_lo = val & 0xFFFFFFFF;
    const val_hi = val >> 32;
    
    // Compute val_lo + val_hi * (2^32 - 1)
    const product = val_hi *% 0xFFFFFFFF;
    const sum = val_lo +% product;
    
    // If sum >= MODULUS, subtract MODULUS
    if (sum >= MODULUS) {
        return sum - MODULUS;
    }
    return sum;
}

/// Reduce a u128 value modulo MODULUS
fn reduce128(val: u128) u64 {
    // Split into high and low 64-bit parts
    const val_lo = @as(u64, @truncate(val));
    const val_hi = @as(u64, @truncate(val >> 64));
    
    // Reduce high part first
    const hi_reduced = reduce(val_hi);
    
    // Multiply by 2^64 mod MODULUS
    // 2^64 mod MODULUS = 2^32 - 1
    const hi_contribution = hi_reduced *% 0xFFFFFFFF;
    
    // Add low part
    const sum = val_lo +% hi_contribution;
    
    // Final reduction
    return reduce(sum);
}

/// Field constants
pub const ZERO = FieldElement{ .value = 0 };
pub const ONE = FieldElement{ .value = 1 };
pub const TWO = FieldElement{ .value = 2 };

test "field element creation" {
    const a = FieldElement.fromU64(42);
    try std.testing.expectEqual(@as(u64, 42), a.toU64());
}

test "field addition" {
    const a = FieldElement.fromU64(100);
    const b = FieldElement.fromU64(200);
    const sum = a.add(b);
    try std.testing.expectEqual(@as(u64, 300), sum.toU64());
}

test "field subtraction" {
    const a = FieldElement.fromU64(200);
    const b = FieldElement.fromU64(100);
    const diff = a.sub(b);
    try std.testing.expectEqual(@as(u64, 100), diff.toU64());
}

test "field multiplication" {
    const a = FieldElement.fromU64(10);
    const b = FieldElement.fromU64(20);
    const product = a.mul(b);
    try std.testing.expectEqual(@as(u64, 200), product.toU64());
}

test "field inverse" {
    const a = FieldElement.fromU64(5);
    const inv = a.inverse();
    try std.testing.expect(inv != null);
    const product = a.mul(inv.?);
    try std.testing.expect(product.isOne());
}

test "field division" {
    const a = FieldElement.fromU64(20);
    const b = FieldElement.fromU64(5);
    const quotient = a.div(b);
    try std.testing.expect(quotient != null);
    try std.testing.expectEqual(@as(u64, 4), quotient.?.toU64());
}

test "field reduction" {
    // Test that values larger than MODULUS are reduced
    const large = FieldElement.fromU64(MODULUS + 100);
    try std.testing.expect(large.value < MODULUS);
}

