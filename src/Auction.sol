//SPX-License-Identifier: GPL-3.0
pragma solidity ^0.8.30;

contract Auction {
    address public owner;
    string public biddingItem;
    uint256 public bidEndTime;
    bool public isBidEnded;
    uint256 highestBiddamount = 0;
    address private higgestBidder;

    address[] private bidders;
    mapping(address => uint256) public bids;

    constructor(uint256 _bidTime, string memory _biddingItem) {
        owner = msg.sender;
        biddingItem = _biddingItem;
        bidEndTime = block.timestamp + _bidTime;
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

    function winner() external view returns (address, uint256) {
        require(isBidEnded, "Auction is still in progress!");
        return (higgestBidder, highestBiddamount);
    }

    function getBidders() external view returns (address[] memory) {
        return bidders;
    }
}
