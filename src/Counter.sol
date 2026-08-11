// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {console} from "forge-std/Test.sol";

contract CounterContract {
    uint256 public number;
    uint256 public totalAmountNotZero = 0;

    function setNumber(uint256 newNumber) public {
        number = newNumber;
    }

    function increment() public {
        number++;

        totalAmountNotZero++;
    }

    function decrement() public {
        number--;

        console.log("Decrementing number to: ", number);
    }
}
