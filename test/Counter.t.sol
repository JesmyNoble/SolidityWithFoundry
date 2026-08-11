//run using forge test
// To run specific test -> forge test --match-test test_DepositETH
// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {CounterContract} from "../src/Counter.sol";

contract CounterTest is Test {
    //name of the contract in Counter.sol
    CounterContract public counter;

    //runs before every test function
    function setUp() public {
        counter = new CounterContract();
        counter.setNumber(0);
    }

    //each test should shart with test_ or test.
    function test_Increment() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    //set no: pf runs as 400 in the foundry.toml file
    function testFuzz_SetNumber(uint256 x) public {
        counter.setNumber(x);
        assertEq(counter.number(), x);
    }

    function invariant_totalAmountNotZero() public {
        assert(counter.totalAmountNotZero() >= 0);
    }

    function test_Revert_Decrement() public {
        vm.expectRevert();
        counter.decrement();
        console.log("Current number: ", counter.number());
    }

    function test_Decrement() public {
        counter.setNumber(5);
        counter.decrement();
        assertEq(counter.number(), 4);
        console.log("Current number after decrement: ", counter.number());
    }
}
