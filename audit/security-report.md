# Smart Contract Security Report

**Project:** Blockchain-based Product Traceability and Anti-Counterfeiting System  
**Contract:** `ProductTraceability.sol`  
**Student:** XIE Qinyan (21314777)  
**Tools considered:** Hardhat tests, Remix Static Analysis / Slither (optional), manual review  
**Compiler:** Solidity 0.8.24 (optimizer enabled, 200 runs)

## 1. Audit Scope and Methodology

In scope:

- Access-control role assignment and enforcement
- Product registration uniqueness and input validation
- Lifecycle state-transition rules
- Event emission for auditable history
- Metadata-hash integrity checks
- Absence of Ether/token handling paths

Out of scope:

- Front-end / wallet UX security
- Physical authenticity of goods
- Truthfulness of initially entered off-chain metadata
- Third-party IPFS/Pinata availability

Method:

1. Manual review against OWASP/common Solidity pitfalls and course checklist
2. Automated unit tests for positive, negative, boundary, and state cases
3. Optional static analysis (Remix Analyzer or Slither) on the final source
4. Retest after any remediation

## 2. Findings Summary

| ID | Severity | Finding | Status |
|---|---|---|---|
| F-01 | Medium (design) | Off-chain metadata can be false at source | Accepted / documented limitation |
| F-02 | Low | Unbounded history growth (DoS by gas on reads) | Accepted for prototype scope |
| F-03 | Informational | Admin key concentration | Mitigated by least-privilege roles; residual risk remains |
| F-04 | Informational | Timestamp dependence for audit logs only | Accepted (not used for critical financial logic) |

No Ether transfer, reentrancy sink, or payable path exists in this contract.

## 3. Detailed Findings

### F-01 — False off-chain metadata at source

- **Impact:** Blockchain cannot prove that manufacturer-entered facts are true; it only detects later alteration of the hashed payload.
- **Affected:** `registerProduct`, `verifyMetadataHash`
- **Remediation / control:** Store immutable `metadataHash`; consumers re-hash local/IPFS JSON and compare; document limitation in README/report.
- **Retest:** TC-B04 confirms original hash matches and tampered metadata mismatches.

### F-02 — Unbounded event history array

- **Impact:** Very long histories increase gas for `getProductHistory` reads; write cost also grows with storage.
- **Affected:** `histories` mapping / `getProductHistory`
- **Remediation for future work:** pagination, capped notes, or off-chain indexing of events.
- **Status:** Accepted for coursework prototype; note length kept short in demos.

### F-03 — Admin centralization

- **Impact:** Compromised admin can grant arbitrary roles.
- **Control:** OpenZeppelin `AccessControl`; production systems should use multisig/timelock.
- **Status:** Acceptable for Sepolia demo with test keys only.

### F-04 — `block.timestamp` usage

- **Impact:** Miners/validators can nudge timestamps slightly.
- **Control:** Timestamps are informational audit fields only; not used for payment deadlines.
- **Status:** Accepted.

## 4. Manual Security Review Checklist

| Topic | Assessment |
|---|---|
| Access control | Roles enforced via `onlyRole` / `_checkRole` |
| Input validation | Rejects zero product ID and zero metadata hash |
| Repeated execution | Duplicate registration and illegal re-transitions revert |
| State transitions | Explicit one-step machine; skip/back/repeat revert |
| Reentrancy / CEI | No external calls or Ether transfers |
| Secure Ether handling | N/A (no payable functions) |
| DoS | History growth noted as residual risk |
| Integer safety | Solidity 0.8.x checked arithmetic; no custom math |
| On-chain privacy | Only IDs/hashes/addresses/status; use synthetic data |
| Emergency controls | Not implemented (future: Pausable) |

## 5. Tooling Notes

Run (optional) after `npm install`:

```bash
# If Slither is installed locally:
slither contracts/ProductTraceability.sol --solc-remaps "@openzeppelin/=node_modules/@openzeppelin/"
```

Or open `contracts/ProductTraceability.sol` in Remix and run Static Analysis.  
Paste tool output under `audit/tool-output.txt` and interpret each warning in the final report (false positives must be explained).

## 6. Conclusion

The contract implements least-privilege roles, unique product registration, validated lifecycle transitions, and hash-based integrity checks. Residual risks are mainly operational (admin key, source-data honesty, history growth), which are documented rather than over-claimed as eliminated.
