// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../core/ParallelLogic.sol";

/**
 * @title ParallelMath
 * @author OpenParallel
 * @notice Branchless mathematical operations using Yul assembly
 * @dev All functions eliminate branching for better parallel execution analysis
 */
library ParallelMath {
    /**
     * @notice Returns the absolute value of a signed integer without branching
     * @dev Uses the sign bit technique:
     *      - Extract sign bit: sign = n >> 255 (all ones if negative, all zeros if positive)
     *      - Formula: (n + sign) ^ sign
     *      - If negative: (n + 0xFF...FF) ^ 0xFF...FF = -n (two's complement negation)
     *      - If positive: (n + 0) ^ 0 = n
     * @param n The signed integer
     * @return result The absolute value of n
     */
    function abs(int256 n) internal pure returns (uint256 result) {
        assembly {
            // Extract the sign bit: shift right by 255 bits
            // If n is negative, sign = 0xFF...FF (all ones)
            // If n is positive, sign = 0x00...00 (all zeros)
            let sign := sar(255, n)
            
            // Branchless absolute value calculation:
            // If negative: (n + 0xFF...FF) ^ 0xFF...FF = -n
            // If positive: (n + 0) ^ 0 = n
            let absValue := xor(add(n, sign), sign)
            
            // Convert to uint256 (safe because abs is always positive)
            result := absValue
        }
    }

    /**
     * @notice Clamps a value between lower and upper bounds without branching
     * @dev Uses branchless min/max composition: min(max(value, lower), upper)
     *      This ensures value is constrained to [lower, upper] range
     * @param value The value to clamp
     * @param lower The lower bound (inclusive)
     * @param upper The upper bound (inclusive)
     * @return result The clamped value
     */
    function clamp(uint256 value, uint256 lower, uint256 upper) 
        internal 
        pure 
        returns (uint256 result) 
    {
        // First, ensure value is at least 'lower' by taking max(value, lower)
        // Then, ensure it's at most 'upper' by taking min(max(value, lower), upper)
        // This is branchless because min and max are branchless
        uint256 lowerBounded = ParallelLogic.max(value, lower);
        result = ParallelLogic.min(lowerBounded, upper);
    }

    /**
     * @notice Calculates the average of two values without branching, handling overflow safely
     * @dev Uses the formula: (a & b) + ((a ^ b) >> 1)
     *      This avoids overflow by splitting the addition:
     *      - (a & b) captures the bits that are set in both numbers (carry bits)
     *      - ((a ^ b) >> 1) captures the bits that differ, divided by 2
     *      - Adding them gives the average without overflow risk
     * @param a First value
     * @param b Second value
     * @return result The average of a and b: (a + b) / 2
     */
    function average(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Calculate average using bitwise operations to avoid overflow
            // Formula: (a & b) + ((a ^ b) >> 1)
            // 
            // Explanation:
            // - (a & b) gives us the bits that are 1 in both numbers
            //   These represent the "carry" bits when adding
            // - (a ^ b) gives us the bits that differ between a and b
            //   Shifting right by 1 divides by 2
            // - Adding them together gives (a + b) / 2 without overflow
            let commonBits := and(a, b)
            let diffBits := xor(a, b)
            let halfDiff := shr(1, diffBits)
            result := add(commonBits, halfDiff)
        }
    }

    /**
     * @notice Checks if a value is within a range [lower, upper] without branching
     * @dev Returns 1 if lower <= value <= upper, 0 otherwise
     *      Uses: (value >= lower) & (value <= upper)
     * @param value The value to check
     * @param lower The lower bound (inclusive)
     * @param upper The upper bound (inclusive)
     * @return result 1 if value is in range, 0 otherwise
     */
    function inRange(uint256 value, uint256 lower, uint256 upper) 
        internal 
        pure 
        returns (uint256 result) 
    {
        assembly {
            // Check if value >= lower (returns 1 if true, 0 if false)
            let geLower := iszero(lt(value, lower))
            
            // Check if value <= upper (returns 1 if true, 0 if false)
            let leUpper := iszero(gt(value, upper))
            
            // Both conditions must be true (bitwise AND)
            result := and(geLower, leUpper)
        }
    }
}

