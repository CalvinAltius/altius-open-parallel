// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelSaturation.sol";

/**
 * @title ParallelSaturationTest
 * @notice Test contract for ParallelSaturation library functions
 */
contract ParallelSaturationTest {
    function testAddSaturate(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelSaturation.addSaturate(a, b);
    }

    function testSubFloor(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelSaturation.subFloor(a, b);
    }

    function testMulSaturate(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelSaturation.mulSaturate(a, b);
    }

    function testIncrementSaturate(uint256 value) external pure returns (uint256) {
        return ParallelSaturation.incrementSaturate(value);
    }

    function testDecrementFloor(uint256 value) external pure returns (uint256) {
        return ParallelSaturation.decrementFloor(value);
    }
}

