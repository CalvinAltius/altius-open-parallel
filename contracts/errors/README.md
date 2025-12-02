# Errors Module

The **Errors** module provides branchless error handling for parallel execution engines. Instead of reverting (which stops execution), these functions return error codes, allowing control flow to remain linear and predictable.

## Library

### ParallelErrors

Branchless error handling operations.

**Functions:**
- `requireNoBranch(bool condition, uint256 errorCode)` - Returns error code instead of reverting
- `clampAndFlag(uint256 value, uint256 max)` - Clamps value and returns flag if capped
- `clampAndFlagRange(uint256 value, uint256 minVal, uint256 maxVal)` - Clamps with range flags
- `combineErrors(uint256 error1, uint256 error2)` - Combines multiple error codes
- `hasError(uint256 errorCode)` - Checks if error occurred
- `validateRange(...)` - Validates value is in range, returns error code
- `validateEqual(...)` - Validates equality, returns error code

## How It Works

### The "Branchless Revert" Pattern

Instead of reverting:
```solidity
// Branching version (BAD for parallel execution):
if (!condition) {
    revert("Error");
}
```

We return error codes:
```solidity
// Branchless version (GOOD for parallel execution):
uint256 error = ParallelErrors.requireNoBranch(condition, ERROR_CODE);
// Returns 0 if condition is true, ERROR_CODE if false
```

**Benefits:**
- ✅ No `REVERT` opcodes (which are branches)
- ✅ Linear execution paths
- ✅ Can accumulate multiple errors
- ✅ Better for parallel execution analysis

### Error Accumulation

Errors can be accumulated using bitwise OR:
```solidity
uint256 totalErrors = 0;
totalErrors = ParallelErrors.combineErrors(
    totalErrors,
    ParallelErrors.requireNoBranch(condition1, ERROR_1)
);
totalErrors = ParallelErrors.combineErrors(
    totalErrors,
    ParallelErrors.requireNoBranch(condition2, ERROR_2)
);
// Check if any errors occurred
if (ParallelErrors.hasError(totalErrors) != 0) {
    // Handle errors
}
```

## Usage

```solidity
import "../errors/ParallelErrors.sol";

// Check condition and return error code
uint256 error = ParallelErrors.requireNoBranch(isValid, 1);
// Returns 0 if isValid is true, 1 if false

// Clamp and get flag
(uint256 result, uint256 wasCapped) = ParallelErrors.clampAndFlag(value, max);
// result is clamped value, wasCapped is 1 if value was capped

// Validate range
uint256 error = ParallelErrors.validateRange(value, min, max, ERROR_CODE);
// Returns 0 if in range, ERROR_CODE if out of range

// Combine errors
uint256 combined = ParallelErrors.combineErrors(error1, error2);
// Bitwise OR of error codes
```

## Example: Validator Contract

```solidity
contract Validator {
    using ParallelErrors for uint256;
    
    uint256 constant ERROR_INVALID_RANGE = 1;
    uint256 constant ERROR_INVALID_VALUE = 2;
    uint256 constant ERROR_MISMATCH = 4;
    
    function validate(uint256 value, uint256 max) 
        public 
        pure 
        returns (uint256 result, uint256 errors) 
    {
        // Clamp value and check if it was capped
        (result, uint256 wasCapped) = ParallelErrors.clampAndFlag(value, max);
        errors = ParallelErrors.combineErrors(0, wasCapped * ERROR_INVALID_RANGE);
        
        // Validate value is not zero
        errors = ParallelErrors.combineErrors(
            errors,
            ParallelErrors.requireNoBranch(value > 0, ERROR_INVALID_VALUE)
        );
        
        // Return result and accumulated errors
        return (result, errors);
    }
}
```

## Example: Batch Validation

```solidity
contract BatchValidator {
    function validateBatch(uint256[] memory values, uint256 max) 
        public 
        pure 
        returns (uint256 totalErrors) 
    {
        totalErrors = 0;
        for (uint256 i = 0; i < values.length; i++) {
            uint256 error = ParallelErrors.validateRange(
                values[i], 
                0, 
                max, 
                1 << i  // Unique error code per index
            );
            totalErrors = ParallelErrors.combineErrors(totalErrors, error);
        }
        return totalErrors;
    }
}
```

## Dependencies

- **ParallelErrors** - No dependencies (standalone)

## Use Cases

- **Input Validation**: Validate inputs without reverting
- **Batch Processing**: Accumulate errors from multiple operations
- **Parallel Execution**: Maintain linear execution paths
- **Error Reporting**: Return detailed error information
- **Gas Estimation**: Predictable gas costs without revert paths

## Error Code Design

**Recommendation:** Use powers of 2 for error codes:
- `ERROR_1 = 1` (bit 0)
- `ERROR_2 = 2` (bit 1)
- `ERROR_3 = 4` (bit 2)
- `ERROR_4 = 8` (bit 3)
- etc.

This allows:
- Multiple errors to be combined: `ERROR_1 | ERROR_2 = 3`
- Individual errors to be checked: `(errors & ERROR_1) != 0`
- Total error count: `popCount(errors)`

## Gas Efficiency

- Error checking is extremely cheap (bitwise operations)
- No revert overhead
- Can accumulate many errors efficiently
- Predictable gas costs

## When to Use

**Use ParallelErrors when:**
- ✅ You need linear execution paths
- ✅ You want to accumulate multiple errors
- ✅ You're building for parallel execution
- ✅ You need predictable gas costs

**Don't use ParallelErrors when:**
- ❌ You need to stop execution immediately
- ❌ Security requires reverting
- ❌ You want standard Solidity error handling

