//MocERC20
// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {OpenZepplinStakeContract} from "../src/StakeContractsOpenZepplin.sol";
import {MocERC20} from "./Mocks/MocksERC20.sol";
import "forge-std/console.sol";

contract StakeComntractTest is Test {
    OpenZepplinStakeContract public openZepplinStakeContract;
    MocERC20 public mockERC20;

    function setUp() public {
        openZepplinStakeContract = new OpenZepplinStakeContract();
        mockERC20 = new MocERC20();
    }

    //imported ERC20 token from openzepplin .sol file and created a mockERC20 token to test the stake function.
    //   The test checks if the stake function works correctly by approving the staking contract to spend the specified amount of tokens, calling the stake function, and asserting that the transaction was successful and that the staked balance is updated correctly.

    function test_Stake(uint256 amount) public {
        // Fuzzing test for stake function
        amount = 100 * 10 ** mockERC20.decimals();
        // approve the spender to use the amount for any transactions. Check notePad ++
        // approve authorizes the staking contract to spend your tokens.
        //    It is required before transferFrom can move tokens into the stake contract.
        mockERC20.approve(address(openZepplinStakeContract), amount);
        bool success = openZepplinStakeContract.stake(amount, address(mockERC20));
        assertTrue(success);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount);
        console.log("Staked amount:", openZepplinStakeContract.s_balances(address(this), address(mockERC20)));
        console.log("MockERC20 balance of contract:", mockERC20.balanceOf(address(openZepplinStakeContract)));
        console.log("Balance of contract:", address(this).balance); // to check the balance of the contract
    }

    function test_ApproverIsTokenHolder() public {
        uint256 amount = 100 * 10 ** mockERC20.decimals();
        console.log("MockERC20 balance of contract:", mockERC20.balanceOf(address(openZepplinStakeContract)));

        // The test contract must own enough tokens before approval
        assertGe(mockERC20.balanceOf(address(this)), amount);
        //mocERC20 act as owner to give amount
        //openZepplinStakeContract gets the approval to spend the amount of tokens from the owner (mocERC20) to stake the tokens.
        mockERC20.approve(address(openZepplinStakeContract), amount);

        // Check the allowance was set by the approver
        assertEq(mockERC20.allowance(address(this), address(openZepplinStakeContract)), amount);

        // The approver is also the token holder for this test
        assertEq(mockERC20.balanceOf(address(this)), 1000000e18);
    }
}

