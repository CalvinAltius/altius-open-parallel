// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../contracts/errors/ParallelErrors.sol";
import "../contracts/core/ParallelMath.sol";
import "../contracts/core/ParallelLogic.sol";
import "../contracts/memory/ParallelMemory.sol";
import "../contracts/arithmetic/ParallelSaturation.sol";

/**
 * @title BatchValidator
 * @notice Example: Batch validation with branchless error accumulation
 * @dev Demonstrates error handling, memory operations, and batch processing
 * 
 * This example shows how to validate multiple items without reverting,
 * accumulating errors and processing all items in a single transaction.
 * This is ideal for parallel execution where you want to process everything
 * and report all errors at once.
 */
contract BatchValidator {
    using ParallelErrors for uint256;
    using ParallelMath for uint256;
    using ParallelSaturation for uint256;

    // Error codes (powers of 2 for bitwise combination)
    uint256 constant ERROR_INVALID_VALUE = 1;
    uint256 constant ERROR_OUT_OF_RANGE = 2;
    uint256 constant ERROR_ZERO_VALUE = 4;
    uint256 constant ERROR_TOO_LARGE = 8;

    struct ValidationResult {
        uint256 totalErrors;
        uint256 validCount;
        uint256 invalidCount;
        uint256[] errorFlags; // One flag per item
    }

    /**
     * @notice Validates an array of values
     * @dev Processes all values and accumulates errors without reverting
     * @param values Array of values to validate
     * @param minValue Minimum allowed value
     * @param maxValue Maximum allowed value
     * @return result Validation result with error information
     */
    function validateBatch(
        uint256[] memory values,
        uint256 minValue,
        uint256 maxValue
    ) external pure returns (ValidationResult memory result) {
        uint256 length = values.length;
        result.errorFlags = new uint256[](length);
        result.totalErrors = 0;
        result.validCount = 0;
        result.invalidCount = 0;

        // Process each value branchlessly
        for (uint256 i = 0; i < length; i++) {
            uint256 value = values[i];
            uint256 itemErrors = 0;

            // Check if zero
            itemErrors = ParallelErrors.combineErrors(
                itemErrors,
                ParallelErrors.requireNoBranch(value == 0, ERROR_ZERO_VALUE)
            );

            // Check if in range
            uint256 inRange = ParallelMath.inRange(value, minValue, maxValue);
            itemErrors = ParallelErrors.combineErrors(
                itemErrors,
                ParallelErrors.requireNoBranch(inRange == 0, ERROR_OUT_OF_RANGE)
            );

            // Check if too large (example: prevent overflow in calculations)
            uint256 maxSafe = type(uint256).max / 2;
            itemErrors = ParallelErrors.combineErrors(
                itemErrors,
                ParallelErrors.validateRange(value, 1, maxSafe, ERROR_TOO_LARGE)
            );

            // Store error flags for this item
            result.errorFlags[i] = itemErrors;

            // Accumulate total errors
            result.totalErrors = ParallelErrors.combineErrors(result.totalErrors, itemErrors);

            // Update counts (branchless)
            uint256 isValid = ParallelErrors.hasError(itemErrors);
            result.validCount = ParallelSaturation.addSaturate(
                result.validCount,
                1 - isValid
            );
            result.invalidCount = ParallelSaturation.addSaturate(
                result.invalidCount,
                isValid
            );
        }
    }

    /**
     * @notice Validates and clamps values in batch
     * @dev Clamps invalid values and reports which ones were clamped
     */
    function validateAndClampBatch(
        uint256[] memory values,
        uint256 minValue,
        uint256 maxValue
    ) external pure returns (
        uint256[] memory clampedValues,
        uint256[] memory wasClamped,
        uint256 totalClamped
    ) {
        uint256 length = values.length;
        clampedValues = new uint256[](length);
        wasClamped = new uint256[](length);
        totalClamped = 0;

        for (uint256 i = 0; i < length; i++) {
            uint256 value = values[i];
            
            // Clamp value and get flag
            (uint256 clamped, uint256 clampedFlag) = ParallelErrors.clampAndFlagRange(
                value,
                minValue,
                maxValue
            );

            clampedValues[i] = clamped;
            wasClamped[i] = clampedFlag;
            totalClamped = ParallelSaturation.addSaturate(totalClamped, clampedFlag);
        }
    }

    /**
     * @notice Validates multiple conditions for a single value
     * @dev Demonstrates combining multiple error checks
     */
    function validateMultipleConditions(
        uint256 value,
        uint256 minValue,
        uint256 maxValue,
        uint256 mustBeEven,
        uint256 mustBePowerOfTwo
    ) external pure returns (uint256 errors) {
        errors = 0;

        // Check range
        uint256 inRange = ParallelMath.inRange(value, minValue, maxValue);
        errors = ParallelErrors.combineErrors(
            errors,
            ParallelErrors.requireNoBranch(inRange == 0, ERROR_OUT_OF_RANGE)
        );

        // Check if even (when required)
        if (mustBeEven == 1) {
            uint256 isEven = value % 2;
            errors = ParallelErrors.combineErrors(
                errors,
                ParallelErrors.requireNoBranch(isEven != 0, ERROR_INVALID_VALUE)
            );
        }

        // Check if power of two (when required)
        if (mustBePowerOfTwo == 1) {
            // A number is a power of 2 if (value & (value - 1)) == 0 and value != 0
            uint256 isPowerOfTwo = ParallelLogic.select(
                value > 0 && (value & (value - 1)) == 0,
                1,
                0
            );
            errors = ParallelErrors.combineErrors(
                errors,
                ParallelErrors.requireNoBranch(isPowerOfTwo == 0, ERROR_INVALID_VALUE)
            );
        }
    }

    /**
     * @notice Gets error description from error code
     * @dev Decodes error flags to human-readable information
     */
    function getErrorDescription(uint256 errorCode) 
        external 
        pure 
        returns (
            uint256 hasInvalidValue,
            uint256 hasOutOfRange,
            uint256 hasZeroValue,
            uint256 hasTooLarge,
            uint256 errorCount
        ) 
    {
        hasInvalidValue = (errorCode & ERROR_INVALID_VALUE) != 0 ? 1 : 0;
        hasOutOfRange = (errorCode & ERROR_OUT_OF_RANGE) != 0 ? 1 : 0;
        hasZeroValue = (errorCode & ERROR_ZERO_VALUE) != 0 ? 1 : 0;
        hasTooLarge = (errorCode & ERROR_TOO_LARGE) != 0 ? 1 : 0;
        
        // Count errors using popCount (would need ParallelBits)
        errorCount = 0;
        if (hasInvalidValue == 1) errorCount++;
        if (hasOutOfRange == 1) errorCount++;
        if (hasZeroValue == 1) errorCount++;
        if (hasTooLarge == 1) errorCount++;
    }
}

