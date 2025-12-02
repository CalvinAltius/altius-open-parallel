# Arithmetic Module

The **Arithmetic** module provides saturation arithmetic operations that never revert. Instead of throwing errors on overflow/underflow, these functions saturate at maximum or floor at zero, allowing transactions to complete with linear execution paths.

## Library

### ParallelSaturation

Saturation arithmetic operations that never revert.

**Functions:**
- `addSaturate(uint256 a, uint256 b)` - Addition with saturation at MAX
- `subFloor(uint256 a, uint256 b)` - Subtraction with floor at zero
- `mulSaturate(uint256 a, uint256 b)` - Multiplication with saturation
- `incrementSaturate(uint256 value)` - Increment with saturation
- `decrementFloor(uint256 value)` - Decrement with floor at zero

## Saturation Arithmetic

### Why Saturation Instead of Reverts?

Traditional SafeMath reverts on overflow:
```solidity
// Branching version (BAD for parallel execution):
if (a + b < a) revert(); // Overflow check
return a + b;
```

Saturation arithmetic never reverts:
```solidity
// Branchless version (GOOD for parallel execution):
return ParallelSaturation.addSaturate(a, b);
// Returns MAX if overflow, otherwise returns a + b
```

**Benefits:**
- ✅ No `REVERT` opcodes (which are branches)
- ✅ Linear execution paths
- ✅ Better for parallel execution analysis
- ✅ Predictable gas costs

### Behavior

- **Addition**: `a + b` → Returns `MAX` if overflow
- **Subtraction**: `a - b` → Returns `0` if underflow
- **Multiplication**: `a * b` → Returns `MAX` if overflow
- **Increment**: `value + 1` → Returns `MAX` if already at MAX
- **Decrement**: `value - 1` → Returns `0` if already at 0

## Usage

```solidity
import "../arithmetic/ParallelSaturation.sol";

// Safe addition that never reverts
uint256 sum = ParallelSaturation.addSaturate(a, b);

// Safe subtraction with floor at zero
uint256 diff = ParallelSaturation.subFloor(a, b);

// Safe multiplication
uint256 product = ParallelSaturation.mulSaturate(a, b);

// Safe increment/decrement
uint256 incremented = ParallelSaturation.incrementSaturate(value);
uint256 decremented = ParallelSaturation.decrementFloor(value);
```

## Example: Safe Counter

```solidity
contract SafeCounter {
    using ParallelSaturation for uint256;
    
    uint256 public count;
    
    function increment() public {
        // Never reverts, saturates at MAX
        count = ParallelSaturation.incrementSaturate(count);
    }
    
    function add(uint256 amount) public {
        // Safe addition
        count = ParallelSaturation.addSaturate(count, amount);
    }
}
```

## Dependencies

- **ParallelSaturation** - Depends on `ParallelLogic` for masking operations

## Use Cases

- **Counters**: Counters that shouldn't revert on overflow
- **Accumulators**: Accumulating values with saturation
- **Parallel Processing**: Operations that must complete without reverting
- **Gas Estimation**: Predictable gas costs without revert paths

## Gas Efficiency

- Saturation operations are comparable to standard arithmetic
- No additional gas cost for overflow checks (they're branchless)
- Slightly more expensive than unchecked arithmetic, but safer

