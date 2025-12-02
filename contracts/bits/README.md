# Bits Module

The **Bits** module provides advanced branchless bitwise operations using constant-time algorithms. These functions implement sophisticated bit manipulation techniques without any loops or branches.

## Library

### ParallelBits

Advanced branchless bitwise operations.

**Functions:**
- `mostSignificantBit(uint256 x)` - Finds MSB position (0-255) using binary search
- `popCount(uint256 x)` - Counts set bits (Hamming weight) using parallel bit summing
- `leastSignificantBit(uint256 x)` - Finds LSB position (0-255) using bit isolation

## How It Works

### Most Significant Bit (MSB)

Finds the position of the highest set bit without branching:

**Algorithm:**
1. Isolate MSB by filling all bits to the right: `x = x | (x >> 1) | (x >> 2) | ...`
2. Extract just the MSB: `msb = x & ~(x >> 1)`
3. Use binary search to find position (unrolled, branchless)

**Time Complexity:** O(1) - constant time, no loops

### Population Count (PopCount)

Counts the number of set bits using the **Hamming Weight** algorithm:

**Algorithm:**
1. Count bits in pairs: `x = (x & 0x5555...) + ((x >> 1) & 0x5555...)`
2. Count bits in groups of 2: `x = (x & 0x3333...) + ((x >> 2) & 0x3333...)`
3. Continue with groups of 4, 8, 16, 32, 64, 128
4. Final result is the total count

**Time Complexity:** O(1) - constant time, parallel bit summing

### Least Significant Bit (LSB)

Finds the position of the lowest set bit:

**Algorithm:**
1. Isolate LSB: `lsb = x & -x` (two's complement trick)
2. Use binary search to find position (unrolled, branchless)

**Time Complexity:** O(1) - constant time

## Usage

```solidity
import "../bits/ParallelBits.sol";

// Find MSB position
uint256 msbPos = ParallelBits.mostSignificantBit(256); // Returns 8 (2^8 = 256)

// Count set bits
uint256 count = ParallelBits.popCount(255); // Returns 8 (0b11111111)

// Find LSB position
uint256 lsbPos = ParallelBits.leastSignificantBit(4); // Returns 2 (2^2 = 4)
```

## Example: Bit Manipulation

```solidity
contract BitUtils {
    using ParallelBits for uint256;
    
    function getBitCount(uint256 value) public pure returns (uint256) {
        return ParallelBits.popCount(value);
    }
    
    function getHighestBit(uint256 value) public pure returns (uint256) {
        return ParallelBits.mostSignificantBit(value);
    }
    
    function getLowestBit(uint256 value) public pure returns (uint256) {
        return ParallelBits.leastSignificantBit(value);
    }
}
```

## Dependencies

- **ParallelBits** - No dependencies (standalone)

## Use Cases

- **Bit Manipulation**: Advanced bit operations without loops
- **Logarithm Approximation**: Using MSB position as log2 approximation
- **Bit Counting**: Counting set bits for various algorithms
- **Flag Processing**: Processing bit flags efficiently
- **Parallel Processing**: Constant-time operations for parallel analysis

## Algorithms

### Hamming Weight (PopCount)

The parallel bit summing algorithm:
```
Step 1: Count pairs      → x = (x & 0x5555...) + ((x >> 1) & 0x5555...)
Step 2: Count groups of 2 → x = (x & 0x3333...) + ((x >> 2) & 0x3333...)
Step 3: Count groups of 4 → x = (x & 0x0F0F...) + ((x >> 4) & 0x0F0F...)
...
Final: Result is in lowest 8 bits
```

### Binary Search (MSB/LSB)

Unrolled binary search using masks:
```
Check if bits 255-128 are set → adjust position
Check if bits 127-64 are set → adjust position
Check if bits 63-32 are set → adjust position
...
Final: Position found without branching
```

## Gas Efficiency

- **PopCount**: ~150-200 gas (constant, no loops)
- **MSB**: ~200-250 gas (unrolled binary search)
- **LSB**: ~200-250 gas (unrolled binary search)
- Much more efficient than loop-based implementations

## Edge Cases

- **Zero Input**: MSB returns 0, LSB returns 256, PopCount returns 0
- **MAX Value**: MSB returns 255, LSB returns 0, PopCount returns 256
- All edge cases handled branchlessly

