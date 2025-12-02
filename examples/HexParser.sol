// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../contracts/string/ParallelString.sol";
import "../contracts/core/ParallelLogic.sol";
import "../contracts/errors/ParallelErrors.sol";

/**
 * @title HexParser
 * @notice Example: Hex string parser using branchless string operations
 * @dev Demonstrates branchless character processing for high-performance parsing
 * 
 * This example shows how to parse hex strings without branching, making it
 * suitable for parallel execution and batch processing.
 */
contract HexParser {
    using ParallelString for uint8;
    using ParallelErrors for uint256;

    uint256 constant ERROR_INVALID_HEX_CHAR = 1;
    uint256 constant ERROR_INVALID_LENGTH = 2;

    /**
     * @notice Parses a hex string to uint256
     * @dev Processes each character branchlessly
     * @param hexString Hex string (e.g., "0x1a2b")
     * @return result Parsed uint256 value
     * @return error Error code (0 if success)
     */
    function parseHexString(bytes memory hexString) 
        external 
        pure 
        returns (uint256 result, uint256 error) 
    {
        error = 0;
        result = 0;

        // Validate length (must be even for hex pairs)
        uint256 length = hexString.length;
        uint256 isValidLength = ParallelLogic.select(
            length > 0 && length % 2 == 0,
            1,
            0
        );
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.requireNoBranch(isValidLength == 0, ERROR_INVALID_LENGTH)
        );

        // Skip "0x" prefix if present
        uint256 startIndex = 0;
        if (length >= 2) {
            uint256 hasPrefix = ParallelLogic.select(
                hexString[0] == 0x30 && hexString[1] == 0x78, // "0x"
                1,
                0
            );
            startIndex = ParallelLogic.select(hasPrefix == 1, 2, 0);
        }

        // Process each hex pair branchlessly
        for (uint256 i = startIndex; i < length; i += 2) {
            // Get high and low nibbles
            uint8 highChar = uint8(hexString[i]);
            uint8 lowChar = uint8(hexString[i + 1]);

            // Validate hex characters
            uint256 highIsValid = ParallelString.isHexChar(highChar);
            uint256 lowIsValid = ParallelString.isHexChar(lowChar);

            error = ParallelErrors.combineErrors(
                error,
                ParallelErrors.requireNoBranch(highIsValid == 0, ERROR_INVALID_HEX_CHAR)
            );
            error = ParallelErrors.combineErrors(
                error,
                ParallelErrors.requireNoBranch(lowIsValid == 0, ERROR_INVALID_HEX_CHAR)
            );

            // Convert hex chars to values (branchless)
            uint8 highValue = ParallelString.hexCharToUint(highChar);
            uint8 lowValue = ParallelString.hexCharToUint(lowChar);

            // Combine nibbles: (high << 4) | low
            uint8 byteValue = (highValue << 4) | lowValue;

            // Shift result and add new byte
            result = (result << 8) | uint256(byteValue);
        }
    }

    /**
     * @notice Parses a single hex character to uint8
     * @dev Uses branchless character conversion
     */
    function parseHexChar(bytes1 char) external pure returns (uint8 value, uint256 isValid) {
        uint8 charCode = uint8(char);
        
        // Check if valid hex character
        isValid = ParallelString.isHexChar(charCode);
        
        // Convert to value (returns 0 if invalid, but we check isValid)
        value = ParallelString.hexCharToUint(charCode);
        
        // Set value to 0 if invalid
        value = uint8(ParallelLogic.select(isValid == 1, value, 0));
    }

    /**
     * @notice Normalizes hex string to lowercase
     * @dev Converts uppercase hex to lowercase branchlessly
     */
    function normalizeHexString(bytes memory hexString) 
        external 
        pure 
        returns (bytes memory normalized) 
    {
        normalized = new bytes(hexString.length);
        
        for (uint256 i = 0; i < hexString.length; i++) {
            uint8 char = uint8(hexString[i]);
            // Convert to lowercase if uppercase, otherwise keep as is
            normalized[i] = bytes1(ParallelString.toLower(char));
        }
    }

    /**
     * @notice Validates hex string format
     * @dev Checks all characters are valid hex without branching
     */
    function validateHexString(bytes memory hexString) 
        external 
        pure 
        returns (uint256 isValid) 
    {
        isValid = 1; // Start with valid
        
        for (uint256 i = 0; i < hexString.length; i++) {
            uint8 char = uint8(hexString[i]);
            uint256 charIsValid = ParallelString.isHexChar(char);
            
            // If any character is invalid, set isValid to 0
            isValid = ParallelLogic.select(
                charIsValid == 1,
                isValid,
                0
            );
        }
    }

    /**
     * @notice Parses hex string to bytes
     * @dev Converts hex string to byte array
     */
    function parseHexToBytes(bytes memory hexString) 
        external 
        pure 
        returns (bytes memory result, uint256 error) 
    {
        error = 0;
        
        uint256 length = hexString.length;
        uint256 byteLength = length / 2;
        
        // Validate length
        uint256 isValidLength = ParallelLogic.select(
            length > 0 && length % 2 == 0,
            1,
            0
        );
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.requireNoBranch(isValidLength == 0, ERROR_INVALID_LENGTH)
        );

        if (ParallelErrors.hasError(error) == 0) {
            result = new bytes(byteLength);
            
            for (uint256 i = 0; i < byteLength; i++) {
                uint8 highChar = uint8(hexString[i * 2]);
                uint8 lowChar = uint8(hexString[i * 2 + 1]);
                
                uint8 highValue = ParallelString.hexCharToUint(highChar);
                uint8 lowValue = ParallelString.hexCharToUint(lowChar);
                
                result[i] = bytes1((highValue << 4) | lowValue);
            }
        }
    }
}

