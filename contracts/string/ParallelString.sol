// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelString
 * @author OpenParallel
 * @notice Branchless ASCII and string manipulation operations
 * @dev All functions use bitwise operations to avoid branching
 */
library ParallelString {
    // ASCII constants
    uint8 private constant ASCII_UPPER_A = 65;  // 'A'
    uint8 private constant ASCII_UPPER_Z = 90;  // 'Z'
    uint8 private constant ASCII_LOWER_A = 97;   // 'a'
    uint8 private constant ASCII_LOWER_Z = 122; // 'z'
    uint8 private constant ASCII_ZERO = 48;      // '0'
    uint8 private constant ASCII_NINE = 57;      // '9'
    uint8 private constant CASE_DIFF = 32;       // Difference between 'A' and 'a'

    /**
     * @notice Converts an ASCII character to lowercase if it's uppercase
     * @dev Converts A-Z to a-z, leaves other characters unchanged
     *      Strategy: Check if char is between 65 ('A') and 90 ('Z').
     *      Generate a bitmask based on that range. XOR with 0x20 if mask is active.
     * @param char ASCII character code
     * @return result Lowercase character if input was uppercase, otherwise unchanged
     */
    function toLower(uint8 char) internal pure returns (uint8 result) {
        assembly {
            // Check if char >= 'A' (65)
            let geA := iszero(lt(char, ASCII_UPPER_A))
            
            // Check if char <= 'Z' (90)
            let leZ := iszero(gt(char, ASCII_UPPER_Z))
            
            // char is uppercase if: geA AND leZ
            let isUpper := and(geA, leZ)
            
            // Create mask: all ones if uppercase, all zeros otherwise
            let mask := sub(0, isUpper)
            
            // XOR with CASE_DIFF (32) only if uppercase
            // 'A' (65) XOR 32 = 'a' (97)
            // 'B' (66) XOR 32 = 'b' (98)
            // etc.
            let toXor := and(CASE_DIFF, mask)
            result := xor(char, toXor)
        }
    }

    /**
     * @notice Converts an ASCII character to uppercase if it's lowercase
     * @dev Converts a-z to A-Z, leaves other characters unchanged
     * @param char ASCII character code
     * @return result Uppercase character if input was lowercase, otherwise unchanged
     */
    function toUpper(uint8 char) internal pure returns (uint8 result) {
        assembly {
            // Check if char >= 'a' (97)
            let geA := iszero(lt(char, ASCII_LOWER_A))
            
            // Check if char <= 'z' (122)
            let leZ := iszero(gt(char, ASCII_LOWER_Z))
            
            // char is lowercase if: geA AND leZ
            let isLower := and(geA, leZ)
            
            // Create mask: all ones if lowercase, all zeros otherwise
            let mask := sub(0, isLower)
            
            // XOR with CASE_DIFF (32) only if lowercase
            let toXor := and(CASE_DIFF, mask)
            result := xor(char, toXor)
        }
    }

    /**
     * @notice Checks if a character is a digit (0-9)
     * @dev Returns 1 if char is '0'-'9', 0 otherwise
     * @param char ASCII character code
     * @return result 1 if digit, 0 otherwise
     */
    function isDigit(uint8 char) internal pure returns (uint256 result) {
        assembly {
            // Check if char >= '0' (48)
            let geZero := iszero(lt(char, ASCII_ZERO))
            
            // Check if char <= '9' (57)
            let leNine := iszero(gt(char, ASCII_NINE))
            
            // char is a digit if: geZero AND leNine
            result := and(geZero, leNine)
        }
    }

    /**
     * @notice Checks if a character is a letter (A-Z or a-z)
     * @dev Returns 1 if char is a letter, 0 otherwise
     * @param char ASCII character code
     * @return result 1 if letter, 0 otherwise
     */
    function isLetter(uint8 char) internal pure returns (uint256 result) {
        assembly {
            // Check if uppercase: char >= 'A' AND char <= 'Z'
            let geUpperA := iszero(lt(char, ASCII_UPPER_A))
            let leUpperZ := iszero(gt(char, ASCII_UPPER_Z))
            let isUpper := and(geUpperA, leUpperZ)
            
            // Check if lowercase: char >= 'a' AND char <= 'z'
            let geLowerA := iszero(lt(char, ASCII_LOWER_A))
            let leLowerZ := iszero(gt(char, ASCII_LOWER_Z))
            let isLower := and(geLowerA, leLowerZ)
            
            // char is a letter if: isUpper OR isLower
            result := or(isUpper, isLower)
        }
    }

    /**
     * @notice Converts a hex character to its integer value (0-15)
     * @dev Converts '0'-'9' to 0-9, 'a'-'f' to 10-15, 'A'-'F' to 10-15
     *      Strategy: Combine multiple range checks and apply offsets using masks
     * @param char ASCII character code
     * @return result Integer value 0-15, or 0 if invalid hex character
     */
    function hexCharToUint(uint8 char) internal pure returns (uint8 result) {
        assembly {
            // Check if char is '0'-'9'
            let geZero := iszero(lt(char, ASCII_ZERO))
            let leNine := iszero(gt(char, ASCII_NINE))
            let isDigit := and(geZero, leNine)
            
            // If digit: value = char - '0' = char - 48
            let digitValue := sub(char, ASCII_ZERO)
            let digitMask := sub(0, isDigit)
            let digitResult := and(digitValue, digitMask)
            
            // Check if char is 'a'-'f' (97-102)
            let geLowerA := iszero(lt(char, ASCII_LOWER_A))
            let leLowerF := iszero(gt(char, 102)) // 'f' = 102
            let isLowerHex := and(geLowerA, leLowerF)
            
            // If lowercase hex: value = char - 'a' + 10 = char - 87
            let lowerValue := sub(char, 87) // 97 - 10 = 87
            let lowerMask := sub(0, isLowerHex)
            let lowerResult := and(lowerValue, lowerMask)
            
            // Check if char is 'A'-'F' (65-70)
            let geUpperA := iszero(lt(char, ASCII_UPPER_A))
            let leUpperF := iszero(gt(char, 70)) // 'F' = 70
            let isUpperHex := and(geUpperA, leUpperF)
            
            // If uppercase hex: value = char - 'A' + 10 = char - 55
            let upperValue := sub(char, 55) // 65 - 10 = 55
            let upperMask := sub(0, isUpperHex)
            let upperResult := and(upperValue, upperMask)
            
            // Combine results: digitResult OR lowerResult OR upperResult
            // Only one should be non-zero at a time
            result := or(or(digitResult, lowerResult), upperResult)
        }
    }

    /**
     * @notice Checks if a character is a valid hex character
     * @dev Returns 1 if char is '0'-'9', 'a'-'f', or 'A'-'F'
     * @param char ASCII character code
     * @return result 1 if valid hex, 0 otherwise
     */
    function isHexChar(uint8 char) internal pure returns (uint256 result) {
        assembly {
            // Check digit range
            let geZero := iszero(lt(char, ASCII_ZERO))
            let leNine := iszero(gt(char, ASCII_NINE))
            let isDigit := and(geZero, leNine)
            
            // Check lowercase hex range
            let geLowerA := iszero(lt(char, ASCII_LOWER_A))
            let leLowerF := iszero(gt(char, 102))
            let isLowerHex := and(geLowerA, leLowerF)
            
            // Check uppercase hex range
            let geUpperA := iszero(lt(char, ASCII_UPPER_A))
            let leUpperF := iszero(gt(char, 70))
            let isUpperHex := and(geUpperA, leUpperF)
            
            // Valid if any of the three conditions
            result := or(or(isDigit, isLowerHex), isUpperHex)
        }
    }

    /**
     * @notice Checks if a character is whitespace
     * @dev Returns 1 if char is space (32), tab (9), newline (10), or carriage return (13)
     * @param char ASCII character code
     * @return result 1 if whitespace, 0 otherwise
     */
    function isWhitespace(uint8 char) internal pure returns (uint256 result) {
        assembly {
            // Check for space (32)
            let isSpace := eq(char, 32)
            
            // Check for tab (9)
            let isTab := eq(char, 9)
            
            // Check for newline (10)
            let isNewline := eq(char, 10)
            
            // Check for carriage return (13)
            let isCR := eq(char, 13)
            
            // Whitespace if any of the above
            result := or(or(or(isSpace, isTab), isNewline), isCR)
        }
    }
}

