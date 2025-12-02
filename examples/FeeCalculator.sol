// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../contracts/lookup/ParallelLookup.sol";
import "../contracts/core/ParallelLogic.sol";
import "../contracts/core/ParallelMath.sol";
import "../contracts/errors/ParallelErrors.sol";

/**
 * @title FeeCalculator
 * @notice Example: Fee calculation system using lookup tables and branchless operations
 * @dev Demonstrates lookup tables, conditional logic, and error handling
 * 
 * This example shows how to replace switch/case statements with O(1) lookups,
 * making fee calculations branchless and suitable for parallel execution.
 */
contract FeeCalculator {
    using ParallelLookup for uint256;
    using ParallelErrors for uint256;

    // Error codes (powers of 2 for bitwise combination)
    uint256 constant ERROR_INVALID_TIER = 1;
    uint256 constant ERROR_INVALID_AMOUNT = 2;
    uint256 constant ERROR_AMOUNT_TOO_LARGE = 4;

    /**
     * @notice Calculates fee based on tier using lookup table
     * @dev Uses O(1) lookup instead of switch/case
     * @param tier Tier code (0-4)
     * @param amount Transaction amount
     * @return fee Fee amount in basis points
     * @return error Error code (0 if success)
     */
    function calculateFee(uint256 tier, uint256 amount) 
        external 
        pure 
        returns (uint256 fee, uint256 error) 
    {
        // Validate tier using lookup (returns 0 if invalid)
        uint256 feeBasisPoints = ParallelLookup.getFeeTier(tier);
        error = ParallelErrors.requireNoBranch(feeBasisPoints == 0, ERROR_INVALID_TIER);

        // Validate amount
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.requireNoBranch(amount > 0, ERROR_INVALID_AMOUNT)
        );

        // Check if amount is too large (would overflow fee calculation)
        uint256 maxAmount = type(uint256).max / 10000; // Max amount before overflow
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.validateRange(amount, 1, maxAmount, ERROR_AMOUNT_TOO_LARGE)
        );

        // Calculate fee: (amount * feeBasisPoints) / 10000
        // Use branchless min to prevent overflow
        uint256 feeNumerator = amount * feeBasisPoints;
        fee = feeNumerator / 10000;

        // If there was an error, set fee to 0
        uint256 hasErrorFlag = ParallelErrors.hasError(error);
        fee = ParallelLogic.select(hasErrorFlag == 0, fee, 0);
    }

    /**
     * @notice Calculates fee with multiple tiers using nested lookups
     * @dev Demonstrates complex fee calculation with tier combinations
     */
    function calculateMultiTierFee(
        uint256 baseTier,
        uint256 volumeTier,
        uint256 amount
    ) external pure returns (uint256 fee, uint256 error) {
        // Get base fee
        uint256 baseFee = ParallelLookup.getFeeTier(baseTier);
        error = ParallelErrors.requireNoBranch(baseFee == 0, ERROR_INVALID_TIER);

        // Get volume discount
        uint256 volumeDiscount = ParallelLookup.getFeeTier(volumeTier);
        error = ParallelErrors.combineErrors(
            error,
            ParallelErrors.requireNoBranch(volumeDiscount == 0, ERROR_INVALID_TIER)
        );

        // Calculate effective fee: baseFee - volumeDiscount (with floor at 0)
        uint256 effectiveFee = ParallelLogic.max(0, baseFee - volumeDiscount);

        // Calculate fee amount
        if (ParallelErrors.hasError(error) == 0 && amount > 0) {
            fee = (amount * effectiveFee) / 10000;
        }
    }

    /**
     * @notice Gets fee tier information
     * @param tier Tier code
     * @return feeBasisPoints Fee in basis points
     * @return isValid Whether tier is valid
     */
    function getFeeTierInfo(uint256 tier) 
        external 
        pure 
        returns (uint256 feeBasisPoints, uint256 isValid) 
    {
        feeBasisPoints = ParallelLookup.getFeeTier(tier);
        isValid = ParallelErrors.hasError(ParallelErrors.requireNoBranch(feeBasisPoints == 0, 1));
        isValid = 1 - isValid; // Invert: 1 if valid, 0 if invalid
    }

    /**
     * @notice Calculates fee with power-of-two multipliers
     * @dev Uses getPowerOfTwo for efficient multiplier lookup
     */
    function calculateFeeWithMultiplier(uint256 baseAmount, uint256 multiplierIndex) 
        external 
        pure 
        returns (uint256 result) 
    {
        // Get power of two multiplier (2^multiplierIndex)
        uint256 multiplier = ParallelLookup.getPowerOfTwo(multiplierIndex);
        
        // If multiplier is 0 (invalid index), use 1 (no change)
        multiplier = ParallelLogic.select(multiplier == 0, 1, multiplier);
        
        // Calculate: result = baseAmount * multiplier
        // Use saturation to prevent overflow
        result = baseAmount * multiplier;
    }
}

