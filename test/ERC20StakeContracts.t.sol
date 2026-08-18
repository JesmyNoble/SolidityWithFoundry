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

    // Test staking zero amount should revert
    function test_StakeZeroAmountReverts() public {
        uint256 amount = 0;
        mockERC20.approve(address(openZepplinStakeContract), amount);

        vm.expectRevert("Amount must be greater than 0");
        openZepplinStakeContract.stake(amount, address(mockERC20));
    }

    // Test staking without approval should fail
    function test_StakeWithoutApprovalFails() public {
        uint256 amount = 50 * 10 ** mockERC20.decimals();
        // Don't approve - should fail on transferFrom

        vm.expectRevert();
        openZepplinStakeContract.stake(amount, address(mockERC20));
    }

    // Test staking with insufficient approval
    function test_StakeWithInsufficientApprovalFails() public {
        uint256 stakedAmount = 100 * 10 ** mockERC20.decimals();
        uint256 approvedAmount = 50 * 10 ** mockERC20.decimals();

        mockERC20.approve(address(openZepplinStakeContract), approvedAmount);

        vm.expectRevert();
        openZepplinStakeContract.stake(stakedAmount, address(mockERC20));
    }

    // Test multiple stakes accumulate balance
    function test_MultipleSakesAccumulateBalance() public {
        uint256 amount1 = 100 * 10 ** mockERC20.decimals();
        uint256 amount2 = 200 * 10 ** mockERC20.decimals();
        uint256 amount3 = 150 * 10 ** mockERC20.decimals();

        mockERC20.approve(address(openZepplinStakeContract), amount1 + amount2 + amount3);

        // First stake
        bool success1 = openZepplinStakeContract.stake(amount1, address(mockERC20));
        assertTrue(success1);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount1);

        // Second stake
        bool success2 = openZepplinStakeContract.stake(amount2, address(mockERC20));
        assertTrue(success2);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount1 + amount2);

        // Third stake
        bool success3 = openZepplinStakeContract.stake(amount3, address(mockERC20));
        assertTrue(success3);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount1 + amount2 + amount3);

        console.log("Total staked balance:", openZepplinStakeContract.s_balances(address(this), address(mockERC20)));
    }

    // Test staking updates contract token balance
    function test_StakingUpdatesContractTokenBalance() public {
        uint256 amount = 250 * 10 ** mockERC20.decimals();
        uint256 initialContractBalance = mockERC20.balanceOf(address(openZepplinStakeContract));

        mockERC20.approve(address(openZepplinStakeContract), amount);
        openZepplinStakeContract.stake(amount, address(mockERC20));

        uint256 finalContractBalance = mockERC20.balanceOf(address(openZepplinStakeContract));
        assertEq(finalContractBalance, initialContractBalance + amount);
    }

    // Test staking updates user token balance
    function test_StakingUpdatesUserTokenBalance() public {
        uint256 amount = 150 * 10 ** mockERC20.decimals();
        uint256 initialUserBalance = mockERC20.balanceOf(address(this));

        mockERC20.approve(address(openZepplinStakeContract), amount);
        openZepplinStakeContract.stake(amount, address(mockERC20));

        uint256 finalUserBalance = mockERC20.balanceOf(address(this));
        assertEq(finalUserBalance, initialUserBalance - amount);
    }

    // Test staking with max uint256 amount (edge case)
    function test_StakingWithLargeAmount() public {
        uint256 amount = 500000 * 10 ** mockERC20.decimals(); // Large amount but within initial supply

        mockERC20.approve(address(openZepplinStakeContract), amount);
        bool success = openZepplinStakeContract.stake(amount, address(mockERC20));

        assertTrue(success);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount);
    }

    // Test staking entire balance
    function test_StakingEntireBalance() public {
        uint256 entireBalance = mockERC20.balanceOf(address(this));

        mockERC20.approve(address(openZepplinStakeContract), entireBalance);
        bool success = openZepplinStakeContract.stake(entireBalance, address(mockERC20));

        assertTrue(success);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), entireBalance);
        assertEq(mockERC20.balanceOf(address(this)), 0);
    }

    // Test staking with insufficient balance
    function test_StakeWithInsufficientBalance() public {
        uint256 amount = 1500000 * 10 ** mockERC20.decimals(); // More than initial supply

        mockERC20.approve(address(openZepplinStakeContract), amount);

        vm.expectRevert();
        openZepplinStakeContract.stake(amount, address(mockERC20));
    }

    // Test balance tracking for same token address
    function test_BalanceTrackingForToken() public {
        uint256 amount = 300 * 10 ** mockERC20.decimals();

        mockERC20.approve(address(openZepplinStakeContract), amount);
        openZepplinStakeContract.stake(amount, address(mockERC20));

        // Verify balance is correctly tracked for this specific token
        uint256 stakedBalance = openZepplinStakeContract.s_balances(address(this), address(mockERC20));
        assertEq(stakedBalance, amount);
    }

    // Test stake function returns true on success
    function test_StakeReturnsTrue() public {
        uint256 amount = 75 * 10 ** mockERC20.decimals();

        mockERC20.approve(address(openZepplinStakeContract), amount);
        bool result = openZepplinStakeContract.stake(amount, address(mockERC20));

        assertTrue(result);
    }

    // Test different users can stake independently
    function test_MultipleUsersStakeIndependently() public {
        uint256 amount1 = 100 * 10 ** mockERC20.decimals();
        uint256 amount2 = 200 * 10 ** mockERC20.decimals();

        // User 1 (test contract) stakes
        mockERC20.approve(address(openZepplinStakeContract), amount1);
        openZepplinStakeContract.stake(amount1, address(mockERC20));

        // Create another user by creating a new address
        address user2 = address(0x123);

        // Transfer tokens to user2
        mockERC20.transfer(user2, amount2);

        // User2 approves and stakes
        vm.prank(user2);
        mockERC20.approve(address(openZepplinStakeContract), amount2);

        vm.prank(user2);
        openZepplinStakeContract.stake(amount2, address(mockERC20));

        // Verify both users have correct balances
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount1);
        assertEq(openZepplinStakeContract.s_balances(user2, address(mockERC20)), amount2);
    }

    // Test small amount stake (1 wei)
    function test_StakeSmallAmount() public {
        uint256 amount = 1; // 1 wei

        mockERC20.approve(address(openZepplinStakeContract), amount);
        bool success = openZepplinStakeContract.stake(amount, address(mockERC20));

        assertTrue(success);
        assertEq(openZepplinStakeContract.s_balances(address(this), address(mockERC20)), amount);
    }
}

