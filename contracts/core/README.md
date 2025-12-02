# Core Module

The **Core** module contains the foundational branchless operations that form the basis of OpenParallel. These libraries provide essential logic, math, and address operations without any branching.

## Libraries

### ParallelLogic

Core branchless logic operations using Yul assembly.

**Functions:**
- `select(bool condition, uint256 a, uint256 b)` - Conditional value selection
- `conditionalSwap(bool condition, uint256 a, uint256 b)` - Conditional swapping using XOR
- `min(uint256 a, uint256 b)` - Minimum value without branching
- `max(uint256 a, uint256 b)` - Maximum value without branching

**Usage:**
```solidity
import "../core/ParallelLogic.sol";

uint256 result = ParallelLogic.select(isPremium, 100, 50);
(uint256 a, uint256 b) = ParallelLogic.conditionalSwap(shouldSwap, a, b);
uint256 smaller = ParallelLogic.min(a, b);
```

### ParallelMath

Branchless mathematical operations.

**Functions:**
- `abs(int256 n)` - Absolute value using sign bit manipulation
- `clamp(uint256 value, uint256 lower, uint256 upper)` - Value clamping
- `average(uint256 a, uint256 b)` - Safe average calculation
- `inRange(uint256 value, uint256 lower, uint256 upper)` - Range checking

**Usage:**
```solidity
import "../core/ParallelMath.sol";

uint256 absolute = ParallelMath.abs(-100);
uint256 clamped = ParallelMath.clamp(value, 0, maxSupply);
uint256 avg = ParallelMath.average(a, b);
```

### ParallelAddress

Branchless address operations, optimized for Uniswap-style pair creation.

**Functions:**
- `sortAddresses(address a, address b)` - Sorts addresses numerically
- `selectAddress(bool condition, address a, address b)` - Conditional address selection
- `areEqual(address a, address b)` - Equality check without `==`
- `isLessThan(address a, address b)` - Comparison without branching
- `isGreaterThan(address a, address b)` - Comparison without branching

**Usage:**
```solidity
import "../core/ParallelAddress.sol";

(address token0, address token1) = ParallelAddress.sortAddresses(tokenA, tokenB);
address selected = ParallelAddress.selectAddress(condition, addrA, addrB);
```

## Dependencies

- **ParallelLogic** - No dependencies (foundational)
- **ParallelMath** - Depends on `ParallelLogic` for `clamp()`
- **ParallelAddress** - No dependencies

## Design Philosophy

All functions in the Core module use the **masking technique**:
- Convert condition to mask: `mask = 0 - condition`
- If condition is true: mask = 0xFF...FF (all ones)
- If condition is false: mask = 0x00...00 (all zeros)
- Use bitwise operations to select values: `(a & mask) | (b & ~mask)`

This ensures:
- ✅ No `JUMP`/`JUMPI` opcodes
- ✅ Predictable execution paths
- ✅ Better static analysis for parallel execution

