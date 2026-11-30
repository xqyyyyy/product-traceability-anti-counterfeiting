# CSIT5760 Final Project Report — Draft (paste into Word template)

**Project title:** Blockchain-based Product Traceability and Anti-Counterfeiting System  
**Student name:** XIE Qinyan  
**Student ID:** 21314777  
**Instructor:** Pritom Rajkhowa  
**Submission date:** 30 November 2026  
**Repository URL:** github.com/xqyyyyy/product-traceability-anti-counterfeiting  
**Testnet / network:** Ethereum Sepolia (chain ID 11155111)

> Replace deployment/Etherscan placeholders after Sepolia deploy + verify.

## Abstract

Counterfeit goods and fragmented supply-chain records make it hard for consumers and partners to independently audit a product’s origin and movement. This project designs and implements a Solidity smart contract on Ethereum that registers unique products with an immutable metadata hash, records role-authorized lifecycle events under an explicit state machine, and allows anyone to verify off-chain metadata integrity against the on-chain hash. The system uses OpenZeppelin AccessControl for least-privilege roles (Admin, Manufacturer, Processor, Distributor, Retailer). The contract was unit-tested for positive, negative, boundary, and state-transition cases, reviewed for common smart-contract risks, and prepared for deployment and source verification on the Sepolia test network. The prototype deliberately excludes payments, tokens/NFTs, and IoT authentication; blockchain provides tamper-evident shared records rather than proof that source-entered facts are true.

## 1. Project Overview

### 1.1 Project Title

Blockchain-based Product Traceability and Anti-Counterfeiting System

### 1.2 Objectives

| ID | Objective | Success criterion | Result |
|---|---|---|---|
| O1 | Unique product registration with immutable metadata hash | Retrieve by ID; duplicates rejected | Achieved (TC-P01, TC-N02, TC-B01/B02) |
| O2 | Authorized supply-chain event recording | Only correct roles append; events queryable | Achieved (TC-P02, TC-N01/N03) |
| O3 | Enforce valid status transitions | Illegal transitions revert | Achieved (TC-S01–S03) |
| O4 | Consumer verification of records/integrity | History readable; hash compare works | Achieved (TC-P03, TC-B04) |

### 1.3 Background and Motivation

Conventional supply-chain databases are often siloed and controlled by a single organization, limiting independent auditability. Stakeholders include manufacturers, processors, distributors, retailers, and consumers. Blockchain is appropriate because it provides a shared, append-oriented, tamper-evident log with independently verifiable transactions. Detailed metadata may remain off-chain; only a cryptographic hash is anchored on-chain.

### 1.4 Scope and Limitations

**In scope:** product registration, role-based events, lifecycle state machine, history queries, metadata-hash verification, Sepolia deployment/verification, testing, security review.

**Out of scope:** payments/ERC-20/NFT, IoT sensors, physical authentication, commercial SLA, proving initial real-world truthfulness of entered data.

**Assumptions:** admin onboards participants; product identifiers resolve correctly from labels/QR codes; demonstration uses synthetic metadata only.

## 2. System Design

### 2.1 Architecture Overview

Participants → (Remix/Hardhat/MetaMask) → `ProductTraceability` on Sepolia → on-chain IDs/status/events/hash; off-chain JSON/IPFS for detailed metadata.

Single contract combines proposal components: ProductRegistry + SupplyChainTracker + Verification.

### 2.2 User Roles and Access Control

OpenZeppelin `AccessControl`:

- Admin (`DEFAULT_ADMIN_ROLE`): grant/revoke roles
- Manufacturer: `registerProduct`
- Processor: Created → Processed
- Distributor: Processed → Shipped
- Retailer: Shipped → Received → ForSale
- Consumer: read-only

### 2.3 Data and Process Design

**Product:** productId, metadataHash, status, manufacturer, registeredAt, exists  
**SupplyEvent:** fromStatus, toStatus, actor, timestamp, note  
**Lifecycle:** None → Created → Processed → Shipped → Received → ForSale (one step only)

### 2.4 Technology Stack

Solidity 0.8.24; OpenZeppelin Contracts 5.1.0; Hardhat 2.22.x; MetaMask; Sepolia; optional IPFS/Pinata; optional Slither/Remix Analyzer.

## 3. Smart Contract Details

### 3.1 Contract Functionality

`ProductTraceability` provides registration, event recording / status update, product & history getters, and `verifyMetadataHash`.

### 3.2 Interface Description

| Item | Caller / access | Inputs / outputs | State change / event | Revert conditions |
|---|---|---|---|---|
| `registerProduct` | Manufacturer | productId, metadataHash | Creates product; emits ProductRegistered / StatusUpdated / EventRecorded | empty ID; zero hash; duplicate; missing role |
| `recordSupplyChainEvent` | Role for target status | productId, newStatus, note | Updates status; appends history; emits events | not found; invalid transition; wrong role |
| `updateProductStatus` | Same as above | same | same | same |
| `getProduct` | Anyone | productId → fields | none | — |
| `getProductHistory` | Anyone | productId → SupplyEvent[] | none | not found |
| `verifyMetadataHash` | Anyone | productId, hash → bool | none | not found |

### 3.3 Important Implementation Decisions

1. Single contract simplifies Sepolia verification while preserving proposal responsibilities.
2. Custom errors for clearer negative tests and gas-efficient reverts.
3. Metadata hash immutable after registration (integrity, not source truth).
4. No payable/Ether paths — removes reentrancy/value-transfer attack surface for this use case.
5. OpenZeppelin AccessControl instead of hand-rolled roles.

### 3.4 Representative Code Excerpts

See `contracts/ProductTraceability.sol` (registration guards; `_requireValidTransition`; `_requireRoleForTransition`). Full source in Appendix A.

## 4. Deployment on Testnet

### 4.1 Deployment Configuration

| Setting | Value |
|---|---|
| Network | Ethereum Sepolia |
| Chain ID | 11155111 |
| Compiler | 0.8.24 |
| Optimizer | true / 200 runs |
| EVM | cancun |
| Library | OpenZeppelin Contracts 5.1.0 |
| Tool | Hardhat `scripts/deploy.js` |
| Wallet | MetaMask / deployer key via env (not submitted) |

### 4.2 Deployment Information

| Contract | Address | Tx hash / block | Verified URL |
|---|---|---|---|
| ProductTraceability | _fill_ | _fill_ | _fill_ |

### 4.3 Etherscan Verification

Use matching compiler/optimizer/EVM and constructor admin address:

```bash
npx hardhat verify --network sepolia <ADDRESS> <ADMIN>
```

Attach verification screenshot in Appendix E.

## 5. Test Cases and Validation

### 5.1 Testing Environment

Hardhat local network; ethers v6; Chai assertions; Node 22; command: `npx hardhat test`.

### 5.2 Test-Case Summary

| Test ID | Purpose / precondition | Steps / input | Expected / actual | Status |
|---|---|---|---|---|
| TC-P01 | Manufacturer can register | registerProduct | success + events + Created | Pass |
| TC-P02 | Full lifecycle with roles | process→ship→receive→sale | status ForSale; 5 history items | Pass |
| TC-P03 | Hash verify match | verifyMetadataHash(original) | true | Pass |
| TC-N01 | Outsider cannot register | outsider register | AccessControl revert | Pass |
| TC-N02 | Duplicate ID | register twice | ProductAlreadyExists | Pass |
| TC-N03 | Wrong role transition | distributor → Processed | AccessControl revert | Pass |
| TC-N04 | Unknown product update | process missing ID | ProductNotFound | Pass |
| TC-B01 | Empty product ID | ZeroHash id | EmptyProductId | Pass |
| TC-B02 | Zero metadata hash | ZeroHash hash | InvalidMetadataHash | Pass |
| TC-B03 | Verify unknown product | verify missing | ProductNotFound | Pass |
| TC-B04 | Tampered metadata | verify altered JSON hash | false | Pass |
| TC-S01 | Skip Created→Received | retailer skip | InvalidStatusTransition | Pass |
| TC-S02 | Backward transition | Processed→Created | InvalidStatusTransition | Pass |
| TC-S03 | Repeat same status | Processed twice | InvalidStatusTransition | Pass |

### 5.3 Test Evidence

See `tests/test-output.txt` and `screenshots/testing.png` (14 passing).

## 6. Smart Contract Security Audit

### 6.1 Audit Scope and Methodology

Manual review + unit tests + optional Remix/Slither. Scope: access control, validation, transitions, events, absence of Ether handling. See `audit/security-report.md`.

### 6.2 Findings Summary

| ID / severity | Finding and impact | Affected code | Remediation | Status / retest |
|---|---|---|---|---|
| F-01 Medium (design) | Source metadata may be false | register/verify | hash integrity + document limit | Accepted; TC-B04 |
| F-02 Low | Unbounded history gas | histories / getProductHistory | future pagination | Accepted |
| F-03 Info | Admin key concentration | AccessControl admin | multisig later; demo OK | Accepted |
| F-04 Info | timestamp informational only | event timestamps | no financial deadline logic | Accepted |

### 6.3 Manual Security Review

Access control enforced; CEI/reentrancy N/A (no external calls/value); inputs validated; repeated illegal ops revert; state machine explicit; Solidity 0.8 arithmetic; synthetic data only on-chain; Pausable left as future work.

## 7. Conclusion and Future Work

### 7.1 Conclusion

The project delivers a focused, testable traceability contract aligned with the proposal: unique registration, role-gated lifecycle events, consumer hash verification, documented security posture, and Sepolia deployment/verification readiness. Objectives O1–O4 are met by automated tests.

### 7.2 Future Work

- Paginated history / off-chain indexing
- Pausable + multisig admin
- Optional NFT product passport
- Pinata/IPFS CIDs in production metadata workflow
- Lightweight web UI for consumers

## References

[1] OpenZeppelin, “OpenZeppelin Contracts Documentation,” https://docs.openzeppelin.com/contracts/  
[2] Solidity Team, “Solidity Documentation,” https://docs.soliditylang.org/  
[3] IPFS Documentation, “What is IPFS?,” https://docs.ipfs.tech/  
[4] Ethereum.org, “Ethereum Developer Documentation,” https://ethereum.org/developers/  
[5] CSIT5760 Individual Project Guidelines, Academic Year 2026–2027.

## Appendices (point to repo folders)

- A: `contracts/ProductTraceability.sol`
- B: `scripts/deploy.js`, `hardhat.config.js`, `deployment/`
- C: `tests/ProductTraceability.test.js`, `tests/test-output.txt`
- D: `audit/security-report.md`, `audit/tool-output.txt`
- E: Etherscan links + screenshots after deploy
- F: `metadata/product-BATCH-2026-001.json`
