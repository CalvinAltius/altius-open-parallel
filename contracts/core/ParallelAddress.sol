// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelAddress
 * @author OpenParallel
 * @notice Branchless address operations using Yul assembly
 * @dev Optimized for parallel execution with no JUMP/JUMPI opcodes
 */
library ParallelAddress {
    /**
     * @notice Sorts two addresses numerically (lower address first) without branching
     * @dev Uses XOR swapping technique similar to Uniswap V2
     *      If a > b, swap them; otherwise keep order
     * @param a First address
     * @param b Second address
     * @return sortedA The smaller address (or a if equal)
     * @return sortedB The larger address (or b if equal)
     */
    function sortAddresses(address a, address b) 
        internal 
        pure 
        returns (address sortedA, address sortedB) 
    {
        assembly {
            // Convert addresses to uint160 for comparison
            let addrA := a
            let addrB := b
            
            // Check if a > b (returns 1 if true, 0 if false)
            let aGreaterThanB := gt(addrA, addrB)
            
            // Create mask: all ones if a > b (need to swap), all zeros otherwise
            let mask := sub(0, aGreaterThanB)
            
            // Calculate XOR difference for swapping
            let diff := xor(addrA, addrB)
            
            // If a > b (mask is all ones): swap by XORing with diff
            // If a <= b (mask is all zeros): no change (XOR with 0)
            // sortedA = a XOR (diff & mask) -> if swap: b, else: a
            // sortedB = b XOR (diff & mask) -> if swap: a, else: b
            sortedA := xor(addrA, and(diff, mask))
            sortedB := xor(addrB, and(diff, mask))
        }
    }

    /**
     * @notice Selects between two addresses based on a condition without branching
     * @dev Uses the same masking technique as ParallelLogic.select
     * @param condition Boolean condition (1 for true, 0 for false)
     * @param a Address to return if condition is true
     * @param b Address to return if condition is false
     * @return result Selected address (a if condition is true, b otherwise)
     */
    function selectAddress(bool condition, address a, address b) 
        internal 
        pure 
        returns (address result) 
    {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Convert addresses to uint160 for bitwise operations
            let addrA := a
            let addrB := b
            
            // Select using masking: (a & mask) | (b & ~mask)
            // If mask is all ones (condition true): keep a
            // If mask is all zeros (condition false): keep b
            let selected := or(and(addrA, mask), and(addrB, not(mask)))
            
            // Convert back to address type
            result := selected
        }
    }

    /**
     * @notice Checks if two addresses are equal without using == operator
     * @dev Uses XOR: if a XOR b == 0, then a == b
     *      Returns 1 if equal, 0 if not equal
     * @param a First address
     * @param b Second address
     * @return result 1 if addresses are equal, 0 otherwise
     */
    function areEqual(address a, address b) internal pure returns (uint256 result) {
        assembly {
            // Convert addresses to uint160
            let addrA := a
            let addrB := b
            
            // XOR the addresses: if equal, result is 0; if different, result is non-zero
            let diff := xor(addrA, addrB)
            
            // Check if diff is zero: iszero returns 1 if diff == 0, 0 otherwise
            // This means: 1 if addresses are equal, 0 if different
            result := iszero(diff)
        }
    }

    /**
     * @notice Checks if address a is less than address b without branching
     * @dev Returns 1 if a < b, 0 otherwise
     * @param a First address
     * @param b Second address
     * @return result 1 if a < b, 0 otherwise
     */
    function isLessThan(address a, address b) internal pure returns (uint256 result) {
        assembly {
            let addrA := a
            let addrB := b
            
            // lt returns 1 if addrA < addrB, 0 otherwise
            result := lt(addrA, addrB)
        }
    }

    /**
     * @notice Checks if address a is greater than address b without branching
     * @dev Returns 1 if a > b, 0 otherwise
     * @param a First address
     * @param b Second address
     * @return result 1 if a > b, 0 otherwise
     */
    function isGreaterThan(address a, address b) internal pure returns (uint256 result) {
        assembly {
            let addrA := a
            let addrB := b
            
            // gt returns 1 if addrA > addrB, 0 otherwise
            result := gt(addrA, addrB)
        }
    }
}

