//! Polynomial Operations
//! 
//! This module provides polynomial arithmetic operations needed for proving systems.
//! Includes univariate and multivariate polynomials, FFT/NTT, and commitment schemes.

const std = @import("std");
const field = @import("field");

const FieldElement = field.FieldElement;
const Allocator = std.mem.Allocator;

/// Univariate polynomial over a field
pub const UnivariatePolynomial = struct {
    coefficients: []FieldElement,
    allocator: Allocator,
    degree: usize,

    const Self = @This();

    /// Create a polynomial from coefficients
    /// coefficients[0] is the constant term, coefficients[n] is x^n term
    pub fn fromCoefficients(coefficients: []const FieldElement, allocator: Allocator) !Self {
        // Remove leading zeros to get actual degree
        var degree = coefficients.len;
        while (degree > 0 and coefficients[degree - 1].isZero()) {
            degree -= 1;
        }
        
        const coeffs = try allocator.alloc(FieldElement, degree);
        errdefer allocator.free(coeffs);
        
        @memcpy(coeffs, coefficients[0..degree]);
        
        return Self{
            .coefficients = coeffs,
            .allocator = allocator,
            .degree = if (degree == 0) 0 else degree - 1,
        };
    }

    /// Evaluate polynomial at point x
    pub fn evaluate(self: *const Self, x: FieldElement) FieldElement {
        if (self.degree == 0) {
            return if (self.coefficients.len > 0) self.coefficients[0] else FieldElement.fromU64(0);
        }

        // Horner's method: a0 + x*(a1 + x*(a2 + ...))
        var result = self.coefficients[self.degree];
        var i = self.degree;
        while (i > 0) {
            i -= 1;
            result = result.mul(x).add(self.coefficients[i]);
        }
        return result;
    }

    /// Add two polynomials
    pub fn add(self: *const Self, other: *const Self, allocator: Allocator) !Self {
        const max_degree = @max(self.degree, other.degree);
        const coeffs = try allocator.alloc(FieldElement, max_degree + 1);
        errdefer allocator.free(coeffs);
        
        for (0..max_degree + 1) |i| {
            const a = if (i <= self.degree) self.coefficients[i] else FieldElement.fromU64(0);
            const b = if (i <= other.degree) other.coefficients[i] else FieldElement.fromU64(0);
            coeffs[i] = a.add(b);
        }
        
        return Self.fromCoefficients(coeffs, allocator);
    }

    /// Multiply two polynomials
    pub fn mul(self: *const Self, other: *const Self, allocator: Allocator) !Self {
        const result_degree = self.degree + other.degree;
        const coeffs = try allocator.alloc(FieldElement, result_degree + 1);
        errdefer allocator.free(coeffs);
        
        // Initialize to zero
        for (0..result_degree + 1) |i| {
            coeffs[i] = FieldElement.fromU64(0);
        }
        
        // Multiply: for each term in self, multiply with each term in other
        for (0..self.degree + 1) |i| {
            for (0..other.degree + 1) |j| {
                const product = self.coefficients[i].mul(other.coefficients[j]);
                coeffs[i + j] = coeffs[i + j].add(product);
            }
        }
        
        return Self.fromCoefficients(coeffs, allocator);
    }

    /// Get degree of polynomial
    pub fn getDegree(self: *const Self) usize {
        return self.degree;
    }

    /// Get coefficient at index i
    pub fn getCoefficient(self: *const Self, i: usize) FieldElement {
        if (i > self.degree) {
            return FieldElement.fromU64(0);
        }
        return self.coefficients[i];
    }

    pub fn deinit(self: *Self) void {
        self.allocator.free(self.coefficients);
    }
};

/// Multivariate polynomial (placeholder for future implementation)
pub const MultivariatePolynomial = struct {
    // TODO: Implement multivariate polynomial representation
    // This is needed for SuperSpartan proving system
    
    const Self = @This();
    
    pub fn deinit(self: *Self) void {
        _ = self;
        // TODO: Clean up resources
    }
};

/// FFT (Fast Fourier Transform) for polynomial evaluation
/// Note: This is a placeholder - proper FFT requires roots of unity
pub const FFT = struct {
    // TODO: Implement FFT
    // Requires:
    // - Primitive roots of unity in the field
    // - Efficient FFT algorithm
    // - Inverse FFT
    
    /// Compute FFT of polynomial coefficients
    pub fn fft(poly: *const UnivariatePolynomial, allocator: Allocator) ![]FieldElement {
        _ = poly;
        _ = allocator;
        // TODO: Implement FFT
        return error.NotImplemented;
    }
    
    /// Compute inverse FFT
    pub fn ifft(values: []const FieldElement, allocator: Allocator) !UnivariatePolynomial {
        _ = values;
        _ = allocator;
        // TODO: Implement inverse FFT
        return error.NotImplemented;
    }
};

/// NTT (Number Theoretic Transform)
/// Similar to FFT but works in finite fields
pub const NTT = struct {
    // TODO: Implement NTT
    // Requires:
    // - Primitive roots of unity in the field
    // - Efficient NTT algorithm
    // - Inverse NTT
    
    /// Compute NTT of polynomial coefficients
    pub fn ntt(poly: *const UnivariatePolynomial, allocator: Allocator) ![]FieldElement {
        _ = poly;
        _ = allocator;
        // TODO: Implement NTT
        return error.NotImplemented;
    }
    
    /// Compute inverse NTT
    pub fn intt(values: []const FieldElement, allocator: Allocator) !UnivariatePolynomial {
        _ = values;
        _ = allocator;
        // TODO: Implement inverse NTT
        return error.NotImplemented;
    }
};

/// Polynomial commitment scheme (placeholder)
pub const PolynomialCommitment = struct {
    // TODO: Implement polynomial commitment scheme
    // This is needed for proving systems like WHIR, SuperSpartan
    
    const Self = @This();
    
    /// Commit to a polynomial
    pub fn commit(poly: *const UnivariatePolynomial, allocator: Allocator) !Self {
        _ = poly;
        _ = allocator;
        // TODO: Implement commitment
        return error.NotImplemented;
    }
    
    /// Generate opening proof
    pub fn open(self: *const Self, point: FieldElement, value: FieldElement, allocator: Allocator) ![]const u8 {
        _ = self;
        _ = point;
        _ = value;
        _ = allocator;
        // TODO: Implement opening proof
        return error.NotImplemented;
    }
    
    /// Verify opening proof
    pub fn verify(commitment: *const Self, point: FieldElement, value: FieldElement, proof: []const u8) !bool {
        _ = commitment;
        _ = point;
        _ = value;
        _ = proof;
        // TODO: Implement verification
        return error.NotImplemented;
    }
    
    pub fn deinit(self: *Self) void {
        _ = self;
        // TODO: Clean up resources
    }
};

test "univariate polynomial creation" {
    const allocator = std.testing.allocator;
    const coeffs = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
        FieldElement.fromU64(3),
    };
    
    var poly = try UnivariatePolynomial.fromCoefficients(&coeffs, allocator);
    defer poly.deinit();
    
    try std.testing.expectEqual(@as(usize, 2), poly.getDegree());
    try std.testing.expectEqual(@as(u64, 1), poly.getCoefficient(0).toU64());
    try std.testing.expectEqual(@as(u64, 2), poly.getCoefficient(1).toU64());
    try std.testing.expectEqual(@as(u64, 3), poly.getCoefficient(2).toU64());
}

test "polynomial evaluation" {
    const allocator = std.testing.allocator;
    // Polynomial: 1 + 2x + 3x^2
    const coeffs = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
        FieldElement.fromU64(3),
    };
    
    var poly = try UnivariatePolynomial.fromCoefficients(&coeffs, allocator);
    defer poly.deinit();
    
    // Evaluate at x = 2: 1 + 2*2 + 3*4 = 1 + 4 + 12 = 17
    const x = FieldElement.fromU64(2);
    const result = poly.evaluate(x);
    try std.testing.expectEqual(@as(u64, 17), result.toU64());
}

test "polynomial addition" {
    const allocator = std.testing.allocator;
    // p1 = 1 + 2x
    const coeffs1 = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(2),
    };
    // p2 = 3 + 4x
    const coeffs2 = [_]FieldElement{
        FieldElement.fromU64(3),
        FieldElement.fromU64(4),
    };
    
    var p1 = try UnivariatePolynomial.fromCoefficients(&coeffs1, allocator);
    defer p1.deinit();
    var p2 = try UnivariatePolynomial.fromCoefficients(&coeffs2, allocator);
    defer p2.deinit();
    
    var sum = try p1.add(&p2, allocator);
    defer sum.deinit();
    
    // Sum should be 4 + 6x
    try std.testing.expectEqual(@as(u64, 4), sum.getCoefficient(0).toU64());
    try std.testing.expectEqual(@as(u64, 6), sum.getCoefficient(1).toU64());
}

test "polynomial multiplication" {
    const allocator = std.testing.allocator;
    // p1 = 1 + x
    const coeffs1 = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(1),
    };
    // p2 = 1 + x
    const coeffs2 = [_]FieldElement{
        FieldElement.fromU64(1),
        FieldElement.fromU64(1),
    };
    
    var p1 = try UnivariatePolynomial.fromCoefficients(&coeffs1, allocator);
    defer p1.deinit();
    var p2 = try UnivariatePolynomial.fromCoefficients(&coeffs2, allocator);
    defer p2.deinit();
    
    var product = try p1.mul(&p2, allocator);
    defer product.deinit();
    
    // Product should be 1 + 2x + x^2
    try std.testing.expectEqual(@as(u64, 1), product.getCoefficient(0).toU64());
    try std.testing.expectEqual(@as(u64, 2), product.getCoefficient(1).toU64());
    try std.testing.expectEqual(@as(u64, 1), product.getCoefficient(2).toU64());
}

