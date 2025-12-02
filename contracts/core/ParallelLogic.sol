// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelLogic
 * @author OpenParallel
 * @notice Branchless logic operations using Yul assembly for parallel execution optimization
 * @dev All functions use bitwise masking to eliminate JUMP/JUMPI opcodes
 */
library ParallelLogic {
    /**
     * @notice Selects between two values based on a condition without branching
     * @dev Uses the masking trick: if condition is 1, mask = 0xFF...FF; if 0, mask = 0x00...00
     *      Result = (a & mask) | (b & ~mask)
     * @param condition Boolean condition (1 for true, 0 for false)
     * @param a Value to return if condition is true
     * @param b Value to return if condition is false
     * @return result Selected value (a if condition is true, b otherwise)
     */
    function select(bool condition, uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Convert condition to uint256 (1 if true, 0 if false)
            let cond := condition
            
            // Create mask: if condition is 1, mask = 0xFF...FF (all ones)
            //              if condition is 0, mask = 0x00...00 (all zeros)
            // This is done by: mask = 0 - condition
            // When condition = 1: 0 - 1 = 0xFF...FF (underflow wraps to max uint256)
            // When condition = 0: 0 - 0 = 0x00...00
            let mask := sub(0, cond)
            
            // If mask is all ones (condition true), we keep a; if all zeros (condition false), we keep b
            // (a & mask) extracts a when mask is all ones, 0 when mask is all zeros
            // (b & not(mask)) extracts b when mask is all zeros, 0 when mask is all ones
            // OR them together to get the final selection
            result := or(and(a, mask), and(b, not(mask)))
        }
    }

    /**
     * @notice Conditionally swaps two values without branching
     * @dev Uses XOR swapping technique: if condition is true, swap a and b; otherwise keep as is
     *      Based on Uniswap V2's branchless swap pattern
     * @param condition Boolean condition (1 to swap, 0 to keep order)
     * @param a First value
     * @param b Second value
     * @return swappedA First value after potential swap
     * @return swappedB Second value after potential swap
     */
    function conditionalSwap(bool condition, uint256 a, uint256 b) 
        internal 
        pure 
        returns (uint256 swappedA, uint256 swappedB) 
    {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Calculate the difference (XOR) between a and b
            // This difference will be used to swap them if needed
            let diff := xor(a, b)
            
            // If mask is all ones (condition true), we XOR both values with diff to swap them
            // If mask is all zeros (condition false), XOR with 0 does nothing
            // swappedA = a XOR (diff & mask)
            // swappedB = b XOR (diff & mask)
            swappedA := xor(a, and(diff, mask))
            swappedB := xor(b, and(diff, mask))
        }
    }

    /**
     * @notice Returns the minimum of two values without branching
     * @dev Uses the formula: min(a, b) = b ^ ((a ^ b) & -(a < b))
     *      When a < b: -(a < b) = 0xFF...FF, so result = b ^ (a ^ b) = a
     *      When a >= b: -(a < b) = 0x00...00, so result = b ^ 0 = b
     * @param a First value
     * @param b Second value
     * @return result The smaller of the two values
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Check if a < b (returns 1 if true, 0 if false)
            let aLessThanB := lt(a, b)
            
            // Create mask: all ones if a < b, all zeros otherwise
            let mask := sub(0, aLessThanB)
            
            // Calculate XOR difference
            let diff := xor(a, b)
            
            // If a < b (mask is all ones): result = b ^ (a ^ b) = a
            // If a >= b (mask is all zeros): result = b ^ 0 = b
            result := xor(b, and(diff, mask))
        }
    }

    /**
     * @notice Returns the maximum of two values without branching
     * @dev Uses the formula: max(a, b) = a ^ ((a ^ b) & -(a < b))
     *      When a < b: -(a < b) = 0xFF...FF, so result = a ^ (a ^ b) = b
     *      When a >= b: -(a < b) = 0x00...00, so result = a ^ 0 = a
     * @param a First value
     * @param b Second value
     * @return result The larger of the two values
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256 result) {
        assembly {
            // Check if a < b (returns 1 if true, 0 if false)
            let aLessThanB := lt(a, b)
            
            // Create mask: all ones if a < b, all zeros otherwise
            let mask := sub(0, aLessThanB)
            
            // Calculate XOR difference
            let diff := xor(a, b)
            
            // If a < b (mask is all ones): result = a ^ (a ^ b) = b
            // If a >= b (mask is all zeros): result = a ^ 0 = a
            result := xor(a, and(diff, mask))
        }
    }
}

