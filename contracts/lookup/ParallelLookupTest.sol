// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelLookup.sol";

/**
 * @title ParallelLookupTest
 * @notice Test contract for ParallelLookup library functions
 */
contract ParallelLookupTest {
    function testGetCoefficient(uint256 input) external pure returns (uint256) {
        return ParallelLookup.getCoefficient(input);
    }

    function testGetFeeTier(uint256 tierCode) external pure returns (uint256) {
        return ParallelLookup.getFeeTier(tierCode);
    }

    function testGetPowerOfTwo(uint256 index) external pure returns (uint256) {
        return ParallelLookup.getPowerOfTwo(index);
    }
}

