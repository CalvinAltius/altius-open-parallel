// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelErrors.sol";

/**
 * @title ParallelErrorsTest
 * @notice Test contract for ParallelErrors library functions
 */
contract ParallelErrorsTest {
    function testRequireNoBranch(bool condition, uint256 errorCode) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelErrors.requireNoBranch(condition, errorCode);
    }

    function testClampAndFlag(uint256 value, uint256 max) 
        external 
        pure 
        returns (uint256, uint256) 
    {
        return ParallelErrors.clampAndFlag(value, max);
    }

    function testClampAndFlagRange(uint256 value, uint256 minVal, uint256 maxVal) 
        external 
        pure 
        returns (uint256, uint256) 
    {
        return ParallelErrors.clampAndFlagRange(value, minVal, maxVal);
    }

    function testCombineErrors(uint256 error1, uint256 error2) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelErrors.combineErrors(error1, error2);
    }

    function testHasError(uint256 errorCode) external pure returns (uint256) {
        return ParallelErrors.hasError(errorCode);
    }

    function testValidateRange(
        uint256 value,
        uint256 minVal,
        uint256 maxVal,
        uint256 errorCode
    ) external pure returns (uint256) {
        return ParallelErrors.validateRange(value, minVal, maxVal, errorCode);
    }

    function testValidateEqual(uint256 a, uint256 b, uint256 errorCode) 
        external 
        pure 
        returns (uint256) 
    {
        return ParallelErrors.validateEqual(a, b, errorCode);
    }
}

