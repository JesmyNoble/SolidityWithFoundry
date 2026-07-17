pragma solidity ^0.8.13;

import {console} from "forge-std/console.sol";

contract EventsFortransactions {
    event eventDeposit(address indexed from, address indexed to, uint256 amount);
    // event Withdraw(address indexed sender, address indexed owner, uint256 amount);

    function emitDepositEvent(address _from, address _to, uint256 amount) public {
        emit eventDeposit(_from, _to, amount);
    }

    function transferMany(address _from, address[] calldata _to, uint256[] calldata amount) public {
        require(_to.length == amount.length, "Arrays length mismatch");
        for (uint256 i = 0; i < _to.length; i++) {
            emit eventDeposit(_from, _to[i], amount[i]);
        }
    }
}
