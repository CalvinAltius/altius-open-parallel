// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ParallelString.sol";

/**
 * @title ParallelStringTest
 * @notice Test contract for ParallelString library functions
 */
contract ParallelStringTest {
    function testToLower(uint8 char) external pure returns (uint8) {
        return ParallelString.toLower(char);
    }

    function testToUpper(uint8 char) external pure returns (uint8) {
        return ParallelString.toUpper(char);
    }

    function testIsDigit(uint8 char) external pure returns (uint256) {
        return ParallelString.isDigit(char);
    }

    function testIsLetter(uint8 char) external pure returns (uint256) {
        return ParallelString.isLetter(char);
    }

    function testHexCharToUint(uint8 char) external pure returns (uint8) {
        return ParallelString.hexCharToUint(char);
    }

    function testIsHexChar(uint8 char) external pure returns (uint256) {
        return ParallelString.isHexChar(char);
    }

    function testIsWhitespace(uint8 char) external pure returns (uint256) {
        return ParallelString.isWhitespace(char);
    }
}

