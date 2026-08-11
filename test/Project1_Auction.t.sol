// bidder registration and valid bid placement
// winner selection after auction end
// preventing early auction end
// owner-only access to winner results
// rejecting zero bids
// rejecting lower second bids
// item transfer and owner payment flow
// preventing winner transfer without bids
// preventing endBid() from being called twice

pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {Auction} from "../src/Project1_Auction.sol";

contract AuctionTest is Test {
    Auction public auction;
    address public auctionOwner = address(0xABCD);

    function setUp() public {
        vm.prank(auctionOwner);
        auction = new Auction(60 * 2, "Laptop");
    }

    // Verify that a bidder can be registered and place a valid bid.
    function test_AddBidderAndPlaceBid() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);

        auction.startbidding(bidder1, bidAmount1);

        address[] memory bidderAddress = auction.getBidders();
        assertEq(bidderAddress.length, 1, "Should have exactly one bidder");
        assertEq(bidderAddress[0], bidder1, "Bidder address should match");
    }

    // Check that the highest bidder is returned correctly after the auction ends.
    function test_StartBiddingAndWinnerAfterEndBid() public {
        
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);
        auction.startbidding(bidder1, bidAmount1);

        vm.warp(block.timestamp + 121);
        auction.endBid();

        vm.prank(auctionOwner);
        (address highestBidder, uint256 highestBid) = auction.winner();
        assertEq(highestBidder, bidder1, "Highest bidder should match");
        assertEq(highestBid, bidAmount1, "Highest bid amount should match");
    }

    // Ensure endBid cannot be called before the bidding deadline.
    function test_EndBidRevertsBeforeDeadline() public {
        vm.expectRevert(bytes("Bid ended"));
        auction.endBid();
    }

    // Confirm that only the owner can call winner().
    function test_WinnerNonOwnerReverts() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);
        auction.startbidding(bidder1, bidAmount1);

        vm.warp(block.timestamp + 121);
        auction.endBid();

        vm.prank(address(2));
        vm.expectRevert(bytes("You are not the owner"));
        auction.winner();
    }

    // Test that bids of zero are rejected.
    function test_StartBiddingZeroAmountReverts() public {
        address bidder1 = address(1);
        vm.prank(bidder1);
        auction.addBidders(bidder1);

        vm.expectRevert(bytes("Amount should be greater than 0"));
        auction.startbidding(bidder1, 0);
    }

    // Test that bidding with a lower amount than the previous bid fails.
    function test_StartBiddingLowerAmountReverts() public {
        address bidder1 = address(1);

        vm.prank(bidder1);
        auction.addBidders(bidder1);
        auction.startbidding(bidder1, 100);

        vm.expectRevert(bytes("Amount should be greater than the previous bid amount"));
        auction.startbidding(bidder1, 50);
    }

    // Verify owner can pass the item to the winner and transfer funds after auction ends.
    function test_PassItemAndTransferBidAmountToOwner() public {
        address bidder1 = address(1);
        uint256 bidAmount1 = 100;

        vm.prank(bidder1);
        auction.addBidders(bidder1);
        auction.startbidding(bidder1, bidAmount1);

        vm.warp(block.timestamp + 121);
        auction.endBid();

        vm.deal(address(auction), bidAmount1);

        vm.prank(auctionOwner);
        auction.passItemToWinner();
        assertEq(auction.biddingItemOwner(), bidder1, "Item owner should be the winner");

        vm.prank(auctionOwner);
        auction.transferBidAmountToOwner();
        assertEq(address(auction).balance, 0, "Contract balance should be zero after transfer");
    }

    // Ensure passItemToWinner fails when no bids were placed.
    function test_PassItemRevertsWithoutBids() public {
        vm.warp(block.timestamp + 121);
        auction.endBid();

        vm.expectRevert(bytes("No bids were placed"));
        vm.prank(auctionOwner);
        auction.passItemToWinner();
    }

    // Confirm endBid cannot be called more than once.
    function test_EndBidCannotBeCalledTwice() public {
        vm.warp(block.timestamp + 121);
        auction.endBid();

        vm.expectRevert();
        auction.endBid();
    }
}
