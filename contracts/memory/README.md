# Memory Module

The **Memory** module provides branchless memory operations for conditional writes. These functions ensure constant opcode sequences regardless of conditions, making them ideal for parallel execution engines.

## Library

### ParallelMemory

Branchless memory operations for conditional writes.

**Functions:**
- `conditionalMstore(bool condition, uint256 location, uint256 value)` - Conditional memory store
- `conditionalMstoreUpdate(bool condition, uint256 location, uint256 newValue)` - Idempotent conditional update
- `conditionalMstoreArray(bool condition, uint256 results, uint256 index, uint256 value)` - Conditional array write
- `conditionalMemcpy(bool condition, uint256 dest, uint256 source, uint256 length)` - Conditional memory copy

## How It Works

### The "Silent Write" Pattern

Instead of using `if` statements to conditionally write to memory:

```solidity
// Branching version (BAD for parallel execution):
if (success) {
    results[i] = value;
}
```

We use the **silent write** pattern:

```solidity
// Branchless version (GOOD for parallel execution):
ParallelMemory.conditionalMstore(success, resultsPtr + i * 32, value);
```

**Strategy:**
- If condition is true: write to the target location
- If condition is false: write to a safe "scratch space" (0x60)
- This ensures the opcode sequence is constant regardless of condition

### Idempotent Updates

`conditionalMstoreUpdate` reads the current value first, then:
- If condition is true: writes the new value
- If condition is false: writes the original value back (no change)

This maintains constant execution paths while preserving memory state.

## Usage

```solidity
import "../memory/ParallelMemory.sol";

// Conditionally store a value
ParallelMemory.conditionalMstore(shouldStore, location, value);

// Conditionally update memory (idempotent)
ParallelMemory.conditionalMstoreUpdate(shouldUpdate, location, newValue);

// Conditionally write to array
uint256 resultsPtr = 0x100;
ParallelMemory.conditionalMstoreArray(success, resultsPtr, index, value);
```

## Dependencies

- **ParallelMemory** - Depends on `ParallelLogic` for masking operations

## Use Cases

- **Batch Processing**: Conditionally storing results from multiple operations
- **Error Handling**: Writing error codes without branching
- **State Updates**: Conditionally updating contract state
- **Parallel Execution**: Maintaining constant execution paths for analysis

## Gas Considerations

- Conditional writes are slightly more expensive than direct writes
- The benefit is predictable execution paths for parallel analysis
- Scratch space writes are safe and don't interfere with normal operations

