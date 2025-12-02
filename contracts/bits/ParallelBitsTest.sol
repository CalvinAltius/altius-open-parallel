// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelBits.sol";

/**
 * @title ParallelBitsTest
 * @notice Test contract for ParallelBits library functions
 */
contract ParallelBitsTest {
    function testMostSignificantBit(uint256 x) external pure returns (uint256) {
        return ParallelBits.mostSignificantBit(x);
    }

    function testPopCount(uint256 x) external pure returns (uint256) {
        return ParallelBits.popCount(x);
    }

    function testLeastSignificantBit(uint256 x) external pure returns (uint256) {
        return ParallelBits.leastSignificantBit(x);
    }
}

