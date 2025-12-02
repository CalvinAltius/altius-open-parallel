# Lookup Module

The **Lookup** module provides branchless lookup table operations to replace switch/case statements. These functions use memory-based lookups for O(1) constant-time access without any branching.

## Library

### ParallelLookup

Branchless lookup table operations.

**Functions:**
- `getCoefficient(uint256 input)` - Gets coefficient from predefined table
- `lookup(uint256 tablePtr, uint256 index, uint256 tableSize)` - Generic memory-based lookup
- `getFeeTier(uint256 tierCode)` - Gets fee tier from lookup table
- `getPowerOfTwo(uint256 index)` - Gets 2^index using bit shifting
- `nestedLookup(...)` - Two-level nested lookup for complex tables

## How It Works

### Replacing Switch/Case

Instead of branching:
```solidity
// Branching version (BAD for parallel execution):
if (input == 0) return 10;
else if (input == 1) return 20;
else if (input == 2) return 30;
// ...
```

We use lookup tables:
```solidity
// Branchless version (GOOD for parallel execution):
return ParallelLookup.getCoefficient(input);
// O(1) lookup using: mload(add(tablePtr, mul(index, 32)))
```

**Strategy:**
1. Store lookup values sequentially in memory
2. Calculate address: `tablePtr + (index * 32)`
3. Load value: `mload(address)`
4. O(1) access, no branching

### Memory Layout

Lookup tables are stored in memory as:
```
tablePtr:     [value0]  (32 bytes)
tablePtr+32:  [value1]  (32 bytes)
tablePtr+64:  [value2]  (32 bytes)
...
```

Access: `mload(add(tablePtr, mul(index, 32)))`

## Usage

```solidity
import "../lookup/ParallelLookup.sol";

// Predefined coefficient lookup (0-4 → [10, 20, 30, 40, 50])
uint256 coeff = ParallelLookup.getCoefficient(2); // Returns 30

// Fee tier lookup (0-4 → [100, 200, 300, 400, 500] basis points)
uint256 fee = ParallelLookup.getFeeTier(1); // Returns 200

// Power of two lookup
uint256 power = ParallelLookup.getPowerOfTwo(8); // Returns 256

// Generic lookup from custom table
uint256 tablePtr = 0x100;
uint256 value = ParallelLookup.lookup(tablePtr, index, tableSize);
```

## Example: Fee Calculator

```solidity
contract FeeCalculator {
    function calculateFee(uint256 tier) public pure returns (uint256) {
        // O(1) lookup instead of switch/case
        return ParallelLookup.getFeeTier(tier);
    }
}
```

## Example: Custom Lookup Table

```solidity
contract CustomLookup {
    function setupTable() internal pure returns (uint256 tablePtr) {
        assembly {
            tablePtr := 0x100
            mstore(tablePtr, 100)        // index 0
            mstore(add(tablePtr, 32), 200)  // index 1
            mstore(add(tablePtr, 64), 300)  // index 2
        }
    }
    
    function getValue(uint256 index) public pure returns (uint256) {
        uint256 tablePtr = setupTable();
        return ParallelLookup.lookup(tablePtr, index, 3);
    }
}
```

## Dependencies

- **ParallelLookup** - No dependencies (standalone)

## Use Cases

- **Fee Tiers**: Mapping tier codes to fee percentages
- **Coefficients**: Lookup tables for calculations
- **Power Tables**: Precomputed power values
- **Configuration**: Mapping codes to configuration values
- **Parallel Processing**: Constant-time lookups for parallel analysis

## Gas Efficiency

- O(1) lookup: `mload(add(tablePtr, mul(index, 32)))`
- Much cheaper than switch/case with many branches
- Predictable gas cost regardless of index
- Memory access is fast

## Bounds Checking

All lookup functions include bounds checking:
- If index is out of range, returns 0
- No reverts, maintains linear execution
- Safe for parallel execution analysis

