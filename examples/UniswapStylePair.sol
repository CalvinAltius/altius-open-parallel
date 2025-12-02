// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../contracts/core/ParallelAddress.sol";
import "../contracts/core/ParallelLogic.sol";
import "../contracts/arithmetic/ParallelSaturation.sol";

/**
 * @title UniswapStylePair
 * @notice Example: Uniswap-style pair contract using branchless operations
 * @dev Demonstrates address sorting, conditional logic, and saturation arithmetic
 * 
 * This example shows how OpenParallel libraries enable branchless pair creation,
 * which is critical for deterministic pair addresses and parallel execution analysis.
 */
contract UniswapStylePair {
    using ParallelAddress for address;
    using ParallelSaturation for uint256;

    struct Pair {
        address token0;
        address token1;
        uint256 reserve0;
        uint256 reserve1;
        uint256 totalSupply;
    }

    mapping(address => mapping(address => Pair)) public pairs;
    mapping(address => uint256) public balances;

    event PairCreated(address indexed token0, address indexed token1, address pair);

    /**
     * @notice Creates a new pair with branchless address sorting
     * @dev Uses ParallelAddress.sortAddresses to ensure deterministic pair addresses
     *      This eliminates branching and makes the execution path predictable
     */
    function createPair(address tokenA, address tokenB) external returns (address pairAddress) {
        require(tokenA != tokenB, "Identical addresses");
        require(tokenA != address(0) && tokenB != address(0), "Zero address");

        // Branchless address sorting - critical for deterministic pair addresses
        (address token0, address token1) = ParallelAddress.sortAddresses(tokenA, tokenB);

        // Check if pair already exists (using branchless equality check)
        uint256 pairExists = ParallelAddress.areEqual(
            pairs[token0][token1].token0,
            token0
        );

        // Branchless require: if pair exists, this will be non-zero
        require(pairExists == 0, "Pair exists");

        // Create new pair
        pairs[token0][token1] = Pair({
            token0: token0,
            token1: token1,
            reserve0: 0,
            reserve1: 0,
            totalSupply: 0
        });

        // Calculate deterministic pair address (simplified example)
        pairAddress = address(uint160(uint256(keccak256(abi.encodePacked(token0, token1)))));

        emit PairCreated(token0, token1, pairAddress);
    }

    /**
     * @notice Adds liquidity with branchless operations
     * @dev Uses saturation arithmetic to prevent overflow
     */
    function addLiquidity(
        address tokenA,
        address tokenB,
        uint256 amountA,
        uint256 amountB
    ) external returns (uint256 liquidity) {
        // Sort addresses branchlessly
        (address token0, address token1) = ParallelAddress.sortAddresses(tokenA, tokenB);
        
        // Select amounts based on token order (branchless)
        uint256 amount0 = ParallelLogic.select(
            tokenA == token0,
            amountA,
            amountB
        );
        uint256 amount1 = ParallelLogic.select(
            tokenA == token0,
            amountB,
            amountA
        );

        Pair storage pair = pairs[token0][token1];
        require(pair.token0 != address(0), "Pair does not exist");

        // Calculate liquidity using saturation arithmetic
        if (pair.totalSupply == 0) {
            // First liquidity provision
            liquidity = ParallelLogic.min(amount0, amount1);
        } else {
            // Calculate proportional liquidity (simplified)
            uint256 liquidity0 = (amount0 * pair.totalSupply) / pair.reserve0;
            uint256 liquidity1 = (amount1 * pair.totalSupply) / pair.reserve1;
            liquidity = ParallelLogic.min(liquidity0, liquidity1);
        }

        // Update reserves with saturation (never overflows)
        pair.reserve0 = ParallelSaturation.addSaturate(pair.reserve0, amount0);
        pair.reserve1 = ParallelSaturation.addSaturate(pair.reserve1, amount1);
        pair.totalSupply = ParallelSaturation.addSaturate(pair.totalSupply, liquidity);

        balances[msg.sender] = ParallelSaturation.addSaturate(balances[msg.sender], liquidity);
    }

    /**
     * @notice Swaps tokens with branchless amount selection
     */
    function swap(
        address tokenIn,
        address tokenOut,
        uint256 amountIn
    ) external returns (uint256 amountOut) {
        (address token0, address token1) = ParallelAddress.sortAddresses(tokenIn, tokenOut);
        
        Pair storage pair = pairs[token0][token1];
        require(pair.token0 != address(0), "Pair does not exist");

        // Select reserves based on token order (branchless)
        uint256 reserveIn = ParallelLogic.select(
            tokenIn == token0,
            pair.reserve0,
            pair.reserve1
        );
        uint256 reserveOut = ParallelLogic.select(
            tokenIn == token0,
            pair.reserve1,
            pair.reserve0
        );

        // Simplified constant product formula: amountOut = (amountIn * reserveOut) / reserveIn
        amountOut = (amountIn * reserveOut) / reserveIn;

        // Update reserves with saturation
        reserveIn = ParallelSaturation.addSaturate(reserveIn, amountIn);
        reserveOut = ParallelSaturation.subFloor(reserveOut, amountOut);

        // Update pair reserves (branchless selection)
        pair.reserve0 = ParallelLogic.select(
            tokenIn == token0,
            reserveIn,
            reserveOut
        );
        pair.reserve1 = ParallelLogic.select(
            tokenIn == token0,
            reserveOut,
            reserveIn
        );
    }

    /**
     * @notice Gets pair info with branchless operations
     */
    function getPair(address tokenA, address tokenB) 
        external 
        view 
        returns (address token0, address token1, uint256 reserve0, uint256 reserve1) 
    {
        (token0, token1) = ParallelAddress.sortAddresses(tokenA, tokenB);
        Pair memory pair = pairs[token0][token1];
        reserve0 = pair.reserve0;
        reserve1 = pair.reserve1;
    }
}

