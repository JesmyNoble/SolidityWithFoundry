//fuzz, prank, deal, assume, expectRevert, console.log, assertEq, assertFalse

pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {DealWithMoneyContract} from "../src/Project2_DealWithMoney.sol";

contract DealWithMoneyTest is Test {
    DealWithMoneyContract public dealWithMoneyCtrt;
    //owner.call{value: amount}("") sends ETH with empty calldata to the owner address.
    //If the owner address is a contract, Solidity will try to execute:
    //receive() if it exists and the calldata is empty
    //otherwise fallback()

    receive() external payable {}

    function setUp() public {
        dealWithMoneyCtrt = new DealWithMoneyContract();
    }

    function test_DepositETH() public {
        dealWithMoneyCtrt.deposit{value: 1 wei}();
        assertEq(dealWithMoneyCtrt.getBalance(), 1 wei);
    }

    //fuzz testing with deal and assume.
    function test_Fuzz_DepositETH(uint256 x) public {
        vm.assume(x > 0 && x < 1 ether);
        //set the native token (ETH) or ERC20 balance of a specific address [1].
        //Use deal when you need an address to have a specific amount of money, but you do not necessarily want to send transactions as that address right away [1].
        vm.deal(address(this), x);

        console.log("Depositing amount:", address(this).balance);
        console.log("Contract balance before deposit:", address(dealWithMoneyCtrt).balance);

        dealWithMoneyCtrt.deposit{value: x}();
        console.log("Contract balance after deposit:", address(dealWithMoneyCtrt).balance);
        assertEq(dealWithMoneyCtrt.getBalance(), x);
    }

    //fuzz testing with Hoax and assume.
    function test_Fuzz_DepositHoaxETH(uint256 x) public {
        vm.assume(x > 0 && x < 1 ether);
        hoax(address(2), x);
        dealWithMoneyCtrt.deposit{value: x}();
        console.log("Contract balance after deposit:", address(dealWithMoneyCtrt).balance);
            console.log("Contract address of 2  after deposit:", address(2));
               console.log("Contract address of this after deposit:", address(dealWithMoneyCtrt));

        assertEq(dealWithMoneyCtrt.getBalance(), x);
    }
    function test_OwnerWithdraw() public {
        dealWithMoneyCtrt.deposit{value: 1 wei}();
        dealWithMoneyCtrt.withdraw(1 wei);
        assertEq(dealWithMoneyCtrt.getBalance(), 0);
    }

    function test_balanceAfterDeposit() public {
        dealWithMoneyCtrt.deposit{value: 1 wei}();
        uint256 balance = dealWithMoneyCtrt.getBalance();
        console.log("Total amount in contract: ", balance);
        assertEq(balance, 1 wei, "Balance after deposit is not as expected !!!");
    }

    function test_DepositETH_Revert() public {
        vm.expectRevert("You need to send some ether");
        dealWithMoneyCtrt.deposit{value: 0}();
    }

    function test_changeOwner() public {
        console.log("Current owner:", dealWithMoneyCtrt.owner());

        console.log(" New address to set as owner:", address(1));

        dealWithMoneyCtrt.setOwner(payable(address(1)));
        assertEq(dealWithMoneyCtrt.owner(), payable(address(1)), "Owner is not as expected !!!");
    }

    //With Prank.
    function test_ChangeOwnerByforgedOwnerFail() public {
        vm.expectRevert("YOu are not the owner !!");
        vm.prank(address(1));

        dealWithMoneyCtrt.setOwner(payable(address(2)));
    }

    //normal error verifies the require statement in throwerror() function in DealWithMoney.sol file. It will revert with the message "This function always reverts".
    function test_ThrowError() public {
        vm.expectRevert("This function always reverts");
        dealWithMoneyCtrt.throwerror();
    }

    //custom error test. The change is in thowCustomError method in DealWithMoney.sol file. It will revert with the custom error defined in the contract with revert instaed of require   . The test checks  if the custom error is thrown when the throwCustomError function is called.
    //It will be called with amtMistmatch.selector to check if the custom error is thrown when the throwCustomError function is called.
    function test_ThrowCustomError() public {
        vm.expectRevert(DealWithMoneyContract.amtMismatch.selector);
        dealWithMoneyCtrt.throwCustomError();
    }

    function test_setOwner_Reverts_OnZeroAddress() public {
        vm.expectRevert("New owner cannot be the zero address");
        dealWithMoneyCtrt.setOwner(payable(address(0)));
    }

    //test event
    //1. write vm.expectEmit() with bool for the arguments expected or not from the contract.
    //2. tell which Event to be called.
    //3. call the function which trigger the event.
    function test_EmitDepositrEvent() public {
        uint256 amount = 1 wei;
        vm.expectEmit(true, true, false, true); // skip validating the parameter 3 from event
        emit DealWithMoneyContract.Deposit(address(this), amount); // Step2
        dealWithMoneyCtrt.deposit{value: amount}(); //
    }
}
