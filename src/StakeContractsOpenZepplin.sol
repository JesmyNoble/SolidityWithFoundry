// IOenZeppelin testing - https://www.youtube.com/watch?v=rhSdYrJ1MiA
pragma solidity ^0.8.13;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

//import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
contract OpenZepplinStakeContract {
    // address mapping to another mapping of the same address where the amount has added multiple times (hitory of transactions)
    mapping(address => mapping(address => uint256)) public s_balances;

    error Transferfailed();

    function stake(uint256 amount, address tokenAddress) external returns (bool success) {
        require(amount > 0, "Amount must be greater than 0");
        //Creates an ERC20 token instance for the provided tokenAddress.
        ERC20 token = ERC20(tokenAddress);
        //transfer from msg.sender to the contract address, the specified amount of tokens. The transferFrom function is part of the ERC20 standard and allows for transferring tokens on behalf of another address, given that the sender has been approved to spend those tokens..
        success = token.transferFrom(msg.sender, address(this), amount);
        s_balances[msg.sender][tokenAddress] += amount;
        if (!success) revert Transferfailed();
        return success;
    }
}
