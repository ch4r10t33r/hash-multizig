# Verification Plan for leanMultisig Compatibility

## Current Status

### ✅ Implemented (Not Yet Verified)
- KoalaBear field arithmetic (`src/field/koalabear.zig`)
- Poseidon2 hash function (`src/crypto/poseidon2.zig`)
- Merkle trees (`src/crypto/merkle.zig`)
- XMSS structure placeholder (`src/xmss/scheme.zig`)

### ❌ Not Verified
- **Field operations**: No cross-validation with leanMultisig outputs
- **Poseidon2**: No comparison with leanMultisig's Poseidon2 outputs
- **Merkle trees**: No cross-validation
- **XMSS**: Not implemented, cannot verify

## Verification Requirements

### 1. Field Arithmetic Verification

**What to verify:**
- Field operations produce identical results to leanMultisig
- Field modulus matches exactly: `0xFFFFFFFF00000001`
- Reduction operations match

**How to verify:**
1. Generate test vectors from leanMultisig (Rust):
   ```rust
   // In leanMultisig
   let a = FieldElement::from(100);
   let b = FieldElement::from(50);
   let sum = a + b;
   let product = a * b;
   // Export as JSON/test vectors
   ```

2. Compare with our implementation:
   ```zig
   // In hash-multizig
   const a = FieldElement.fromU64(100);
   const b = FieldElement.fromU64(50);
   const sum = a.add(b);
   const product = a.mul(b);
   // Compare outputs
   ```

3. Create cross-language test:
   - Generate test vectors from leanMultisig
   - Load and verify in Zig implementation
   - Ensure byte-for-byte compatibility

### 2. Poseidon2 Verification

**What to verify:**
- Poseidon2 hash outputs match leanMultisig exactly
- 16-element state width matches
- Permutation rounds and constants match
- MDS matrix matches

**How to verify:**
1. Generate test vectors from leanMultisig:
   ```rust
   // In leanMultisig
   let input = [FieldElement; 16] = ...;
   let output = poseidon2_hash(input);
   // Export output
   ```

2. Compare outputs:
   ```zig
   // In hash-multizig
   const input: [16]FieldElement = ...;
   const output = try Poseidon2.hash(&input, allocator);
   // Compare with leanMultisig output
   ```

3. Verify:
   - Same input → same output
   - Test multiple input vectors
   - Verify permutation constants match

### 3. Merkle Tree Verification

**What to verify:**
- Tree construction produces same root hash
- Merkle proofs are compatible
- Proof verification works cross-language

**How to verify:**
1. Generate tree in leanMultisig:
   ```rust
   let leaves = vec![...];
   let tree = MerkleTree::build(leaves);
   let root = tree.root();
   let proof = tree.prove(leaf_index);
   ```

2. Verify in Zig:
   ```zig
   const leaves = [_]FieldElement{...};
   var tree = try MerkleTree.build(&leaves, allocator);
   const root = tree.root();
   const proof = try tree.prove(leaf_index, allocator);
   // Compare root and verify proof
   ```

3. Cross-verify:
   - Zig tree root should match Rust tree root
   - Rust proof should verify in Zig
   - Zig proof should verify in Rust (if possible)

### 4. XMSS Verification

**What to verify:**
- XMSS key generation produces compatible keys
- Signatures are compatible
- Verification works cross-language
- Aggregation produces same results

**How to verify:**
1. **Key Generation:**
   ```rust
   // In leanMultisig
   let keypair = XMSS::generate(seed, activation_epoch, num_epochs);
   let pubkey_bytes = keypair.public_key.to_bytes();
   let privkey_bytes = keypair.private_key.to_bytes();
   ```

   ```zig
   // In hash-multizig
   const keypair = try XMSS.KeyPair.generate(allocator, seed, activation_epoch, num_epochs);
   const pubkey_bytes = try keypair.public_key.toBytes();
   const privkey_bytes = try keypair.private_key.toBytes();
   // Compare bytes
   ```

2. **Signing:**
   ```rust
   // In leanMultisig
   let signature = keypair.sign(message, epoch);
   let sig_bytes = signature.to_bytes();
   ```

   ```zig
   // In hash-multizig
   const signature = try keypair.sign(message, epoch);
   var sig_bytes: [MAX_SIG_SIZE]u8 = undefined;
   const sig_len = try signature.toBytes(&sig_bytes);
   // Compare bytes
   ```

3. **Verification:**
   - Rust signature should verify in Zig
   - Zig signature should verify in Rust
   - Same message + epoch + keypair → same signature

4. **Aggregation:**
   - Aggregate same signatures in both implementations
   - Compare aggregated signature bytes
   - Verify aggregated signature in both implementations

## Implementation Steps

### Phase 1: Field & Poseidon2 Verification
1. Clone leanMultisig repository
2. Create test vector generator in Rust (leanMultisig)
3. Generate test vectors for:
   - Field operations (add, mul, div, inverse)
   - Poseidon2 hashes (various inputs)
4. Create test vector loader in Zig
5. Implement comparison tests
6. Fix any discrepancies

### Phase 2: Merkle Tree Verification
1. Generate Merkle tree test vectors from leanMultisig
2. Compare tree roots
3. Test proof generation and verification
4. Ensure cross-compatibility

### Phase 3: XMSS Implementation & Verification
1. Study leanMultisig's XMSS implementation:
   - Key generation algorithm
   - Signing algorithm
   - Verification algorithm
   - Aggregation algorithm
   - Tree structure
   - Hash functions used
2. Implement XMSS in Zig matching leanMultisig exactly
3. Generate test vectors from leanMultisig
4. Compare key generation outputs
5. Compare signature outputs
6. Test cross-language verification
7. Test aggregation compatibility

## Test Infrastructure Needed

### 1. Test Vector Format
```json
{
  "field_operations": [
    {
      "operation": "add",
      "a": "100",
      "b": "50",
      "expected": "150"
    }
  ],
  "poseidon2": [
    {
      "input": ["1", "2", "3", ...],
      "expected_output": ["...", "...", ...]
    }
  ],
  "xmss": [
    {
      "seed": "...",
      "activation_epoch": 0,
      "num_epochs": 10,
      "expected_pubkey": "...",
      "message": "...",
      "epoch": 0,
      "expected_signature": "..."
    }
  ]
}
```

### 2. Cross-Language Test Runner
- Script to run leanMultisig tests and capture outputs
- Script to run hash-multizig tests
- Comparison tool to verify outputs match

### 3. Continuous Integration
- GitHub Actions workflow that:
  1. Builds leanMultisig
  2. Generates test vectors
  3. Builds hash-multizig
  4. Runs compatibility tests
  5. Reports any mismatches

## Current Limitations

1. **No Access to leanMultisig Source**: Need to clone and study the repository
2. **XMSS Not Implemented**: Cannot verify what doesn't exist
3. **No Test Vectors**: Need to generate from leanMultisig
4. **Simplified Implementations**: Current implementations may be simplified versions that need refinement

## Next Steps

1. **Immediate**: Study leanMultisig's actual implementations
   - Field arithmetic implementation
   - Poseidon2 implementation
   - XMSS implementation

2. **Short-term**: Generate test vectors from leanMultisig

3. **Medium-term**: Implement proper XMSS matching leanMultisig

4. **Long-term**: Full cross-compatibility test suite

