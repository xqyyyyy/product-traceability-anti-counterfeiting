# Blockchain-based Product Traceability and Anti-Counterfeiting System

**Course:** CSIT5760 Blockchain and Smart Contracts  
**Student:** XIE Qinyan  
**Student ID:** 21314777  
**Network:** Ethereum Sepolia (chain ID 11155111)

## Summary

This project implements a Solidity smart contract that lets authorized supply-chain participants register products and append lifecycle events, while any consumer can read history and verify an off-chain metadata hash against the immutable on-chain hash.

Blockchain is used for shared, tamper-evident records across organizational boundaries—not as a proof that source-entered facts are inherently true.

## Software Prerequisites

- Node.js 18+ (tested with Node 22)
- npm 9+
- MetaMask (for Sepolia interaction)
- Sepolia ETH from a public faucet
- Optional: Etherscan API key for automated verification
- Optional: Slither or Remix Static Analysis

## Installation

```bash
npm install
```

Copy `.env.example` to `.env` only when deploying to Sepolia. **Never commit private keys.**

## Compilation

```bash
npm run compile
```

Compiler settings (must match deployment/verification):

- Solidity `0.8.24`
- Optimizer enabled, `runs: 200`
- EVM version: `cancun`
- OpenZeppelin Contracts `5.1.0`

## Testing

```bash
npm test
```

Coverage includes:

- Positive registration and full lifecycle
- Unauthorized calls and duplicate IDs
- Empty ID / zero hash / unknown product boundaries
- Illegal and repeated state transitions
- Metadata hash match / mismatch

## Local Deployment

```bash
npx hardhat node
# other terminal
npm run deploy:localhost
```

## Sepolia Deployment

1. Fund a test wallet with Sepolia ETH.
2. Set `SEPOLIA_RPC_URL`, `PRIVATE_KEY`, and optionally `ETHERSCAN_API_KEY` in `.env`.
3. Deploy:

```bash
npm run deploy:sepolia
```

4. Record outputs into `deployment/deployment-information.txt`.
5. Verify:

```bash
npx hardhat verify --network sepolia <CONTRACT_ADDRESS> <ADMIN_ADDRESS>
```

### Deployed Addresses

| Item | Value |
|---|---|
| Contract | `ProductTraceability` |
| Address | `0xC95a80d0ED1a8eC8dd2327D945848eFD958dCd97` |
| Deployer | `0x6DA6cBE1AC322bBca863739CEE1271D287c64278` |
| Deploy tx | `0x957ae14c174687ec49069664a0b249d80780ef33993d1eaa1cfa03193e13bb6c` |
| Block | `12241154` |
| Etherscan | https://sepolia.etherscan.io/address/0xC95a80d0ED1a8eC8dd2327D945848eFD958dCd97 |
| Verified | Exact Match — https://sepolia.etherscan.io/address/0xC95a80d0ED1a8eC8dd2327D945848eFD958dCd97#code |

## External Libraries

| Library | Version | Use |
|---|---|---|
| `@openzeppelin/contracts` | 5.1.0 | `AccessControl` role management |
| `hardhat` / `@nomicfoundation/hardhat-toolbox` | 2.22.x / 5.x | Compile, test, deploy |

## Roles and Account Assumptions

| Role | Capability |
|---|---|
| `DEFAULT_ADMIN_ROLE` | Grant/revoke participant roles |
| `MANUFACTURER_ROLE` | `registerProduct` |
| `PROCESSOR_ROLE` | `Created → Processed` |
| `DISTRIBUTOR_ROLE` | `Processed → Shipped` |
| `RETAILER_ROLE` | `Shipped → Received → ForSale` |
| Consumer (any address) | Read-only: `getProduct`, `getProductHistory`, `verifyMetadataHash` |

The deploy script grants all operational roles to the deployer for convenient demo use. In a realistic deployment, assign distinct addresses.

## Contract Interaction (Hardhat console / Remix)

```bash
npx hardhat console --network sepolia
```

Example flow:

```js
const c = await ethers.getContractAt("ProductTraceability", "<ADDRESS>");
const productId = ethers.id("BATCH-2026-001");
const metadataHash = ethers.keccak256(ethers.toUtf8Bytes(/* exact metadata bytes */));
await c.registerProduct(productId, metadataHash);
await c.recordSupplyChainEvent(productId, 2, "Processed"); // Processed
await c.getProduct(productId);
await c.verifyMetadataHash(productId, metadataHash);
```

Compute hash for the sample file:

```bash
npx hardhat run scripts/compute-metadata-hash.js
```

## Off-chain Metadata / IPFS

Sample metadata: `metadata/product-BATCH-2026-001.json` (synthetic demo data only).  
Optional workflow: upload JSON to Pinata/IPFS, keep the CID in the JSON or docs, and store `keccak256(fileBytes)` on-chain.

## Known Limitations

- Does not prove real-world product authenticity or honest source data
- No payments, ERC-20, or NFTs
- No IoT / physical anti-counterfeit hardware
- Product history array is unbounded (prototype risk)
- Admin key is centralized

## Security Considerations

See `audit/security-report.md`. Summary controls:

- Role-based authorization via OpenZeppelin AccessControl
- Unique product IDs; reject empty ID / zero hash
- Explicit lifecycle state machine
- Immutable metadata hash for integrity checks
- No Ether handling paths (no reentrancy sink)

## Project Layout

```
contracts/ProductTraceability.sol
tests/ProductTraceability.test.js
scripts/deploy.js
scripts/compute-metadata-hash.js
metadata/
deployment/
audit/
screenshots/
README.md
```

## Academic Integrity Note

OpenZeppelin Contracts are third-party libraries and are acknowledged above. This project uses them for access control; custom logic covers product registry, transitions, history, and hash verification.
