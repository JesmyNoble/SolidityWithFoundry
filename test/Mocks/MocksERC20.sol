// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MocERC20 is ERC20 {
    constructor() ERC20("MockERC20", "MERC20") {
        //   _mint(msg.sender, 1000000 * 10 ** decimals());
        _mint(msg.sender, 1000000e18); // Mint 1,000,000 tokens with 18 decimals to the deployer
    }
}
