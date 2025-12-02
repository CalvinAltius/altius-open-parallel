# OpenParallel Examples

This directory contains real-world examples demonstrating how to use OpenParallel libraries in practical scenarios.

## Examples

### 1. UniswapStylePair.sol

**Use Case:** Decentralized exchange pair contract

**Libraries Used:**
- `ParallelAddress` - Branchless address sorting for deterministic pair addresses
- `ParallelLogic` - Conditional value selection
- `ParallelSaturation` - Safe arithmetic for reserve calculations

**Key Features:**
- Deterministic pair address generation (critical for DEX)
- Branchless address sorting (no if/else)
- Saturation arithmetic prevents overflow reverts
- Linear execution paths for parallel analysis

**Why It Matters:**
Uniswap-style pairs require deterministic addresses. Branchless sorting ensures the same token pair always produces the same address, regardless of input order.

---

### 2. FeeCalculator.sol

**Use Case:** Fee calculation system with tiered pricing

**Libraries Used:**
- `ParallelLookup` - O(1) fee tier lookups (replaces switch/case)
- `ParallelLogic` - Conditional fee calculations
- `ParallelErrors` - Error accumulation without reverts

**Key Features:**
- O(1) fee tier lookup using memory tables
- Multiple tier support with nested lookups
- Error accumulation for batch validation
- Power-of-two multipliers for efficient calculations

**Why It Matters:**
Replaces expensive switch/case statements with O(1) lookups, making fee calculations predictable and gas-efficient.

---

### 3. SafeCounter.sol

**Use Case:** Counter and balance management with saturation arithmetic

**Libraries Used:**
- `ParallelSaturation` - Safe increment/decrement that never reverts
- `ParallelLogic` - Conditional checks
- `ParallelErrors` - Error detection

**Key Features:**
- Counters that saturate at MAX instead of reverting
- Balance management with floor at zero
- Transfer operations with overflow/underflow protection
- Statistics calculation with safe arithmetic

**Why It Matters:**
Enables counters and accumulators that complete transactions even at boundaries, maintaining linear execution paths for parallel execution engines.

---

### 4. HexParser.sol

**Use Case:** High-performance hex string parsing

**Libraries Used:**
- `ParallelString` - Branchless character processing
- `ParallelLogic` - Conditional parsing logic
- `ParallelErrors` - Error accumulation

**Key Features:**
- Branchless character validation
- Case-insensitive hex parsing
- Batch validation of hex strings
- Hex to bytes conversion

**Why It Matters:**
String parsing typically involves heavy branching. Branchless operations enable high-performance parsing suitable for batch processing and parallel execution.

---

### 5. BatchValidator.sol

**Use Case:** Batch validation with error accumulation

**Libraries Used:**
- `ParallelErrors` - Error code accumulation
- `ParallelMath` - Range validation
- `ParallelLogic` - Conditional processing
- `ParallelMemory` - Conditional memory operations

**Key Features:**
- Validates multiple items without reverting
- Accumulates all errors for reporting
- Clamps invalid values and reports which were clamped
- Multiple condition validation

**Why It Matters:**
Instead of reverting on first error, processes all items and reports all errors. Essential for parallel execution where you want to process everything in one transaction.

---

## Running Examples

### Compile Examples

```bash
npx hardhat compile
```

### Deploy Examples

```bash
npx hardhat run scripts/deploy-examples.js
```

### Test Examples

Each example can be tested by creating test contracts that use them:

```solidity
import "./examples/UniswapStylePair.sol";

contract TestPair {
    UniswapStylePair pair;
    
    function test() public {
        pair = new UniswapStylePair();
        pair.createPair(tokenA, tokenB);
    }
}
```

## Design Patterns

### Pattern 1: Branchless Selection

```solidity
// Instead of: if (condition) return a; else return b;
uint256 result = ParallelLogic.select(condition, a, b);
```

### Pattern 2: Error Accumulation

```solidity
uint256 errors = 0;
errors = ParallelErrors.combineErrors(
    errors,
    ParallelErrors.requireNoBranch(condition, ERROR_CODE)
);
// Process all items, report all errors at once
```

### Pattern 3: Saturation Arithmetic

```solidity
// Instead of: if (a + b < a) revert();
uint256 sum = ParallelSaturation.addSaturate(a, b);
// Returns MAX on overflow, never reverts
```

### Pattern 4: Lookup Tables

```solidity
// Instead of: switch(tier) { case 0: return 100; ... }
uint256 fee = ParallelLookup.getFeeTier(tier);
// O(1) lookup, no branching
```

### Pattern 5: Branchless Character Processing

```solidity
// Instead of: if (char >= 'A' && char <= 'Z') return char + 32;
uint8 lower = ParallelString.toLower(char);
// Branchless case conversion
```

## Best Practices

1. **Use Saturation Arithmetic for Counters**: Prefer `addSaturate` over reverting on overflow
2. **Accumulate Errors**: Use `ParallelErrors` to collect all errors instead of reverting early
3. **Use Lookup Tables**: Replace switch/case with O(1) lookups
4. **Sort Addresses Branchlessly**: Use `ParallelAddress.sortAddresses` for deterministic ordering
5. **Validate in Batches**: Process all items and report all errors together

## Gas Considerations

- **Lookup Tables**: Much cheaper than switch/case with many branches
- **Saturation Arithmetic**: Slightly more expensive than unchecked, but safer and branchless
- **Error Accumulation**: Cheaper than multiple reverts
- **Branchless Operations**: Predictable gas costs, better for parallel analysis

## Integration Tips

1. Start with core operations (`ParallelLogic`, `ParallelMath`)
2. Add error handling (`ParallelErrors`) for robust validation
3. Use lookup tables (`ParallelLookup`) for configuration data
4. Apply saturation arithmetic (`ParallelSaturation`) for counters
5. Use string operations (`ParallelString`) for parsing

## Further Reading

- See module-specific READMEs in `contracts/[module]/README.md`
- Check test files in `test/[module]/` for usage examples
- Review main README.md for library overview

