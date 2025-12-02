// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelAddress.sol";

/**
 * @title ParallelAddressTest
 * @notice Test contract for ParallelAddress library functions
 */
contract ParallelAddressTest {
    function testSortAddresses(address a, address b) 
        external 
        pure 
        returns (address, address) 
    {
        return ParallelAddress.sortAddresses(a, b);
    }

    function testSelectAddress(bool condition, address a, address b) 
        external 
        pure 
        returns (address) 
    {
        return ParallelAddress.selectAddress(condition, a, b);
    }

    function testAreEqual(address a, address b) external pure returns (uint256) {
        return ParallelAddress.areEqual(a, b);
    }
}

