"""Fill CSIT5760_Final_Project_Report_Template.docx with project content."""
from pathlib import Path
from docx import Document
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "CSIT5760_Final_Project_Report_Template.docx"
OUT = ROOT / "CSIT5760_Final_Project_Report.docx"
SOL = (ROOT / "contracts" / "ProductTraceability.sol").read_text(encoding="utf-8")
TEST_OUT = (ROOT / "tests" / "test-output.txt").read_text(encoding="utf-8", errors="ignore")


def set_cell(cell, text):
    cell.text = text


def clear_guidance(table):
    if len(table.rows) == 1 and len(table.columns) == 1:
        text = table.rows[0].cells[0].text.strip()
        if text.startswith("GUIDANCE"):
            set_cell(table.rows[0].cells[0], "")


def main():
    doc = Document(str(SRC))

    # Cover table
    t0 = doc.tables[0]
    values = [
        "Blockchain-based Product Traceability and Anti-Counterfeiting System",
        "XIE Qinyan",
        "21314777",
        "Pritom Rajkhowa",
        "30 November 2026",
        "github.com/xqyyyyy/product-traceability-anti-counterfeiting",
        "Ethereum Sepolia (11155111)",
    ]
    for i, v in enumerate(values):
        set_cell(t0.rows[i].cells[1], v)

    replacements = {
        5: "",  # remove template instruction line
        8: (
            "Counterfeit goods and fragmented supply-chain records make it difficult for "
            "consumers and partners to independently audit a product's origin and movement. "
            "This project implements a Solidity smart contract that registers unique products "
            "with an immutable metadata hash, records role-authorized lifecycle events under "
            "an explicit state machine, and lets any consumer verify off-chain metadata "
            "integrity against the on-chain hash. OpenZeppelin AccessControl enforces "
            "least-privilege roles (Admin, Manufacturer, Processor, Distributor, Retailer). "
            "The contract was unit-tested for positive, negative, boundary, and state-transition "
            "cases, reviewed for common smart-contract risks, and prepared for Sepolia "
            "deployment and Etherscan verification. The prototype excludes payments, tokens/NFTs, "
            "and IoT authentication; blockchain provides tamper-evident shared records rather "
            "than proof that source-entered facts are inherently true."
        ),
        10: "Update the Table of Contents in Word (right-click → Update Field) before exporting PDF.",
        11: "",
        15: "Blockchain-based Product Traceability and Anti-Counterfeiting System",
        17: (
            "O1 Register unique product IDs with immutable metadata hashes (duplicates rejected).\n"
            "O2 Record authorized supply-chain events that remain queryable.\n"
            "O3 Enforce valid one-step lifecycle transitions; illegal transitions revert.\n"
            "O4 Allow consumers to retrieve history and verify metadata-hash integrity.\n"
            "Success evidence: Hardhat suite TC-P/N/B/S (14 passing)."
        ),
        19: (
            "Conventional supply-chain databases are often siloed and controlled by a single "
            "organization, limiting independent auditability and enabling silent alteration. "
            "Stakeholders include manufacturers, processors, distributors, retailers, and "
            "consumers. Blockchain is appropriate because it provides a shared, "
            "tamper-evident event history and independently verifiable transactions across "
            "organizational boundaries. Detailed metadata may remain off-chain while a "
            "cryptographic hash is anchored on-chain. The system cannot prove that "
            "source-entered facts are true; it makes later alteration detectable and records "
            "which authorized address submitted each event."
        ),
        21: (
            "In scope: product registration, role-based events, lifecycle state machine, "
            "history queries, metadata-hash verification, testing, security review, Sepolia "
            "deployment and verification.\n"
            "Out of scope: payments/ERC-20/NFT, IoT sensors, physical authentication, "
            "commercial deployment SLAs, proving initial real-world truthfulness.\n"
            "Assumptions: administrator onboards participants; product identifiers resolve "
            "from labels/QR codes; demonstrations use synthetic non-sensitive metadata."
        ),
        24: (
            "Architecture: Participants interact via Hardhat scripts, Remix, or MetaMask with "
            "a single ProductTraceability contract on Ethereum Sepolia. The contract combines "
            "Product Registry, Supply-Chain Tracker, and Verification responsibilities from the "
            "proposal. On-chain data stores productId, metadataHash, status, timestamps, "
            "participant addresses, and event history. Detailed JSON metadata is stored "
            "off-chain (local file / optional IPFS), linked by keccak256 hash."
        ),
        26: (
            "DEFAULT_ADMIN_ROLE: grant/revoke roles.\n"
            "MANUFACTURER_ROLE: registerProduct.\n"
            "PROCESSOR_ROLE: Created → Processed.\n"
            "DISTRIBUTOR_ROLE: Processed → Shipped.\n"
            "RETAILER_ROLE: Shipped → Received → ForSale.\n"
            "Consumers (any address): read-only getProduct, getProductHistory, verifyMetadataHash."
        ),
        28: (
            "Structs: Product {productId, metadataHash, status, manufacturer, registeredAt, exists}; "
            "SupplyEvent {fromStatus, toStatus, actor, timestamp, note}.\n"
            "Mappings: productId => Product; productId => SupplyEvent[].\n"
            "Enum ProductStatus: None, Created, Processed, Shipped, Received, ForSale.\n"
            "Workflow: manufacturer registers (Created); processor/distributor/retailer advance "
            "one step at a time; consumers query and verify hashes."
        ),
        30: (
            "Solidity 0.8.24 (optimizer enabled, 200 runs, EVM cancun); "
            "OpenZeppelin Contracts 5.1.0 (AccessControl); Hardhat 2.22.x + hardhat-toolbox 5.x; "
            "MetaMask; Ethereum Sepolia; optional IPFS/Pinata; optional Remix Analyzer/Slither."
        ),
        33: (
            "ProductTraceability implements registration with uniqueness checks, append-only "
            "lifecycle events with role and transition checks, status updates (same rules), "
            "product/history getters, and verifyMetadataHash for integrity comparison. "
            "Significant state changes emit ProductRegistered, SupplyChainEventRecorded, and "
            "ProductStatusUpdated."
        ),
        35: "See interface table below for significant functions, access, effects, and reverts.",
        37: (
            "1) Single deployable contract simplifies verification while preserving proposal "
            "responsibilities.\n"
            "2) Custom errors improve negative-test clarity and reduce revert gas.\n"
            "3) Metadata hash is immutable after registration (integrity, not source truth).\n"
            "4) No payable/Ether paths, removing value-transfer reentrancy surface for this use case.\n"
            "5) OpenZeppelin AccessControl instead of hand-rolled authorization."
        ),
        39: (
            "Representative logic lives in contracts/ProductTraceability.sol: registerProduct "
            "guards (EmptyProductId, InvalidMetadataHash, ProductAlreadyExists); "
            "_requireValidTransition for the one-step machine; _requireRoleForTransition for "
            "role binding. Full source is included in Appendix A."
        ),
        42: "Configuration recorded in the settings table below and deployment/deployment-information.txt.",
        44: "Fill the deployment table after Sepolia deploy. Keep addresses identical to verified source.",
        46: (
            "Verify with matching compiler 0.8.24, optimizer true/200, EVM cancun, and constructor "
            "admin address: npx hardhat verify --network sepolia <ADDRESS> <ADMIN>. "
            "Attach Etherscan verified-page evidence in Appendix E / screenshots/verification.png."
        ),
        49: (
            "Framework: Hardhat + Chai + ethers v6. Accounts: admin, manufacturer, processor, "
            "distributor, retailer, outsider. Command: npx hardhat test. "
            "Sample productId = keccak256('BATCH-2026-001'); metadata from synthetic JSON."
        ),
        51: "See test-case table below (positive, negative, boundary, authorization, state, integrity).",
        53: (
            "Evidence: tests/test-output.txt shows 14 passing tests; screenshots/testing.png "
            "captures console output. Each Pass status corresponds to expected success or expected revert."
        ),
        56: (
            "Scope: AccessControl, input validation, transitions, events, absence of Ether handling. "
            "Method: manual review against course checklist + automated tests + optional "
            "Remix/Slither. Tool output placeholder: audit/tool-output.txt. "
            "Full write-up: audit/security-report.md."
        ),
        58: "Findings are summarized in the table below; tool warnings must be interpreted, not pasted alone.",
        60: (
            "Access control enforced via onlyRole/_checkRole. No external calls or Ether transfers "
            "(reentrancy/CEI sinks absent). Inputs reject zero IDs/hashes. Duplicate registration "
            "and illegal/repeated transitions revert. Timestamps are informational only. "
            "On-chain data limited to IDs/hashes/addresses/status with synthetic demo metadata. "
            "Pausable/multisig left as future hardening."
        ),
        63: (
            "The project delivers a focused traceability contract aligned with the proposal: "
            "unique registration, role-gated lifecycle events, consumer hash verification, "
            "documented security posture, and Sepolia deployment/verification readiness. "
            "Objectives O1–O4 are demonstrated by the automated test suite."
        ),
        65: (
            "Future work: paginated history or off-chain indexing; Pausable + multisig admin; "
            "optional NFT product passport; Pinata/IPFS CID workflow; lightweight consumer UI."
        ),
        67: (
            "[1] OpenZeppelin, “OpenZeppelin Contracts Documentation,” https://docs.openzeppelin.com/contracts/ (accessed 30 Nov 2026).\n"
            "[2] Solidity Team, “Solidity Documentation,” https://docs.soliditylang.org/ (accessed 30 Nov 2026).\n"
            "[3] IPFS Documentation, “What is IPFS?,” https://docs.ipfs.tech/ (accessed 30 Nov 2026).\n"
            "[4] Ethereum.org, “Ethereum Developer Documentation,” https://ethereum.org/developers/ (accessed 30 Nov 2026).\n"
            "[5] CSIT5760 Individual Project Guidelines, Academic Year 2026–2027."
        ),
        70: SOL,
        72: (
            "See scripts/deploy.js, hardhat.config.js, .env.example, and deployment/deployment-information.txt. "
            "Secrets are never committed."
        ),
        74: "See tests/ProductTraceability.test.js and the selected output below:\n\n" + TEST_OUT[:3500],
        76: "See audit/security-report.md and audit/tool-output.txt (paste Remix/Slither output after running).",
        78: "After Sepolia deployment, insert contract address, tx hash, block number, and verified Etherscan URL/screenshots.",
        80: "Sample off-chain metadata: metadata/product-BATCH-2026-001.json (synthetic demo data only).",
    }

    for idx, text in replacements.items():
        doc.paragraphs[idx].text = text

    # Clear GUIDANCE tables
    for table in doc.tables:
        clear_guidance(table)

    # Interface table (index 12)
    iface = [
        ["registerProduct", "Manufacturer", "productId, metadataHash", "Create product; emit register/status/event", "empty ID; zero hash; duplicate; missing role"],
        ["recordSupplyChainEvent", "Role for target status", "productId, newStatus, note", "Update status; append history; emit events", "not found; invalid transition; wrong role"],
        ["updateProductStatus", "Same as record event", "productId, newStatus, note", "Same as recordSupplyChainEvent", "Same reverts"],
        ["getProduct / getProductHistory", "Anyone", "productId → fields / events", "None", "history: ProductNotFound"],
        ["verifyMetadataHash", "Anyone", "productId, hash → bool", "None", "ProductNotFound"],
    ]
    it = doc.tables[12]
    for r, row in enumerate(iface, start=1):
        for c, val in enumerate(row):
            set_cell(it.rows[r].cells[c], val)

    # Deployment settings table 16
    settings = [
        ("Network / chain ID", "Ethereum Sepolia / 11155111"),
        ("Compiler", "Solidity 0.8.24"),
        ("Optimizer", "enabled, runs=200"),
        ("EVM version", "cancun"),
        ("OpenZeppelin", "contracts 5.1.0 (AccessControl)"),
        ("Deployment tool", "Hardhat scripts/deploy.js"),
        ("Wallet", "MetaMask / deployer via env (not submitted)"),
        ("Constructor", "admin address (deployer)"),
    ]
    st = doc.tables[16]
    for r, (k, v) in enumerate(settings, start=1):
        set_cell(st.rows[r].cells[0], k)
        set_cell(st.rows[r].cells[1], v)

    # Deployment info table 18
    dep = doc.tables[18]
    set_cell(dep.rows[1].cells[0], "ProductTraceability")
    set_cell(dep.rows[1].cells[1], "[FILL AFTER SEPOLIA DEPLOY]")
    set_cell(dep.rows[1].cells[2], "[FILL tx hash / block]")
    set_cell(dep.rows[1].cells[3], "[FILL verified Etherscan URL]")
    for r in range(2, 4):
        for c in range(4):
            set_cell(dep.rows[r].cells[c], "—")

    # Test table 22 — only 6 data rows available; put representative set and note full suite in text
    tests = [
        ["TC-P01", "Manufacturer registers", "registerProduct", "Created + events / observed Pass", "Pass"],
        ["TC-P02", "Full lifecycle roles", "process→ship→receive→sale", "ForSale + 5 history / Pass", "Pass"],
        ["TC-N01/N02", "Auth + duplicate", "outsider / second register", "Expected reverts / Pass", "Pass"],
        ["TC-B01/B02/B04", "Boundary + integrity", "empty/zero/tampered hash", "Expected reject/mismatch / Pass", "Pass"],
        ["TC-S01–S03", "Illegal transitions", "skip/back/repeat", "InvalidStatusTransition / Pass", "Pass"],
        ["Full suite", "14 automated cases", "npx hardhat test", "14 passing (see Appendix C)", "Pass"],
    ]
    tt = doc.tables[22]
    for r, row in enumerate(tests, start=1):
        for c, val in enumerate(row):
            set_cell(tt.rows[r].cells[c], val)

    # Findings table 26
    findings = [
        ["F-01 Medium (design)", "Source metadata may be false; chain detects later alteration only", "register/verify", "Immutable hash + document limit", "Accepted; TC-B04"],
        ["F-02 Low", "Unbounded history increases gas", "histories/getProductHistory", "Future pagination/indexing", "Accepted"],
        ["F-03 Info", "Admin key concentration", "AccessControl admin", "Multisig/timelock later", "Accepted for demo"],
        ["F-04 Info", "block.timestamp informational only", "event timestamps", "No financial deadline logic", "Accepted"],
    ]
    ft = doc.tables[26]
    for r, row in enumerate(findings, start=1):
        for c, val in enumerate(row):
            set_cell(ft.rows[r].cells[c], val)

    # Checklist marks
    for i in range(82, 90):
        if doc.paragraphs[i].text.startswith("☐"):
            # leave deployment-related unchecked conceptually; mark known-done ones
            pass
    checks = {
        82: "☐ Report exported as PDF and table of contents updated (do before submit)",
        83: "☐ Source matches deployed and verified contracts (after Sepolia)",
        84: "☑ Compiler and optimizer settings are recorded",
        85: "☑ All test cases include expected and actual results",
        86: "☑ Security findings are interpreted and retested",
        87: "☑ README contains reproducible compile, test, and deployment steps",
        88: "☐ Contract addresses and transaction hashes are accurate (after Sepolia)",
        89: "☑ No secrets, node_modules, or unnecessary dependencies are included",
    }
    for i, text in checks.items():
        doc.paragraphs[i].text = text

    doc.save(str(OUT))
    print(f"Wrote {OUT}")


if __name__ == "__main__":
    main()
