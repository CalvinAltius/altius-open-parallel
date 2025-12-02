// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelLookup
 * @author OpenParallel
 * @notice Branchless lookup table operations to replace switch/case statements
 * @dev Uses memory-based lookups for O(1) constant-time access without branching
 */
library ParallelLookup {
    /**
     * @notice Gets a coefficient from a predefined lookup table
     * @dev Replaces switch/case with memory-based lookup
     *      Table: [10, 20, 30, 40, 50] for indices 0-4
     *      Uses mload(add(base_address, mul(index, 32))) for O(1) access
     * @param input Index into the lookup table (0-4)
     * @return result Coefficient value from the table, or 0 if index out of range
     */
    function getCoefficient(uint256 input) internal pure returns (uint256 result) {
        assembly {
            // Define lookup table in memory
            // We'll use a temporary memory location to store the table
            let tablePtr := 0x100 // Safe memory location
            
            // Store lookup table values: [10, 20, 30, 40, 50]
            mstore(tablePtr, 10)
            mstore(add(tablePtr, 32), 20)
            mstore(add(tablePtr, 64), 30)
            mstore(add(tablePtr, 96), 40)
            mstore(add(tablePtr, 128), 50)
            
            // Check if input is within valid range (0-4)
            let isValid := lt(input, 5)
            
            // Create mask: all ones if valid, all zeros if invalid
            let mask := sub(0, isValid)
            
            // Calculate address: tablePtr + (input * 32)
            let lookupAddr := add(tablePtr, mul(input, 32))
            
            // Load value from table
            let tableValue := mload(lookupAddr)
            
            // Return tableValue if valid, 0 if invalid
            result := and(tableValue, mask)
        }
    }

    /**
     * @notice Gets a value from a custom lookup table
     * @dev Allows passing a memory pointer to a pre-constructed table
     * @param tablePtr Memory pointer to the start of the lookup table
     * @param index Index into the table
     * @param tableSize Size of the table (for bounds checking)
     * @return result Value from table, or 0 if index out of range
     */
    function lookup(
        uint256 tablePtr,
        uint256 index,
        uint256 tableSize
    ) internal pure returns (uint256 result) {
        assembly {
            // Check if index is within bounds
            let isValid := lt(index, tableSize)
            
            // Create mask: all ones if valid, all zeros if invalid
            let mask := sub(0, isValid)
            
            // Calculate address: tablePtr + (index * 32)
            let lookupAddr := add(tablePtr, mul(index, 32))
            
            // Load value from table
            let tableValue := mload(lookupAddr)
            
            // Return tableValue if valid, 0 if invalid
            result := and(tableValue, mask)
        }
    }

    /**
     * @notice Gets a fee tier based on input code (example with 5 tiers)
     * @dev Returns fee percentage: [100, 200, 300, 400, 500] basis points for codes 0-4
     * @param tierCode Tier code (0-4)
     * @return result Fee in basis points, or 0 if invalid tier
     */
    function getFeeTier(uint256 tierCode) internal pure returns (uint256 result) {
        assembly {
            // Fee tier table: [100, 200, 300, 400, 500] basis points
            let tablePtr := 0x100
            
            mstore(tablePtr, 100)
            mstore(add(tablePtr, 32), 200)
            mstore(add(tablePtr, 64), 300)
            mstore(add(tablePtr, 96), 400)
            mstore(add(tablePtr, 128), 500)
            
            // Validate tier code
            let isValid := lt(tierCode, 5)
            let mask := sub(0, isValid)
            
            // Lookup
            let lookupAddr := add(tablePtr, mul(tierCode, 32))
            let tableValue := mload(lookupAddr)
            
            result := and(tableValue, mask)
        }
    }

    /**
     * @notice Gets a multiplier from a power-of-2 lookup table
     * @dev Returns 2^index for indices 0-255
     *      Uses bit shifting: 1 << index
     * @param index Power index (0-255)
     * @return result 2^index, or 0 if index > 255
     */
    function getPowerOfTwo(uint256 index) internal pure returns (uint256 result) {
        assembly {
            // Check if index is within valid range (0-255)
            let isValid := lt(index, 256)
            
            // Create mask: all ones if valid, all zeros if invalid
            let mask := sub(0, isValid)
            
            // Calculate 2^index using bit shift: 1 << index
            let powerValue := shl(index, 1)
            
            // Return powerValue if valid, 0 if invalid
            result := and(powerValue, mask)
        }
    }

    /**
     * @notice Performs a two-level lookup (nested table)
     * @dev First level selects a table, second level selects value from that table
     * @param tableArrayPtr Pointer to array of table pointers
     * @param firstIndex First-level index (selects which table)
     * @param secondIndex Second-level index (selects value from table)
     * @param arraySize Size of the table array
     * @param tableSize Size of each individual table
     * @return result Value from nested lookup, or 0 if indices out of range
     */
    function nestedLookup(
        uint256 tableArrayPtr,
        uint256 firstIndex,
        uint256 secondIndex,
        uint256 arraySize,
        uint256 tableSize
    ) internal pure returns (uint256 result) {
        assembly {
            // Validate first index
            let firstValid := lt(firstIndex, arraySize)
            let firstMask := sub(0, firstValid)
            
            // Get pointer to the selected table
            let selectedTablePtr := mload(add(tableArrayPtr, mul(firstIndex, 32)))
            
            // Validate second index
            let secondValid := lt(secondIndex, tableSize)
            let secondMask := sub(0, secondValid)
            
            // Both indices must be valid
            let bothValid := and(firstValid, secondValid)
            let finalMask := sub(0, bothValid)
            
            // Calculate lookup address in selected table
            let lookupAddr := add(selectedTablePtr, mul(secondIndex, 32))
            
            // Load value
            let tableValue := mload(lookupAddr)
            
            // Return value if both indices valid, 0 otherwise
            result := and(tableValue, finalMask)
        }
    }
}

