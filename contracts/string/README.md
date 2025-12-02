# String Module

The **String** module provides branchless ASCII and string manipulation operations. All functions use bitwise operations to avoid branching, making them ideal for high-performance parsing and character processing.

## Library

### ParallelString

Branchless ASCII and string manipulation operations.

**Functions:**
- `toLower(uint8 char)` - Converts uppercase to lowercase (A-Z → a-z)
- `toUpper(uint8 char)` - Converts lowercase to uppercase (a-z → A-Z)
- `isDigit(uint8 char)` - Checks if character is a digit (0-9)
- `isLetter(uint8 char)` - Checks if character is a letter (A-Z or a-z)
- `hexCharToUint(uint8 char)` - Converts hex character to integer (0-15)
- `isHexChar(uint8 char)` - Checks if character is valid hex
- `isWhitespace(uint8 char)` - Checks if character is whitespace

## How It Works

### Case Conversion

Instead of branching:
```solidity
// Branching version:
if (char >= 'A' && char <= 'Z') {
    return char + 32; // Convert to lowercase
}
return char;
```

We use bitwise masking:
```solidity
// Branchless version:
uint8 mask = (char >= 'A' && char <= 'Z') ? 0x20 : 0;
return char ^ mask; // XOR with 0x20 if uppercase
```

**Key Insight**: The difference between 'A' (65) and 'a' (97) is 32 (0x20). XORing with 0x20 flips the case bit.

### Character Classification

All classification functions use range checks with bitwise operations:
- Check if `char >= lowerBound` and `char <= upperBound`
- Combine checks with bitwise AND
- Return 1 if true, 0 if false (no branching)

## Usage

```solidity
import "../string/ParallelString.sol";

// Case conversion
uint8 lower = ParallelString.toLower('A'); // Returns 'a'
uint8 upper = ParallelString.toUpper('a'); // Returns 'A'

// Character classification
uint256 isDigit = ParallelString.isDigit('5'); // Returns 1
uint256 isLetter = ParallelString.isLetter('A'); // Returns 1
uint256 isHex = ParallelString.isHexChar('F'); // Returns 1

// Hex conversion
uint8 value = ParallelString.hexCharToUint('A'); // Returns 10
uint8 value2 = ParallelString.hexCharToUint('f'); // Returns 15
```

## Example: Hex Parser

```solidity
contract HexParser {
    using ParallelString for uint8;
    
    function parseHexString(bytes memory hexString) public pure returns (uint256) {
        uint256 result = 0;
        for (uint256 i = 0; i < hexString.length; i++) {
            uint8 char = uint8(hexString[i]);
            uint8 value = ParallelString.hexCharToUint(char);
            result = (result << 4) | value;
        }
        return result;
    }
}
```

## Dependencies

- **ParallelString** - No dependencies (standalone)

## Use Cases

- **String Parsing**: High-performance parsing without branching
- **Hex Decoding**: Converting hex strings to integers
- **Input Validation**: Validating character types
- **Case Normalization**: Converting strings to lowercase/uppercase
- **Parallel Processing**: Character-by-character processing with constant paths

## ASCII Reference

- **Digits**: '0' (48) to '9' (57)
- **Uppercase**: 'A' (65) to 'Z' (90)
- **Lowercase**: 'a' (97) to 'z' (122)
- **Case Difference**: 32 (0x20)

## Gas Efficiency

- Character operations are extremely gas-efficient
- No branching overhead
- Bitwise operations are cheap
- Ideal for loops processing many characters

