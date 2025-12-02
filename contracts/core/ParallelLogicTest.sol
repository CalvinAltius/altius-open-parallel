// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelLogic.sol";

/**
 * @title ParallelLogicTest
 * @notice Test contract for ParallelLogic library functions
 */
contract ParallelLogicTest {
    function testSelect(bool condition, uint256 a, uint256 b) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelLogic.select(condition, a, b);
    }

    function testConditionalSwap(bool condition, uint256 a, uint256 b) 
        external 
        pure 
        returns (uint256, uint256) 
    {
        return ParallelLogic.conditionalSwap(condition, a, b);
    }

    function testMin(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelLogic.min(a, b);
    }

    function testMax(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelLogic.max(a, b);
    }
}

