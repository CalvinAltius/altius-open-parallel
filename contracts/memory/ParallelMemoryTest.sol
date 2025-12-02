// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelMemory.sol";

/**
 * @title ParallelMemoryTest
 * @notice Test contract for ParallelMemory library functions
 */
contract ParallelMemoryTest {
    function testConditionalMstore(bool condition, uint256 location, uint256 value) 
        external 
        pure 
    {
        ParallelMemory.conditionalMstore(condition, location, value);
    }

    function testConditionalMstoreUpdate(bool condition, uint256 location, uint256 newValue) 
        external 
        pure 
    {
        ParallelMemory.conditionalMstoreUpdate(condition, location, newValue);
    }
}

