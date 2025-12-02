// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../core/ParallelLogic.sol";

/**
 * @title ParallelSaturation
 * @author OpenParallel
 * @notice Saturation arithmetic operations that never revert
 * @dev All operations use saturation logic instead of reverting on overflow/underflow
 */
library ParallelSaturation {
    /**
     * @notice Adds two numbers with saturation (never reverts)
     * @dev Returns a + b. If overflow occurs, returns type(uint256).max
     *      Strategy: res = a + b. overflow = lt(res, a). Return select(overflow, MAX, res)
     * @param a First number
     * @param b Second number
     * @return result Sum of a and b, or MAX if overflow
     */
    function addSaturate(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Perform addition
            let sum := add(a, b)
            
            // Check for overflow: if sum < a, then overflow occurred
            // This works because if a + b overflows, the result wraps around and becomes < a
            let overflow := lt(sum, a)
            
            // Create mask: all ones if overflow, all zeros otherwise
            let mask := sub(0, overflow)
            
            // Select result: MAX if overflow, sum otherwise
            // MAX = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
            let maxValue := not(0)
            result := or(and(maxValue, mask), and(sum, not(mask)))
        }
    }

    /**
     * @notice Subtracts two numbers with floor at zero (never reverts)
     * @dev Returns a - b. If underflow occurs (b > a), returns 0
     *      Strategy: condition = gt(b, a). Return mul(sub(a, b), iszero(condition))
     * @param a First number (minuend)
     * @param b Second number (subtrahend)
     * @return result Difference of a and b, or 0 if underflow
     */
    function subFloor(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Check if b > a (underflow condition)
            let underflow := gt(b, a)
            
            // Perform subtraction (may underflow, but we'll handle it)
            let diff := sub(a, b)
            
            // Create mask: all ones if underflow, all zeros otherwise
            let mask := sub(0, underflow)
            
            // Select result: 0 if underflow, diff otherwise
            // This is: (0 & mask) | (diff & ~mask)
            result := and(diff, not(mask))
        }
    }

    /**
     * @notice Multiplies two numbers with saturation (never reverts)
     * @dev Returns a * b. If overflow occurs, returns type(uint256).max
     *      Strategy: Check if b > 0 and a > MAX / b without if statements
     * @param a First number
     * @param b Second number
     * @return result Product of a and b, or MAX if overflow
     */
    function mulSaturate(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Handle zero case: if a or b is 0, result is 0
            let aIsZero := iszero(a)
            let bIsZero := iszero(b)
            let eitherZero := or(aIsZero, bIsZero)
            
            // If either is zero, result is 0
            let zeroMask := sub(0, eitherZero)
            let zeroResult := and(0, zeroMask)
            
            // For non-zero case, check for overflow
            // Overflow occurs if: a > 0 and b > 0 and a > MAX / b
            // We can check this by: a > (MAX / b) when b > 0
            
            // Calculate MAX / b (this will be large if b is small, small if b is large)
            // We need to handle division by zero, but we already checked bIsZero
            let maxValue := not(0)
            
            // Calculate maxDivB = MAX / b (only valid if b > 0)
            // If b is 0, this would revert, but we handle zero case separately
            let maxDivB := div(maxValue, b)
            
            // Check if a > maxDivB (overflow condition)
            let overflow := and(gt(a, maxDivB), not(eitherZero))
            
            // Create mask: all ones if overflow, all zeros otherwise
            let overflowMask := sub(0, overflow)
            
            // Perform multiplication
            let product := mul(a, b)
            
            // Select result:
            // - If either is zero: 0
            // - If overflow: MAX
            // - Otherwise: product
            let nonZeroMask := not(zeroMask)
            let productResult := and(product, and(nonZeroMask, not(overflowMask)))
            let maxResult := and(maxValue, and(nonZeroMask, overflowMask))
            
            result := or(or(zeroResult, productResult), maxResult)
        }
    }

    /**
     * @notice Increments a value with saturation
     * @dev Returns value + 1, or MAX if already at MAX
     * @param value Value to increment
     * @return result Incremented value or MAX
     */
    function incrementSaturate(uint256 value) internal pure returns (uint256 result) {
        assembly {
            let maxValue := not(0)
            let isMax := eq(value, maxValue)
            
            // Create mask: all ones if already at max, all zeros otherwise
            let mask := sub(0, isMax)
            
            // If at max, return max; otherwise return value + 1
            let incremented := add(value, 1)
            result := or(and(maxValue, mask), and(incremented, not(mask)))
        }
    }

    /**
     * @notice Decrements a value with floor at zero
     * @dev Returns value - 1, or 0 if already at 0
     * @param value Value to decrement
     * @return result Decremented value or 0
     */
    function decrementFloor(uint256 value) internal pure returns (uint256 result) {
        assembly {
            let isZero := iszero(value)
            
            // Create mask: all ones if zero, all zeros otherwise
            let mask := sub(0, isZero)
            
            // If zero, return 0; otherwise return value - 1
            let decremented := sub(value, 1)
            result := and(decremented, not(mask))
        }
    }
}

