 // SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {console} from "forge-std/console.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract DealWithMoneyContract is ReentrancyGuard {
    address payable public owner;
    mapping(address => uint256) public balances;
    uint256 public totalAmout;

    constructor() {
        owner = payable(msg.sender);
    }

    error amountcannotbeZero();
    error amtMismatch();

    event Deposit(address indexed sender, uint256 amount);
    event Withdraw(address indexed sender, address indexed owner, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "YOu are not the owner !!");
        _;
    }

    function deposit() public payable {
        require(msg.value > 0, "You need to send some ether");
        balances[msg.sender] += msg.value;
        totalAmout += msg.value;
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external nonReentrant {
        require(amount <= balances[msg.sender], "Not enough balance");
        balances[msg.sender] -= amount;
        // payable(msg.sender).transfer(amount);
        (bool send, ) = owner.call{value: amount}("");
        require(send, "Transfer failed");
        emit Withdraw(msg.sender, owner, amount);
        totalAmout -= amount;
    }

    function getBalance() public view onlyOwner returns (uint256) {
        console.log("Total amount in contract: ", address(this).balance);
        return totalAmout;
    }

    function setOwner(address payable newOwner) public onlyOwner {
        require(newOwner != address(0), "New owner cannot be the zero address");
        owner = newOwner;
    }

    function throwerror() external pure {
        require(false, "This function always reverts");
    }

    function throwCustomError() external pure {
        revert amtMismatch(); // This will revert with the custom error defined above
    }
}
