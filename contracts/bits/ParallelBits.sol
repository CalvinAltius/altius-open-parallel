// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ParallelBits
 * @author OpenParallel
 * @notice Advanced branchless bitwise operations using constant-time algorithms
 * @dev Implements Hamming Weight for popCount and bit manipulation for MSB/LSB
 */
library ParallelBits {
    /**
     * @notice Finds the position of the most significant bit (MSB) without branching
     * @dev Uses binary search approach with bit manipulation
     *      Strategy: Isolate MSB, then determine position using bit tricks
     * @param x Input value
     * @return result Position of MSB (0-255), or 0 if x is 0
     */
    function mostSignificantBit(uint256 x) internal pure returns (uint256 result) {
        assembly {
            // If x is 0, return 0
            let isZero := iszero(x)
            let zeroMask := sub(0, isZero)
            
            // Isolate the most significant bit
            // Fill all bits to the right of MSB with 1s
            x := or(x, shr(1, x))
            x := or(x, shr(2, x))
            x := or(x, shr(4, x))
            x := or(x, shr(8, x))
            x := or(x, shr(16, x))
            x := or(x, shr(32, x))
            x := or(x, shr(64, x))
            x := or(x, shr(128, x))
            
            // Now x has all bits set from MSB to LSB
            // Isolate just the MSB by: x & ~(x >> 1)
            let msb := and(x, not(shr(1, x)))
            
            // Count leading zeros to find position
            // Position = 255 - leadingZeros
            // We'll count by checking bit ranges
            
            let pos := 0
            let temp := msb
            
            // Binary search for MSB position (unrolled, branchless using masks)
            // Check if bits 255-128 are set
            let high128 := shr(128, temp)
            let hasHigh128 := iszero(iszero(high128))
            let mask128 := sub(0, hasHigh128)
            pos := or(and(add(pos, 128), mask128), and(pos, not(mask128)))
            temp := or(and(high128, mask128), and(temp, not(mask128)))
            
            // Check if bits 127-64 are set
            let high64 := shr(64, temp)
            let hasHigh64 := iszero(iszero(high64))
            let mask64 := sub(0, hasHigh64)
            pos := or(and(add(pos, 64), mask64), and(pos, not(mask64)))
            temp := or(and(high64, mask64), and(temp, not(mask64)))
            
            // Check if bits 63-32 are set
            let high32 := shr(32, temp)
            let hasHigh32 := iszero(iszero(high32))
            let mask32 := sub(0, hasHigh32)
            pos := or(and(add(pos, 32), mask32), and(pos, not(mask32)))
            temp := or(and(high32, mask32), and(temp, not(mask32)))
            
            // Check if bits 31-16 are set
            let high16 := shr(16, temp)
            let hasHigh16 := iszero(iszero(high16))
            let mask16 := sub(0, hasHigh16)
            pos := or(and(add(pos, 16), mask16), and(pos, not(mask16)))
            temp := or(and(high16, mask16), and(temp, not(mask16)))
            
            // Check if bits 15-8 are set
            let high8 := shr(8, temp)
            let hasHigh8 := iszero(iszero(high8))
            let mask8 := sub(0, hasHigh8)
            pos := or(and(add(pos, 8), mask8), and(pos, not(mask8)))
            temp := or(and(high8, mask8), and(temp, not(mask8)))
            
            // Check if bits 7-4 are set
            let high4 := shr(4, temp)
            let hasHigh4 := iszero(iszero(high4))
            let mask4 := sub(0, hasHigh4)
            pos := or(and(add(pos, 4), mask4), and(pos, not(mask4)))
            temp := or(and(high4, mask4), and(temp, not(mask4)))
            
            // Check if bits 3-2 are set
            let high2 := shr(2, temp)
            let hasHigh2 := iszero(iszero(high2))
            let mask2 := sub(0, hasHigh2)
            pos := or(and(add(pos, 2), mask2), and(pos, not(mask2)))
            temp := or(and(high2, mask2), and(temp, not(mask2)))
            
            // Check if bit 1 is set
            let high1 := shr(1, temp)
            let hasHigh1 := iszero(iszero(high1))
            let mask1 := sub(0, hasHigh1)
            pos := or(and(add(pos, 1), mask1), and(pos, not(mask1)))
            
            result := and(pos, not(zeroMask)) // Set to 0 if x was 0
        }
    }
    
    /**
     * @notice Counts the number of set bits (population count / Hamming weight)
     * @dev Uses parallel bit summing algorithm - no loops, no branches
     *      Strategy: Use masks and shifts to count bits in parallel
     * @param x Input value
     * @return result Number of bits set to 1
     */
    function popCount(uint256 x) internal pure returns (uint256 result) {
        assembly {
            // Parallel bit counting (Hamming Weight algorithm)
            // This counts bits by grouping and summing in parallel
            
            // Step 1: Count bits in pairs
            // Mask: 0x5555...5555 (alternating bits)
            let mask1 := 0x5555555555555555555555555555555555555555555555555555555555555555
            x := add(and(x, mask1), and(shr(1, x), mask1))
            
            // Step 2: Count bits in groups of 2
            // Mask: 0x3333...3333
            let mask2 := 0x3333333333333333333333333333333333333333333333333333333333333333
            x := add(and(x, mask2), and(shr(2, x), mask2))
            
            // Step 3: Count bits in groups of 4
            // Mask: 0x0F0F...0F0F
            let mask3 := 0x0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F0F
            x := add(and(x, mask3), and(shr(4, x), mask3))
            
            // Step 4: Count bits in groups of 8
            // Mask: 0x00FF...00FF
            let mask4 := 0x00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF00FF
            x := add(and(x, mask4), and(shr(8, x), mask4))
            
            // Step 5: Count bits in groups of 16
            // Mask: 0x0000FFFF...0000FFFF
            let mask5 := 0x0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF0000FFFF
            x := add(and(x, mask5), and(shr(16, x), mask5))
            
            // Step 6: Count bits in groups of 32
            // Mask: 0x00000000FFFFFFFF...00000000FFFFFFFF
            let mask6 := 0x00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF00000000FFFFFFFF
            x := add(and(x, mask6), and(shr(32, x), mask6))
            
            // Step 7: Count bits in groups of 64
            // Mask: 0x0000000000000000FFFFFFFFFFFFFFFF... (repeating)
            let mask7 := 0x0000000000000000FFFFFFFFFFFFFFFF0000000000000000FFFFFFFFFFFFFFFF
            x := add(and(x, mask7), and(shr(64, x), mask7))
            
            // Step 8: Final sum for 128-bit groups
            // For 256-bit, we need one more step
            x := add(and(x, 0x00000000000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF), 
                     shr(128, x))
            
            // Result is in the lowest 8 bits (max 256 bits = 256, fits in 8 bits)
            result := and(x, 0xFF)
        }
    }

    /**
     * @notice Finds the position of the least significant bit (LSB)
     * @dev Returns the position of the first set bit (0-255), or 256 if x is 0
     *      Uses the fact that x & -x isolates the LSB
     * @param x Input value
     * @return result Position of LSB, or 256 if no bits set
     */
    function leastSignificantBit(uint256 x) internal pure returns (uint256 result) {
        assembly {
            // If x is 0, return 256 (invalid position)
            let isZero := iszero(x)
            let zeroMask := sub(0, isZero)
            
            // Isolate LSB: x & -x (two's complement)
            // -x = ~x + 1, so x & -x isolates the lowest set bit
            let lsb := and(x, sub(0, x))
            
            // Count trailing zeros = position of LSB
            // Use the same binary search approach as MSB but in reverse
            let pos := 0
            let temp := lsb
            
            // Binary search for LSB position (unrolled, branchless)
            // Check if lower 128 bits are zero
            let low128 := and(temp, 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF)
            let hasLow128 := iszero(iszero(low128))
            let mask128 := sub(0, hasLow128)
            pos := or(and(pos, mask128), and(add(pos, 128), not(mask128)))
            temp := or(and(temp, not(mask128)), and(low128, mask128))
            
            // Check if lower 64 bits are zero
            let low64 := and(temp, 0xFFFFFFFFFFFFFFFF)
            let hasLow64 := iszero(iszero(low64))
            let mask64 := sub(0, hasLow64)
            pos := or(and(pos, mask64), and(add(pos, 64), not(mask64)))
            temp := or(and(temp, not(mask64)), and(low64, mask64))
            
            // Continue with smaller ranges (unrolled, branchless)
            // Check if lower 32 bits are zero
            let low32 := and(temp, 0xFFFFFFFF)
            let hasLow32 := iszero(iszero(low32))
            let mask32 := sub(0, hasLow32)
            pos := or(and(pos, mask32), and(add(pos, 32), not(mask32)))
            temp := or(and(temp, not(mask32)), and(low32, mask32))
            
            // Check if lower 16 bits are zero
            let low16 := and(temp, 0xFFFF)
            let hasLow16 := iszero(iszero(low16))
            let mask16 := sub(0, hasLow16)
            pos := or(and(pos, mask16), and(add(pos, 16), not(mask16)))
            temp := or(and(temp, not(mask16)), and(low16, mask16))
            
            // Check if lower 8 bits are zero
            let low8 := and(temp, 0xFF)
            let hasLow8 := iszero(iszero(low8))
            let mask8 := sub(0, hasLow8)
            pos := or(and(pos, mask8), and(add(pos, 8), not(mask8)))
            temp := or(and(temp, not(mask8)), and(low8, mask8))
            
            // Check if lower 4 bits are zero
            let low4 := and(temp, 0xF)
            let hasLow4 := iszero(iszero(low4))
            let mask4 := sub(0, hasLow4)
            pos := or(and(pos, mask4), and(add(pos, 4), not(mask4)))
            temp := or(and(temp, not(mask4)), and(low4, mask4))
            
            // Check if lower 2 bits are zero
            let low2 := and(temp, 0x3)
            let hasLow2 := iszero(iszero(low2))
            let mask2 := sub(0, hasLow2)
            pos := or(and(pos, mask2), and(add(pos, 2), not(mask2)))
            temp := or(and(temp, not(mask2)), and(low2, mask2))
            
            // Check if bit 0 is set
            let low1 := and(temp, 0x1)
            let hasLow1 := iszero(iszero(low1))
            let mask1 := sub(0, hasLow1)
            pos := or(and(pos, mask1), and(add(pos, 1), not(mask1)))
            
            // If x was 0, set result to 256
            result := or(and(pos, not(zeroMask)), and(256, zeroMask))
        }
    }
}
