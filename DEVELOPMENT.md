# Development Guide

This document provides guidelines for developing hash-multizig.

## Getting Started

### Prerequisites

- Zig 0.14.1 or later
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd hash-multizig
```

2. Fetch dependencies:
```bash
zig build --fetch
```

3. Verify the build:
```bash
zig build test
```

## Development Workflow

### Code Formatting

Zig has built-in formatting. Always format your code before committing:

```bash
zig build fmt
```

Or check formatting:
```bash
zig build lint
```

### Running Tests

Run all tests:
```bash
zig build test
```

Run specific module tests:
```bash
zig build test-field
zig build test-crypto
```

### Building

Debug build (default):
```bash
zig build
```

Release build:
```bash
zig build -Doptimize=ReleaseFast
```

### Benchmarking

Build and run benchmarks:
```bash
zig build benchmark
```

## Project Structure

### Module Organization

The project is organized into modules:

- **field/**: Finite field arithmetic (KoalaBear field from hash-zig)
- **crypto/**: Cryptographic primitives (Poseidon2, Merkle trees, polynomials)
- **air/**: Algebraic Intermediate Representation for constraints
- **proving/**: Proving systems (WHIR, SuperSpartan, Univariate Skip, Logup*)
- **zkvm/**: zkVM core implementation
- **xmss/**: XMSS signatures and aggregation
- **recursion/**: Recursive proof systems

### Adding New Code

1. Create files in the appropriate module directory
2. Export public APIs from `root.zig` in each module
3. Add tests alongside your code
4. Update documentation

### Dependencies

The project is currently self-contained with no external dependencies. All implementations (field arithmetic, Poseidon2, XMSS) are created independently to ensure compatibility with leanMultisig's specific requirements.

**Note**: The implementations are inspired by [hash-zig](https://github.com/blockblaz/hash-zig) but created independently because:
- leanMultisig uses a different version of XMSS than hash-zig
- We need to ensure compatibility with leanMultisig's exact requirements
- hash-zig dependency may be added in the future when leanMultisig adds it as a dependency to leanSig

## Testing Guidelines

### Unit Tests

- Place tests in the same file as the code being tested
- Use descriptive test names
- Test both success and failure cases

Example:
```zig
test "field addition" {
    const a: Field = ...;
    const b: Field = ...;
    const result = Field.add(a, b);
    try std.testing.expectEqual(expected, result);
}
```

### Integration Tests

- Create integration tests in dedicated test files
- Test cross-module interactions
- Test end-to-end workflows

## Performance Considerations

### SIMD Optimizations

- Use `-Dsimd-width=8` for AVX-512 support (x86-64 only)
- Default is 4-wide SIMD (SSE4.1/NEON)
- Profile to identify hot paths

### Memory Management

- Use appropriate allocators for each use case
- Prefer stack allocation when possible
- Use arena allocators for temporary data

## Debugging

### Debug Logs

Enable debug logging:
```bash
zig build -Ddebug-logs=true
```

Debug logs are controlled by build-time flags and have zero overhead when disabled.

### Debug Build

Use debug builds for development:
```bash
zig build
```

## CI/CD

The project uses GitHub Actions for CI. See `.github/workflows/ci.yml` for configuration.

CI runs:
- Linting (format check)
- Build on multiple platforms (Linux, macOS, Windows)
- Tests
- Module-specific tests
- Benchmarks (may be skipped if not implemented)

## Contributing

1. Create a feature branch
2. Make your changes
3. Add tests
4. Ensure all tests pass: `zig build test`
5. Format code: `zig build fmt`
6. Check linting: `zig build lint`
7. Submit a pull request

## Porting Progress

See [PORTING_TASKS.md](./PORTING_TASKS.md) for detailed porting tasks and progress.

## Resources

- [Zig Language Reference](https://ziglang.org/documentation/)
- [Zig Build System](https://ziglang.org/documentation/0.14.1/#Zig-Build-System)
- [leanMultisig](https://github.com/leanEthereum/leanMultisig) - Original Rust implementation
- [hash-zig](https://github.com/blockblaz/hash-zig) - Inspiration for Zig implementations (reference only)

