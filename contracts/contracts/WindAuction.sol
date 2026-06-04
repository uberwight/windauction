// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// WindAuction — USDC English auction
contract WindAuction {
    address public owner;
    string  public itemName;
    address public highestBidder;
    uint256 public highestBid;
    uint256 public endTime;
    bool    public ended;
    mapping(address => uint256) public pendingReturn;
    event BidPlaced(address indexed bidder, uint256 amount);
    event AuctionEnded(address indexed winner, uint256 amount);
    constructor() { owner = msg.sender; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function startAuction(string calldata item, uint256 duration) external onlyOwner {
        itemName = item;
        endTime  = block.timestamp + duration;
        highestBidder = address(0);
        highestBid = 0;
        ended = false;
    }
    function bid() external payable {
        require(block.timestamp < endTime, "Auction ended");
        require(msg.value > highestBid, "Bid too low");
        if (highestBidder != address(0)) pendingReturn[highestBidder] += highestBid;
        highestBidder = msg.sender;
        highestBid    = msg.value;
        emit BidPlaced(msg.sender, msg.value);
    }
    function finalize() external onlyOwner {
        require(block.timestamp >= endTime, "Not ended");
        require(!ended, "Already finalized");
        ended = true;
        if (highestBidder != address(0)) payable(owner).transfer(highestBid);
        emit AuctionEnded(highestBidder, highestBid);
    }
    function withdraw() external {
        uint256 amt = pendingReturn[msg.sender];
        require(amt > 0, "Nothing to withdraw");
        pendingReturn[msg.sender] = 0;
        payable(msg.sender).transfer(amt);
    }
}