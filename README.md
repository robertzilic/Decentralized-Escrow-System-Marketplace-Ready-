# Decentralized-Escrow-System-Marketplace-Ready-
Trust-minimized escrow system enabling direct buyer–seller transactions with dispute handling, timeout resolution, and platform fee integration.
# Decentralized Escrow System

## Overview

This project implements a decentralized escrow system designed for marketplace-style transactions between buyers and sellers.

The goal is to minimize trust assumptions by holding funds in a smart contract until predefined conditions are met (delivery confirmation, timeout, or dispute resolution).

Unlike simple escrow examples, this implementation focuses on real-world usage scenarios such as buyer–seller lifecycle, dispute handling, and platform fee management.

---

## Features

- Secure escrow-based payments
- Buyer confirmation release mechanism
- Timeout-based refunds
- Dispute resolution via arbiter
- Platform fee deduction on settlement
- State-machine based contract flow

---

## Architecture

The contract is built around a strict state machine to ensure predictable execution:

- Created → Funded → Delivered → Resolved  
- Funded → Disputed → Resolved  
- Funded → Cancelled (timeout refund)

This prevents invalid or double execution states.

---

## Security Considerations

- Reentrancy protection using `ReentrancyGuard`
- Strict role-based access control (buyer, seller, arbiter)
- State validation before every action
- Prevention of double spending / double execution
- Timeout logic to prevent locked funds

---

## Edge Cases Covered

- Buyer does not confirm delivery (timeout refund)
- Seller does not deliver (dispute or refund path)
- Double function execution attempts
- Invalid state transitions
- Unauthorized access attempts
- Arbiter dispute resolution override

---

## Future Improvements

- ERC20 token support (currently ETH-based)
- Multi-arbiter governance system
- DAO-based dispute resolution
- Frontend integration (React / Next.js)
- Event indexing for off-chain analytics

---

## Tech Stack

- Solidity ^0.8.20
- OpenZeppelin Contracts
- (Optional) Hardhat / Foundry for testing

---

## Author

Built as a portfolio project focused on real-world decentralized marketplace design and smart contract security principles.
