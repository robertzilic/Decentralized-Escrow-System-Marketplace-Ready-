// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract Escrow is ReentrancyGuard {

    enum State { Created, Funded, Delivered, Disputed, Resolved, Cancelled }

    struct Order {
        address buyer;
        address seller;
        uint256 amount;
        uint256 deadline;
        State state;
    }

    uint256 public platformFee = 250; // 2.5% (basis points)
    address public feeRecipient;
    address public arbiter;

    uint256 public orderCounter;
    mapping(uint256 => Order) public orders;

    event OrderCreated(uint256 indexed orderId, address buyer, address seller, uint256 amount);
    event Funded(uint256 indexed orderId);
    event Delivered(uint256 indexed orderId);
    event Completed(uint256 indexed orderId);
    event Refunded(uint256 indexed orderId);
    event Disputed(uint256 indexed orderId);
    event Resolved(uint256 indexed orderId, bool releasedToSeller);

    modifier onlyBuyer(uint256 _id) {
        require(msg.sender == orders[_id].buyer, "Not buyer");
        _;
    }

    modifier onlySeller(uint256 _id) {
        require(msg.sender == orders[_id].seller, "Not seller");
        _;
    }

    modifier onlyArbiter() {
        require(msg.sender == arbiter, "Not arbiter");
        _;
    }

    constructor(address _feeRecipient, address _arbiter) {
        feeRecipient = _feeRecipient;
        arbiter = _arbiter;
    }

    function createOrder(address _seller, uint256 _duration) external payable {
        require(msg.value > 0, "No funds sent");
        require(_seller != address(0), "Invalid seller");

        orderCounter++;

        orders[orderCounter] = Order({
            buyer: msg.sender,
            seller: _seller,
            amount: msg.value,
            deadline: block.timestamp + _duration,
            state: State.Funded
        });

        emit OrderCreated(orderCounter, msg.sender, _seller, msg.value);
    }

    function confirmDelivery(uint256 _id) external onlyBuyer(_id) nonReentrant {
        Order storage order = orders[_id];
        require(order.state == State.Funded, "Invalid state");

        order.state = State.Delivered;

        _releaseFunds(_id);
    }

    function _releaseFunds(uint256 _id) internal {
        Order storage order = orders[_id];

        uint256 fee = (order.amount * platformFee) / 10000;
        uint256 payout = order.amount - fee;

        order.state = State.Resolved;

        payable(feeRecipient).transfer(fee);
        payable(order.seller).transfer(payout);

        emit Completed(_id);
    }

    function refund(uint256 _id) external onlySeller(_id) nonReentrant {
        Order storage order = orders[_id];
        require(block.timestamp > order.deadline, "Too early");
        require(order.state == State.Funded, "Invalid state");

        order.state = State.Cancelled;

        payable(order.buyer).transfer(order.amount);

        emit Refunded(_id);
    }

    function openDispute(uint256 _id) external {
        Order storage order = orders[_id];
        require(
            msg.sender == order.buyer || msg.sender == order.seller,
            "Not participant"
        );
        require(order.state == State.Funded, "Invalid state");

        order.state = State.Disputed;

        emit Disputed(_id);
    }

    function resolveDispute(uint256 _id, bool releaseToSeller)
        external
        onlyArbiter
        nonReentrant
    {
        Order storage order = orders[_id];
        require(order.state == State.Disputed, "No dispute");

        order.state = State.Resolved;

        if (releaseToSeller) {
            _releaseFunds(_id);
        } else {
            payable(order.buyer).transfer(order.amount);
            emit Refunded(_id);
        }

        emit Resolved(_id, releaseToSeller);
    }
}
