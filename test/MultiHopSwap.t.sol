// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {MultiHopSwap} from "../src/contracts/MultiHopSwap.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MultiHopSwapTest is Test {
    address immutable USER_ADDRESS = 0x59a8E682d0f2C35b3332616911cc8Da59875eA63;
    address immutable USER_WITHOUT_UNISWAP_BALANCE =
        0x70997970C51812dc3A010C7d01b50e0d17dc79C8;
    address immutable ETHEREUM_SWAP_ROUTER =
        0xE592427A0AEce92De3Edee1F18E0157C05861564;
    address immutable TETHER_TOKEN_ADDRESS =
        0xdAC17F958D2ee523a2206206994597C13D831ec7;
    address immutable UNISWAP_TOKEN_ADDRESS =
        0x1f9840a85d5aF5bf1D1762F925BDADdC4201F984;

    MultiHopSwap private multiHopSwap;

    function setUp() public {
        multiHopSwap = new MultiHopSwap(ETHEREUM_SWAP_ROUTER);
    }

    function test_ContractDeployedSuccessfully() public view {
        assert(address(multiHopSwap.swapRouter()) == ETHEREUM_SWAP_ROUTER);
    }

    function test_SwapTokensExactInputFailIfUserWithoutUniswapBalance() public {
        vm.startPrank(USER_WITHOUT_UNISWAP_BALANCE);

        ERC20 uniswap = ERC20(UNISWAP_TOKEN_ADDRESS);
        uint256 uniswapAmount = 50 * 1e18;
        bytes memory path = abi.encodePacked(
            UNISWAP_TOKEN_ADDRESS,
            uint24(3000),
            TETHER_TOKEN_ADDRESS
        );

        assert(uniswap.balanceOf(USER_WITHOUT_UNISWAP_BALANCE) == 0);
        uniswap.approve(address(multiHopSwap), uniswapAmount);

        vm.expectRevert(bytes("STF"));
        multiHopSwap.swapExactInputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniswapAmount,
            0
        );
        vm.stopPrank();
    }

    function test_SwapTokensExactInputFailIfNotApproved() public {
        vm.startPrank(USER_ADDRESS);

        uint256 uniswapAmount = 50 * 1e18;
        bytes memory path = abi.encodePacked(
            UNISWAP_TOKEN_ADDRESS,
            uint24(3000),
            TETHER_TOKEN_ADDRESS
        );

        vm.expectRevert(bytes("STF"));
        multiHopSwap.swapExactInputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniswapAmount,
            0
        );
        vm.stopPrank();
    }

    function test_SwapTokensSuccessfully() public {
        vm.startPrank(USER_ADDRESS);

        ERC20 uniswap = ERC20(UNISWAP_TOKEN_ADDRESS);
        uint256 uniswapAmount = 50 * 1e18;
        uint256 tetherBalanceBefore = ERC20(TETHER_TOKEN_ADDRESS).balanceOf(
            USER_ADDRESS
        );

        assert(uniswap.balanceOf(USER_ADDRESS) >= uniswapAmount);
        bytes memory path = abi.encodePacked(
            UNISWAP_TOKEN_ADDRESS,
            uint24(3000),
            TETHER_TOKEN_ADDRESS
        );

        uniswap.approve(address(multiHopSwap), uniswapAmount);
        multiHopSwap.swapExactInputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniswapAmount,
            0
        );

        assert(
            ERC20(TETHER_TOKEN_ADDRESS).balanceOf(USER_ADDRESS) >
                tetherBalanceBefore
        );

        vm.stopPrank();
    }

    function test_SwapTokensExactOutputFailIfUserWithoutUniswapBalance()
        public
    {
        vm.startPrank(USER_WITHOUT_UNISWAP_BALANCE);

        ERC20 uniswap = ERC20(UNISWAP_TOKEN_ADDRESS);
        uint256 uniswapAmount = 50 * 1e18;
        bytes memory path = abi.encodePacked(
            UNISWAP_TOKEN_ADDRESS,
            uint24(3000),
            TETHER_TOKEN_ADDRESS
        );

        assert(uniswap.balanceOf(USER_WITHOUT_UNISWAP_BALANCE) == 0);
        uniswap.approve(address(multiHopSwap), uniswapAmount);

        vm.expectRevert(bytes("STF"));
        multiHopSwap.swapExactOutputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniswapAmount,
            0
        );
        vm.stopPrank();
    }

    function test_SwapTokensExactOutputFailIfNotApproved() public {
        vm.startPrank(USER_ADDRESS);

        uint256 amountOut = 20 * 1e6; // 20 USDC
        uint256 uniAmountInMax = 50 * 1e18;

        bytes memory path = abi.encodePacked(
            TETHER_TOKEN_ADDRESS,
            uint24(3000),
            UNISWAP_TOKEN_ADDRESS
        );

        vm.expectRevert(bytes("STF"));
        multiHopSwap.swapExactOutputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniAmountInMax,
            amountOut
        );

        vm.stopPrank();
    }

    function test_SwapTokensExactOutputSuccessfully() public {
        vm.startPrank(USER_ADDRESS);

        ERC20 tether = ERC20(TETHER_TOKEN_ADDRESS);
        ERC20 uniswap = ERC20(UNISWAP_TOKEN_ADDRESS);

        uint256 tetherBalanceBefore = tether.balanceOf(USER_ADDRESS);
        uint256 uniswapAmount = 50 * 1e18;
        uint256 amountOut = 20 * 1e6; // 20 USDC

        assert(uniswap.balanceOf(USER_ADDRESS) >= uniswapAmount);
        uniswap.approve(address(multiHopSwap), uniswapAmount);

        bytes memory path = abi.encodePacked(
            TETHER_TOKEN_ADDRESS,
            uint24(3000),
            UNISWAP_TOKEN_ADDRESS
        );

        multiHopSwap.swapExactOutputMultihop(
            UNISWAP_TOKEN_ADDRESS,
            path,
            uniswapAmount,
            amountOut
        );

        assert(
            ERC20(TETHER_TOKEN_ADDRESS).balanceOf(USER_ADDRESS) >
                tetherBalanceBefore
        );

        vm.stopPrank();
    }
}
