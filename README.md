# hash-multizig

A Zig port of [leanMultisig](https://github.com/leanEthereum/leanMultisig) - a minimal zkVM targeting XMSS aggregation and recursion.

## Overview

hash-multizig is a port of leanMultisig from Rust to Zig, maintaining the same functionality while leveraging Zig's performance and safety features. The project uses proving systems like WHIR, SuperSpartan, Univariate Skip, and Logup*.

## Status

🚧 **Work in Progress** - This is an active porting effort. See [PORTING_TASKS.md](./PORTING_TASKS.md) for progress.

## Features

- **Finite Field Arithmetic**: KoalaBear field operations (compatible with leanMultisig)
- **Cryptographic Primitives**: Poseidon2 hash function with SIMD optimizations
- **Proving Systems**: WHIR, SuperSpartan, Univariate Skip, Logup*
- **zkVM Core**: Virtual machine for zero-knowledge proofs
- **XMSS Aggregation**: Extended Merkle Signature Scheme with aggregation support (compatible with leanMultisig)
- **Recursion**: Recursive proof systems (1-to-1 and n-to-1)

## Dependencies

- **No external dependencies**: All implementations are self-contained
- **Note**: XMSS implementation is inspired by [hash-zig](https://github.com/blockblaz/hash-zig) but created independently to match leanMultisig's specific requirements
- **Future**: hash-zig dependency may be added when leanMultisig adds it as a dependency to leanSig

## Requirements

- Zig 0.14.1 or later
- For AVX-512 optimizations: x86-64 CPU with AVX-512F support

## Building

### Basic Build

```bash
# Fetch dependencies
zig build --fetch

# Build library and executable
zig build

# Build with optimizations
zig build -Doptimize=ReleaseFast

# Build with AVX-512 SIMD (8-wide)
zig build -Doptimize=ReleaseFast -Dsimd-width=8
```

### Build Options

- `-Doptimize=ReleaseFast`: Optimized for speed (default for benchmarks)
- `-Doptimize=ReleaseSmall`: Optimized for size
- `-Dsimd-width=4|8`: SIMD width (4-wide default, 8-wide for AVX-512)
- `-Ddebug-logs=true`: Enable debug logging (default: false)

## Running

```bash
# Run the main executable
zig build run

# Run with arguments
zig build run -- <args>
```

## Testing

```bash
# Run all tests
zig build test

# Run module-specific tests
zig build test-field
zig build test-crypto

# Run tests with optimizations
zig build test -Doptimize=ReleaseFast
```

## Benchmarking

```bash
# Build and run benchmarks
zig build benchmark

# Build benchmarks with optimizations
zig build benchmark -Doptimize=ReleaseFast
```

## Code Quality

```bash
# Check code formatting
zig build lint

# Format code
zig build fmt
```

## Project Structure

```
hash-multizig/
├── src/
│   ├── field/          # Finite field arithmetic
│   ├── crypto/          # Cryptographic primitives
│   ├── air/             # Algebraic Intermediate Representation
│   ├── proving/         # Proving systems (WHIR, SuperSpartan, etc.)
│   ├── zkvm/            # zkVM core
│   ├── xmss/            # XMSS signatures and aggregation
│   ├── recursion/       # Recursive proofs
│   ├── root.zig         # Main library entry point
│   └── main.zig         # CLI entry point
├── benchmark/           # Benchmark suite
├── build.zig            # Build configuration
├── build.zig.zon        # Package dependencies
└── PORTING_TASKS.md     # Porting progress and tasks
```

## Development

See [DEVELOPMENT.md](./DEVELOPMENT.md) for development guidelines and contribution instructions.

## License

Licensed under the Apache License 2.0 - see [LICENSE](./LICENSE) file for details.

## Acknowledgments

- [leanMultisig](https://github.com/leanEthereum/leanMultisig) - Original Rust implementation
- [hash-zig](https://github.com/blockblaz/hash-zig) - Inspiration for Zig implementations (though we implement independently for leanMultisig compatibility)

