// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {CounterContract} from "../src/Counter.sol";

contract CounterScript is Script {
    CounterContract public counter;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        counter = new CounterContract();

        vm.stopBroadcast();
    }
}
