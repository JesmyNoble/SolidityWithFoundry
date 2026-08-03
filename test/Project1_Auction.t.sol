pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {Auction} from "../src/Project1_Auction.sol";

contract AuctionTest is Test {
    Auction public auction;

    function setUp() public {
        auction = new Auction(block.timestamp + 60 * 2, "Laptop");
    }

    function test_PlaceBid() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);

        auction.startbidding(bidder1, bidAmount1);
        address[] memory bidderaddress = auction.getBidders();
        assertEq(bidderaddress[0], bidder1, "Bidder address should match");
    }

    function test_startBidding() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);

        auction.startbidding(bidder1, bidAmount1);
        (address highestBidder, uint256 highestBid) = auction.winner();
        assertEq(highestBidder, bidder1, "Highest bidder should match");
        assertEq(highestBid, bidAmount1, "Highest bid amount should match");
    }

    function test_endBid() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);
        auction.startbidding(bidder1, bidAmount1);

        address bidder2 = address(2);
        uint256 bidAmount2 = 150;
        vm.prank(bidder2);
        auction.addBidders(bidder2);
        auction.startbidding(bidder2, bidAmount2);
        // Fast forward time to end the bidding
        vm.warp(block.timestamp + 60 * 3);
        skip(200);

        auction.endBid();
        (address highestBidder, uint256 highestBid) = auction.winner();
        console.log("Highest Bidder:", highestBidder);
        console.log("Highest Bid Amount:", highestBid);
        assertEq(highestBidder, bidder2, "Highest bidder should match");
        assertEq(highestBid, bidAmount2, "Highest bid amount should match");
    }
}
