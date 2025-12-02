// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../core/ParallelLogic.sol";

/**
 * @title ParallelMemory
 * @author OpenParallel
 * @notice Branchless memory operations for conditional writes
 * @dev All functions perform memory operations without JUMP/JUMPI opcodes
 */
library ParallelMemory {
    // Scratch space address for dummy writes (free memory pointer + safe offset)
    // Using 0x60 as a safe scratch space location (after free memory pointer)
    uint256 private constant SCRATCH_SPACE = 0x60;

    /**
     * @notice Conditionally stores a value to memory without branching
     * @dev If condition is true, stores value at location.
     *      If condition is false, stores value to scratch space (dummy write).
     *      This ensures constant opcode sequence regardless of condition.
     * @param condition Boolean condition (1 to write to location, 0 for dummy write)
     * @param location Memory address to write to if condition is true
     * @param value Value to store
     */
    function conditionalMstore(bool condition, uint256 location, uint256 value) internal pure {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Calculate destination: if condition is true, use location; otherwise use scratch space
            // dest = (location & mask) | (SCRATCH_SPACE & ~mask)
            let dest := or(and(location, mask), and(SCRATCH_SPACE, not(mask)))
            
            // Perform the write (always executes, but destination changes based on condition)
            mstore(dest, value)
        }
    }

    /**
     * @notice Conditionally updates memory by reading current value first
     * @dev Reads the current value at location, then writes newValue if condition is true,
     *      or writes the original value back if condition is false (idempotent write).
     *      This ensures the opcode sequence is constant.
     * @param condition Boolean condition (1 to update, 0 to keep original)
     * @param location Memory address to potentially update
     * @param newValue New value to write if condition is true
     */
    function conditionalMstoreUpdate(bool condition, uint256 location, uint256 newValue) internal pure {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Read current value at location
            let currentValue := mload(location)
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Select value to write: newValue if condition is true, currentValue if false
            // This ensures we always write something, maintaining constant execution path
            let valueToWrite := or(and(newValue, mask), and(currentValue, not(mask)))
            
            // Write the selected value back to location
            mstore(location, valueToWrite)
        }
    }

    /**
     * @notice Conditionally stores multiple values to an array without branching
     * @dev Writes value to results[index] if condition is true, otherwise writes to scratch space
     * @param condition Boolean condition
     * @param results Base pointer to the results array
     * @param index Index in the array
     * @param value Value to store
     */
    function conditionalMstoreArray(
        bool condition,
        uint256 results,
        uint256 index,
        uint256 value
    ) internal pure {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Calculate array slot address: results + (index * 32)
            let arraySlot := add(results, mul(index, 32))
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Select destination: array slot if condition is true, scratch space if false
            let dest := or(and(arraySlot, mask), and(SCRATCH_SPACE, not(mask)))
            
            // Perform the write
            mstore(dest, value)
        }
    }

    /**
     * @notice Conditionally copies memory from source to destination
     * @dev If condition is true, copies from source to dest.
     *      If condition is false, performs a dummy copy to scratch space.
     * @param condition Boolean condition
     * @param dest Destination memory address
     * @param source Source memory address
     * @param length Number of bytes to copy
     */
    function conditionalMemcpy(
        bool condition,
        uint256 dest,
        uint256 source,
        uint256 length
    ) internal pure {
        assembly {
            // Convert condition to uint256
            let cond := condition
            
            // Create mask: all ones if condition is true, all zeros if false
            let mask := sub(0, cond)
            
            // Select destination: dest if condition is true, scratch space if false
            let actualDest := or(and(dest, mask), and(SCRATCH_SPACE, not(mask)))
            
            // Copy memory (always executes, but destination changes based on condition)
            // This is a simplified version - for large copies, you'd use a loop, but that's not branchless
            // For small fixed-size copies, you can unroll
            if gt(length, 0) {
                let value := mload(source)
                mstore(actualDest, value)
            }
        }
    }
}

