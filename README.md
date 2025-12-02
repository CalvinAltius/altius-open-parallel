# OpenParallel

**OpenParallel** is a Solidity library similar to OpenZeppelin, but optimized for parallel execution engines. It provides branchless implementations of common operations to minimize or eliminate `JUMP` and `JUMPI` opcodes, enabling predictable execution paths and better static analysis for parallelization.

## 🎯 Philosophy

Traditional Solidity code uses `if/else` statements and conditional logic that introduce branching. While efficient for sequential execution, branches make it difficult to analyze code for parallel execution opportunities.

OpenParallel replaces all conditional logic with **bitwise operations** and **arithmetic masking**, ensuring:
- ✅ No `JUMP`/`JUMPI` opcodes
- ✅ Predictable execution paths
- ✅ Better static analysis for parallel execution
- ✅ Gas-efficient implementations

## 📁 Project Structure

OpenParallel is organized into modular subdirectories, each containing related functionality:

```
altius-open-parallel/
├── contracts/
│   ├── core/           # Foundational operations (Logic, Math, Address)
│   ├── memory/         # Conditional memory operations
│   ├── arithmetic/     # Saturation arithmetic
│   ├── string/         # ASCII/string manipulation
│   ├── lookup/         # Lookup tables (switch/case replacement)
│   ├── bits/           # Advanced bitwise operations
│   └── errors/         # Branchless error handling
├── test/
│   ├── core/           # Tests for core module
│   ├── memory/         # Tests for memory module
│   ├── arithmetic/     # Tests for arithmetic module
│   ├── string/         # Tests for string module
│   ├── lookup/         # Tests for lookup module
│   ├── bits/           # Tests for bits module
│   └── errors/         # Tests for errors module
└── examples/           # Real-world usage examples
```

Each module has its own README with detailed documentation. See module-specific READMEs for detailed function lists and usage examples.

## 📚 Modules

### Core Module (`contracts/core/`)

Foundational branchless operations that form the basis of OpenParallel.

**Libraries:**
- **ParallelLogic** - Core logic operations (select, swap, min, max)
- **ParallelMath** - Mathematical operations (abs, clamp, average, inRange)
- **ParallelAddress** - Address operations (sort, select, compare)

📖 [See Core Module README](./contracts/core/README.md)

**Quick Example:**
```solidity
import "./contracts/core/ParallelLogic.sol";
import "./contracts/core/ParallelAddress.sol";

// Branchless selection
uint256 fee = ParallelLogic.select(isPremium, 100, 50);

// Deterministic address sorting (Uniswap-style)
(address token0, address token1) = ParallelAddress.sortAddresses(tokenA, tokenB);
```

### Memory Module (`contracts/memory/`)

Conditional memory operations without branching.

**Libraries:**
- **ParallelMemory** - Conditional memory stores and updates

📖 [See Memory Module README](./contracts/memory/README.md)

**Quick Example:**
```solidity
import "./contracts/memory/ParallelMemory.sol";

// Conditionally store value (writes to scratch space if false)
ParallelMemory.conditionalMstore(success, location, value);
```

### Arithmetic Module (`contracts/arithmetic/`)

Saturation arithmetic that never reverts.

**Libraries:**
- **ParallelSaturation** - Safe arithmetic with saturation/flooring

📖 [See Arithmetic Module README](./contracts/arithmetic/README.md)

**Quick Example:**
```solidity
import "./contracts/arithmetic/ParallelSaturation.sol";

// Safe addition that never overflows (saturates at MAX)
uint256 sum = ParallelSaturation.addSaturate(a, b);

// Safe subtraction with floor at zero
uint256 diff = ParallelSaturation.subFloor(a, b);
```

### String Module (`contracts/string/`)

Branchless ASCII and string manipulation.

**Libraries:**
- **ParallelString** - Character classification and conversion

📖 [See String Module README](./contracts/string/README.md)

**Quick Example:**
```solidity
import "./contracts/string/ParallelString.sol";

// Branchless case conversion
uint8 lower = ParallelString.toLower('A'); // Returns 'a'

// Hex character to integer
uint8 value = ParallelString.hexCharToUint('F'); // Returns 15
```

### Lookup Module (`contracts/lookup/`)

Lookup tables to replace switch/case statements.

**Libraries:**
- **ParallelLookup** - O(1) memory-based lookups

📖 [See Lookup Module README](./contracts/lookup/README.md)

**Quick Example:**
```solidity
import "./contracts/lookup/ParallelLookup.sol";

// O(1) fee tier lookup (replaces switch/case)
uint256 fee = ParallelLookup.getFeeTier(tier); // Returns [100, 200, 300, 400, 500] for tiers 0-4
```

### Bits Module (`contracts/bits/`)

Advanced branchless bitwise operations.

**Libraries:**
- **ParallelBits** - MSB/LSB finding, population count

📖 [See Bits Module README](./contracts/bits/README.md)

**Quick Example:**
```solidity
import "./contracts/bits/ParallelBits.sol";

// Find most significant bit position
uint256 msbPos = ParallelBits.mostSignificantBit(256); // Returns 8

// Count set bits (Hamming weight)
uint256 count = ParallelBits.popCount(255); // Returns 8
```

### Errors Module (`contracts/errors/`)

Branchless error handling for parallel execution.

**Libraries:**
- **ParallelErrors** - Error codes instead of reverts

📖 [See Errors Module README](./contracts/errors/README.md)

**Quick Example:**
```solidity
import "./contracts/errors/ParallelErrors.sol";

// Return error code instead of reverting
uint256 error = ParallelErrors.requireNoBranch(condition, ERROR_CODE);

// Accumulate multiple errors
totalErrors = ParallelErrors.combineErrors(totalErrors, error);
```

## 🔧 Installation

```bash
npm install
```

## 📖 Usage Examples

### Basic Selection

```solidity
import "./contracts/core/ParallelLogic.sol";

contract Example {
    function setFee(bool isPremium) public pure returns (uint256) {
        // Instead of: return isPremium ? 100 : 50;
        return ParallelLogic.select(isPremium, 100, 50);
    }
}
```

### Sorting Addresses (Uniswap-style)

```solidity
import "./contracts/core/ParallelAddress.sol";

contract Pair {
    function createPair(address tokenA, address tokenB) public {
        // Branchless sorting ensures deterministic pair addresses
        (address token0, address token1) = ParallelAddress.sortAddresses(tokenA, tokenB);
        // ... create pair with sorted tokens
    }
}
```

### Saturation Arithmetic

```solidity
import "./contracts/arithmetic/ParallelSaturation.sol";

contract SafeCounter {
    uint256 public count;
    
    function increment() public {
        // Never reverts, saturates at MAX
        count = ParallelSaturation.incrementSaturate(count);
    }
}
```

### Lookup Tables

```solidity
import "./contracts/lookup/ParallelLookup.sol";

contract FeeCalculator {
    function calculateFee(uint256 tier) public pure returns (uint256) {
        // O(1) lookup instead of switch/case
        return ParallelLookup.getFeeTier(tier);
    }
}
```

### Error Handling Without Reverts

```solidity
import "./contracts/errors/ParallelErrors.sol";

contract Validator {
    function validate(uint256 value, uint256 max) 
        public 
        pure 
        returns (uint256 result, uint256 error) 
    {
        // Clamp value and get flag if it was capped
        (result, error) = ParallelErrors.clampAndFlag(value, max);
        
        // Accumulate errors instead of reverting
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.requireNoBranch(value > 0, 1)
        );
    }
}
```

## 🎓 Real-World Examples

See the [`examples/`](./examples/) directory for comprehensive real-world examples:

1. **UniswapStylePair.sol** - DEX pair contract with branchless address sorting
2. **FeeCalculator.sol** - Tiered fee system using lookup tables
3. **SafeCounter.sol** - Counter with saturation arithmetic
4. **HexParser.sol** - High-performance hex string parser
5. **BatchValidator.sol** - Batch validation with error accumulation

📖 [See Examples README](./examples/README.md) for detailed documentation.

## 🧠 How It Works: The Masking Trick

The core technique used throughout OpenParallel is **bitwise masking**:

```solidity
// Traditional branching:
if (condition) {
    return a;
} else {
    return b;
}

// Branchless version:
assembly {
    let mask := sub(0, condition)  // 0xFF...FF if true, 0x00...00 if false
    result := or(and(a, mask), and(b, not(mask)))
}
```

**Explanation:**
- When `condition = 1`: `mask = 0 - 1 = 0xFF...FF` (all ones)
- When `condition = 0`: `mask = 0 - 0 = 0x00...00` (all zeros)
- `(a & mask)` extracts `a` when mask is all ones, `0` when all zeros
- `(b & ~mask)` extracts `b` when mask is all zeros, `0` when all ones
- OR them together to get the final selection

## 🧪 Testing

### Run All Tests

```bash
npm test
```

### Run Tests for Specific Module

```bash
# Core module
npx hardhat test test/core/

# Arithmetic module
npx hardhat test test/arithmetic/

# All modules
npx hardhat test
```

### Test Coverage

Each module has comprehensive test coverage:
- ✅ Normal cases
- ✅ Edge cases (zero, MAX, boundaries)
- ✅ Error cases
- ✅ Consistency checks

See `test/[module]/` directories for detailed test files.

## 🚀 Gas Efficiency

While optimized for parallel execution, OpenParallel functions are also gas-efficient:

| Operation | Gas Cost | Comparison |
|-----------|----------|------------|
| `select` | ~21 gas | vs ~30-40 gas for ternary with branching |
| `min`/`max` | ~25 gas | Comparable to branching version |
| `abs` | ~15 gas | vs ~25 gas for branching version |
| `sortAddresses` | ~35 gas | vs ~45 gas for branching version |
| `getFeeTier` | ~50 gas | vs ~100+ gas for switch/case with 5+ branches |
| `addSaturate` | ~30 gas | vs ~40 gas for SafeMath with revert |

## 📝 Design Patterns

### Pattern 1: Branchless Selection
```solidity
uint256 result = ParallelLogic.select(condition, a, b);
```

### Pattern 2: Error Accumulation
```solidity
uint256 errors = 0;
errors = ParallelErrors.combineErrors(
    errors,
    ParallelErrors.requireNoBranch(condition, ERROR_CODE)
);
```

### Pattern 3: Saturation Arithmetic
```solidity
uint256 sum = ParallelSaturation.addSaturate(a, b); // Never reverts
```

### Pattern 4: Lookup Tables
```solidity
uint256 fee = ParallelLookup.getFeeTier(tier); // O(1) lookup
```

### Pattern 5: Branchless Character Processing
```solidity
uint8 lower = ParallelString.toLower(char); // No branching
```

## 🏗️ Architecture

### Module Dependencies

```
core/
├── ParallelLogic (no dependencies)
├── ParallelMath (depends on ParallelLogic)
└── ParallelAddress (no dependencies)

memory/
└── ParallelMemory (depends on ParallelLogic)

arithmetic/
└── ParallelSaturation (depends on ParallelLogic)

string/
└── ParallelString (no dependencies)

lookup/
└── ParallelLookup (no dependencies)

bits/
└── ParallelBits (no dependencies)

errors/
└── ParallelErrors (no dependencies)
```

### Import Paths

All imports use relative paths from the `contracts/` directory:

```solidity
// From contracts/core/
import "../core/ParallelLogic.sol";
import "../core/ParallelMath.sol";

// From contracts/arithmetic/
import "../core/ParallelLogic.sol";
import "../arithmetic/ParallelSaturation.sol";
```

## 📚 Documentation

- **Main README**: This file
- **Module READMEs**: `contracts/[module]/README.md`
- **Examples README**: `examples/README.md`
- **Test Files**: `test/[module]/` for usage examples

## 🤝 Contributing

Contributions welcome! Please ensure all new functions:
1. Use Yul assembly to avoid branching
2. Include comprehensive comments explaining the logic
3. Follow the masking technique pattern
4. Are gas-efficient
5. Include test coverage

## 📝 License

MIT License - see [LICENSE](./LICENSE) file for details

## 🔗 References

- Inspired by Uniswap V2's branchless swap implementation
- Based on bitwise manipulation techniques from Hacker's Delight
- Optimized for parallel execution engines and static analysis tools

## 🎯 Use Cases

OpenParallel is ideal for:

- **Parallel Execution Engines**: Code that needs predictable execution paths
- **Static Analysis Tools**: Code that must be analyzable without runtime execution
- **Gas Optimization**: Replacing expensive switch/case with O(1) lookups
- **Deterministic Contracts**: Contracts requiring deterministic behavior (e.g., DEX pairs)
- **Batch Processing**: Operations that process multiple items without early reverts
- **High-Performance Parsing**: String/hex parsing without branching overhead

## 📊 Comparison with Traditional Approaches

| Feature | Traditional | OpenParallel |
|---------|-------------|--------------|
| Conditional Logic | `if/else` (branching) | Bitwise masking (branchless) |
| Switch/Case | Multiple branches | O(1) lookup tables |
| Error Handling | Early revert | Error accumulation |
| Overflow Handling | Revert on overflow | Saturation arithmetic |
| Address Sorting | `if (a > b) swap` | XOR-based branchless swap |
| Character Processing | Multiple `if` checks | Bitwise range checks |

## 🚦 Getting Started

1. **Install dependencies**: `npm install`
2. **Explore modules**: Check `contracts/[module]/README.md`
3. **Review examples**: See `examples/` directory
4. **Run tests**: `npm test`
5. **Start building**: Import the libraries you need!

---

**Built for parallel execution. Optimized for gas. Designed for developers.**
