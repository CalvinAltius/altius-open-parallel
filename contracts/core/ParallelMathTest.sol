// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelMath.sol";

/**
 * @title ParallelMathTest
 * @notice Test contract for ParallelMath library functions
 */
contract ParallelMathTest {
    function testAbs(int256 n) external pure returns (uint256) {
        return ParallelMath.abs(n);
    }

    function testClamp(uint256 value, uint256 lower, uint256 upper) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelMath.clamp(value, lower, upper);
    }

    function testAverage(uint256 a, uint256 b) external pure returns (uint256) {
        return ParallelMath.average(a, b);
    }

    function testInRange(uint256 value, uint256 lower, uint256 upper) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelMath.inRange(value, lower, upper);
    }
}

