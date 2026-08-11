//SPX-License-Identifier: GPL-3.0
pragma solidity ^0.8.30;

contract Auction {
    address public owner;
    address public biddingItemOwner;
    string public biddingItem;
    uint256 public bidEndTime;
    bool public isBidEnded;
    uint256 highestBiddamount = 0;
    address private higgestBidder;

    address[] private bidders;
    mapping(address => uint256) public bids;

    constructor(uint256 _bidTime, string memory _biddingItem) {
        owner = msg.sender;
        biddingItemOwner = msg.sender;
        biddingItem = _biddingItem;
        bidEndTime = block.timestamp + _bidTime;
    }
    modifier onlyOwner() {
        require(msg.sender == owner, "You are not the owner");
        _;
    }

    function addBidders(address _bidder) external {
        require(owner != _bidder, "Owner should not be the bidder");
        bidders.push(_bidder);
        bids[_bidder] = 0;
    }

    function startbidding(address _bidder, uint256 _amount) external {
        require(block.timestamp <= bidEndTime, "Bidding is ended!");
        require(_amount > 0, "Amount should be greater than 0");
        require(_amount > bids[_bidder], "Amount should be greater than the previous bid amount");
        bids[_bidder] = _amount;
        if (highestBiddamount < _amount) {
            highestBiddamount = _amount;
            higgestBidder = _bidder;
        }
    }

    function endBid() external {
        require(block.timestamp >= bidEndTime, "Bid ended");
        require(isBidEnded != true);
        isBidEnded = true;
    }

    function winner() external view onlyOwner returns (address, uint256) {
        require(isBidEnded, "Auction is still in progress!");
        return (higgestBidder, highestBiddamount);
    }

    function passItemToWinner() external onlyOwner {
        require(isBidEnded, "Auction is still in progress!");
        require(higgestBidder != address(0), "No bids were placed");
        require(address(this).balance >= highestBiddamount, "You are not the highest bidder");
        biddingItemOwner = higgestBidder;
    }

    function transferBidAmountToOwner() external onlyOwner {
        require(isBidEnded, "Auction is still in progress!");
        require(address(this).balance >= highestBiddamount, "You are not the highest bidder");
        (bool success,) = owner.call{value: highestBiddamount}("");
        require(success, "Transfer failed");
        require(address(this).balance == 0, "Contract balance should be zero after transfer");
    }

    function getBidders() external view returns (address[] memory) {
        return bidders;
    }
}
