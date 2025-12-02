// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelErrors
 * @author OpenParallel
 * @notice Branchless error handling for parallel execution engines
 * @dev Instead of reverting, returns error codes to keep control flow linear
 */
library ParallelErrors {
    /**
     * @notice Checks a condition and returns an error code if false
     * @dev Returns 0 if condition is true, errorCode if condition is false
     *      This allows calling functions to accumulate errors:
     *      totalErrors = or(totalErrors, requireNoBranch(...))
     * @param condition Boolean condition to check
     * @param errorCode Error code to return if condition is false
     * @return result 0 if condition is true, errorCode otherwise
     */
    function requireNoBranch(bool condition, uint256 errorCode) 
        internal 
        pure 
        returns (uint256 result) 
    {
        assembly {
            // Convert condition to uint256 (1 if true, 0 if false)
            let cond := condition
            
            // Create mask: all zeros if condition is true, all ones if false
            // We want: if condition is false, return errorCode; if true, return 0
            // mask = 0 - (1 - condition) = condition - 1 (wraps to all ones if condition is 0)
            let mask := sub(0, iszero(cond))
            
            // Select result: 0 if condition is true, errorCode if false
            // (0 & ~mask) | (errorCode & mask) = errorCode if mask is all ones, 0 if all zeros
            result := and(errorCode, mask)
        }
    }

    /**
     * @notice Clamps a value and returns a flag indicating if it was capped
     * @dev Returns (clampedValue, isCapped) where isCapped is 1 if value was clamped, 0 otherwise
     *      Used to detect if data was manipulated without stopping execution
     * @param value Value to clamp
     * @param max Maximum allowed value
     * @return result Clamped value (min(value, max))
     * @return isCapped 1 if value > max (was clamped), 0 otherwise
     */
    function clampAndFlag(uint256 value, uint256 max) 
        internal 
        pure 
        returns (uint256 result, uint256 isCapped) 
    {
        assembly {
            // Check if value > max
            let exceedsMax := gt(value, max)
            
            // Create mask: all ones if exceedsMax, all zeros otherwise
            let mask := sub(0, exceedsMax)
            
            // Clamp: use min(value, max)
            // result = (max & mask) | (value & ~mask)
            result := or(and(max, mask), and(value, not(mask)))
            
            // isCapped: 1 if exceeded max, 0 otherwise
            isCapped := exceedsMax
        }
    }

    /**
     * @notice Clamps a value between min and max, returning flags
     * @dev Returns (clampedValue, wasClamped) where wasClamped indicates if clamping occurred
     * @param value Value to clamp
     * @param minVal Minimum allowed value
     * @param maxVal Maximum allowed value
     * @return result Clamped value
     * @return wasClamped 1 if value was clamped (either too low or too high), 0 otherwise
     */
    function clampAndFlagRange(
        uint256 value,
        uint256 minVal,
        uint256 maxVal
    ) internal pure returns (uint256 result, uint256 wasClamped) {
        assembly {
            // Check if value < minVal
            let belowMin := lt(value, minVal)
            
            // Check if value > maxVal
            let aboveMax := gt(value, maxVal)
            
            // Create masks
            let minMask := sub(0, belowMin)
            let maxMask := sub(0, aboveMax)
            
            // Clamp to minimum if below min
            let minClamped := or(and(minVal, minMask), and(value, not(minMask)))
            
            // Clamp to maximum if above max (applied to minClamped)
            result := or(and(maxVal, maxMask), and(minClamped, not(maxMask)))
            
            // wasClamped: 1 if either condition was true, 0 otherwise
            wasClamped := or(belowMin, aboveMax)
        }
    }

    /**
     * @notice Accumulates multiple error codes using bitwise OR
     * @dev Combines multiple error codes into a single value
     *      Each error code should be a unique bit pattern
     * @param error1 First error code (0 if no error)
     * @param error2 Second error code (0 if no error)
     * @return combined Combined error code
     */
    function combineErrors(uint256 error1, uint256 error2) 
        internal 
        pure 
        returns (uint256 combined) 
    {
        assembly {
            // Combine errors using bitwise OR
            // If either error is non-zero, the result will be non-zero
            combined := or(error1, error2)
        }
    }

    /**
     * @notice Checks if any error occurred
     * @dev Returns 1 if errorCode is non-zero, 0 otherwise
     * @param errorCode Error code to check
     * @return result 1 if error occurred, 0 otherwise
     */
    function hasError(uint256 errorCode) internal pure returns (uint256 result) {
        assembly {
            // Check if errorCode is non-zero
            result := iszero(iszero(errorCode))
        }
    }

    /**
     * @notice Validates a value is within range and returns error if not
     * @dev Returns 0 if value is in range [min, max], errorCode otherwise
     * @param value Value to validate
     * @param minVal Minimum allowed value
     * @param maxVal Maximum allowed value
     * @param errorCode Error code to return if validation fails
     * @return result 0 if valid, errorCode if invalid
     */
    function validateRange(
        uint256 value,
        uint256 minVal,
        uint256 maxVal,
        uint256 errorCode
    ) internal pure returns (uint256 result) {
        assembly {
            // Check if value < minVal
            let belowMin := lt(value, minVal)
            
            // Check if value > maxVal
            let aboveMax := gt(value, maxVal)
            
            // Value is invalid if either condition is true
            let isInvalid := or(belowMin, aboveMax)
            
            // Create mask: all ones if invalid, all zeros if valid
            let mask := sub(0, isInvalid)
            
            // Return errorCode if invalid, 0 if valid
            result := and(errorCode, mask)
        }
    }

    /**
     * @notice Validates two values are equal and returns error if not
     * @dev Returns 0 if a == b, errorCode otherwise
     * @param a First value
     * @param b Second value
     * @param errorCode Error code to return if values don't match
     * @return result 0 if equal, errorCode if not equal
     */
    function validateEqual(
        uint256 a,
        uint256 b,
        uint256 errorCode
    ) internal pure returns (uint256 result) {
        assembly {
            // Check if a != b
            let notEqual := iszero(eq(a, b))
            
            // Create mask: all ones if not equal, all zeros if equal
            let mask := sub(0, notEqual)
            
            // Return errorCode if not equal, 0 if equal
            result := and(errorCode, mask)
        }
    }
}

