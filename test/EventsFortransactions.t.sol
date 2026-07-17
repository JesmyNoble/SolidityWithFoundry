pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {EventsFortransactions} from "../src/EventsFortransactions.sol";

contract EventsFortransactionsTest is Test {
    EventsFortransactions public eventsForTransactions;

    function setUp() public {
        eventsForTransactions = new EventsFortransactions();
    }

    function test_EmitDepositEvent() public {
        address from = address(1);
        address to = address(2);
        uint256 amount = 100;

        // Expect the event to be emitted with the specified parameters
        vm.expectEmit(true, true, false, true);
        emit EventsFortransactions.eventDeposit(from, to, amount);

        // Call the function that emits the event
        eventsForTransactions.emitDepositEvent(from, to, amount);
    }

    function test_TransferMany() public {
        address from = address(1);
        //array size as 3
        address[] memory to = new address[](3);
        to[0] = address(2);
        to[1] = address(3);
        to[2] = address(4);

        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 100;
        amounts[1] = 200;
        amounts[2] = 300;

        // Expect the events to be emitted for each transfer
        for (uint256 i = 0; i < to.length; i++) {
            vm.expectEmit(true, true, false, true);
            emit EventsFortransactions.eventDeposit(from, to[i], amounts[i]);
        }

        // Call the function that emits the events
        eventsForTransactions.transferMany(from, to, amounts);
    }
}
