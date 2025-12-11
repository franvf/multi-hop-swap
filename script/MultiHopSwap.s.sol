// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {MultiHopSwap} from "../src/contracts/MultiHopSwap.sol";

contract MultiHopSwapScript is Script {
    MultiHopSwap public multiHopSwap;
    address immutable ETHEREUM_SWAP_ROUTER =
        0xE592427A0AEce92De3Edee1F18E0157C05861564;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        multiHopSwap = new MultiHopSwap(ETHEREUM_SWAP_ROUTER);

        vm.stopBroadcast();
    }
}
