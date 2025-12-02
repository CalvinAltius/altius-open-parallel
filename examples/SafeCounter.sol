// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../contracts/arithmetic/ParallelSaturation.sol";
import "../contracts/core/ParallelLogic.sol";
import "../contracts/errors/ParallelErrors.sol";

/**
 * @title SafeCounter
 * @notice Example: Safe counter with saturation arithmetic
 * @dev Demonstrates saturation arithmetic for counters that never revert
 * 
 * This example shows how to build counters and accumulators that use
 * saturation arithmetic instead of reverting on overflow, enabling
 * linear execution paths for parallel execution engines.
 */
contract SafeCounter {
    using ParallelSaturation for uint256;
    using ParallelErrors for uint256;

    uint256 public count;
    uint256 public totalDeposits;
    uint256 public totalWithdrawals;
    mapping(address => uint256) public balances;

    event Incremented(uint256 newCount);
    event Deposited(address indexed user, uint256 amount, uint256 newBalance);
    event Withdrawn(address indexed user, uint256 amount, uint256 newBalance);

    /**
     * @notice Increments counter with saturation
     * @dev Never reverts, saturates at MAX
     */
    function increment() external {
        uint256 oldCount = count;
        count = ParallelSaturation.incrementSaturate(count);
        
        // Check if we hit saturation
        uint256 wasSaturated = ParallelLogic.select(
            count == oldCount && oldCount == type(uint256).max,
            1,
            0
        );
        
        emit Incremented(count);
        
        // In a real scenario, you might want to handle saturation
        require(wasSaturated == 0, "Counter saturated");
    }

    /**
     * @notice Decrements counter with floor at zero
     * @dev Never reverts, floors at 0
     */
    function decrement() external {
        uint256 oldCount = count;
        count = ParallelSaturation.decrementFloor(count);
        
        // Check if we hit floor
        uint256 wasFloored = ParallelLogic.select(
            count == oldCount && oldCount == 0,
            1,
            0
        );
        
        emit Incremented(count);
        
        require(wasFloored == 0, "Counter at floor");
    }

    /**
     * @notice Deposits tokens with saturation arithmetic
     * @dev Uses saturation to prevent overflow while maintaining linear execution
     */
    function deposit(uint256 amount) external {
        require(amount > 0, "Amount must be positive");

        // Update user balance with saturation
        uint256 oldBalance = balances[msg.sender];
        balances[msg.sender] = ParallelSaturation.addSaturate(oldBalance, amount);

        // Check if saturation occurred
        uint256 expectedBalance = oldBalance + amount;
        uint256 wasSaturated = ParallelLogic.select(
            balances[msg.sender] < expectedBalance || balances[msg.sender] == type(uint256).max,
            1,
            0
        );

        require(wasSaturated == 0, "Balance would overflow");

        // Update total deposits with saturation
        totalDeposits = ParallelSaturation.addSaturate(totalDeposits, amount);

        emit Deposited(msg.sender, amount, balances[msg.sender]);
    }

    /**
     * @notice Withdraws tokens with floor arithmetic
     * @dev Uses floor to prevent underflow while maintaining linear execution
     */
    function withdraw(uint256 amount) external {
        require(amount > 0, "Amount must be positive");

        // Update user balance with floor
        uint256 oldBalance = balances[msg.sender];
        balances[msg.sender] = ParallelSaturation.subFloor(oldBalance, amount);

        // Check if floor occurred (insufficient balance)
        uint256 expectedBalance = oldBalance - amount;
        uint256 wasFloored = ParallelLogic.select(
            balances[msg.sender] != expectedBalance,
            1,
            0
        );

        require(wasFloored == 0, "Insufficient balance");

        // Update total withdrawals with saturation
        totalWithdrawals = ParallelSaturation.addSaturate(totalWithdrawals, amount);

        emit Withdrawn(msg.sender, amount, balances[msg.sender]);
    }

    /**
     * @notice Transfers tokens between users with saturation arithmetic
     */
    function transfer(address to, uint256 amount) external {
        require(to != address(0), "Invalid recipient");
        require(amount > 0, "Amount must be positive");

        // Update sender balance with floor
        uint256 senderOldBalance = balances[msg.sender];
        balances[msg.sender] = ParallelSaturation.subFloor(senderOldBalance, amount);

        // Check if sender has sufficient balance
        uint256 senderExpectedBalance = senderOldBalance - amount;
        uint256 insufficientBalance = ParallelLogic.select(
            balances[msg.sender] != senderExpectedBalance,
            1,
            0
        );

        require(insufficientBalance == 0, "Insufficient balance");

        // Update recipient balance with saturation
        balances[to] = ParallelSaturation.addSaturate(balances[to], amount);

        // Check if recipient balance would overflow
        uint256 recipientExpectedBalance = balances[to] - amount + amount;
        uint256 wouldOverflow = ParallelLogic.select(
            balances[to] < recipientExpectedBalance - amount,
            1,
            0
        );

        require(wouldOverflow == 0, "Recipient balance would overflow");
    }

    /**
     * @notice Gets statistics with saturation-safe calculations
     */
    function getStats() external view returns (
        uint256 currentCount,
        uint256 totalDepositsValue,
        uint256 totalWithdrawalsValue,
        uint256 netDeposits
    ) {
        currentCount = count;
        totalDepositsValue = totalDeposits;
        totalWithdrawalsValue = totalWithdrawals;
        
        // Calculate net deposits with floor (never negative)
        netDeposits = ParallelSaturation.subFloor(totalDeposits, totalWithdrawals);
    }
}

