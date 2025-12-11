//SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@uniswap/v3-periphery/contracts/interfaces/ISwapRouter.sol";
import "@uniswap/v3-periphery/contracts/libraries/TransferHelper.sol";

contract MultiHopSwap {
    ISwapRouter public immutable swapRouter;

    constructor(address _swapRouter) {
        swapRouter = ISwapRouter(_swapRouter);
    }

    function swapExactInputMultihop(
        address tokenIn,
        bytes calldata path,
        uint256 amountIn,
        uint256 amountOutMin
    ) external returns (uint256 amountOut) {
        TransferHelper.safeTransferFrom(
            tokenIn,
            msg.sender,
            address(this),
            amountIn
        );

        TransferHelper.safeApprove(tokenIn, address(swapRouter), amountIn);

        ISwapRouter.ExactInputParams memory params = ISwapRouter
            .ExactInputParams({
                path: path,
                recipient: msg.sender,
                deadline: block.timestamp + 60 * 20, // 20 minutes from now
                amountIn: amountIn,
                amountOutMinimum: amountOutMin
            });

        amountOut = swapRouter.exactInput(params);
    }

    function swapExactOutputMultihop(
        address tokenIn,
        bytes calldata path,
        uint256 amountInMax,
        uint256 amountOut
    ) external returns (uint256 amountIn) {
        TransferHelper.safeTransferFrom(
            tokenIn,
            msg.sender,
            address(this),
            amountInMax
        );

        TransferHelper.safeApprove(tokenIn, address(swapRouter), amountInMax);

        ISwapRouter.ExactOutputParams memory params = ISwapRouter
            .ExactOutputParams({
                path: path,
                recipient: msg.sender,
                deadline: block.timestamp,
                amountOut: amountOut,
                amountInMaximum: amountInMax
            });

        amountIn = swapRouter.exactOutput(params);

        if (amountIn < amountInMax) {
            TransferHelper.safeApprove(tokenIn, address(swapRouter), 0);
            TransferHelper.safeTransfer(
                tokenIn,
                msg.sender,
                amountInMax - amountIn
            );
        }
    }
}
