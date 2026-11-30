const fs = require("fs");
const path = require("path");
const { ethers } = require("hardhat");

async function main() {
  const file = process.argv[2]
    ? path.resolve(process.argv[2])
    : path.join(__dirname, "..", "metadata", "product-BATCH-2026-001.json");

  const raw = fs.readFileSync(file);
  // Hash the exact file bytes so IPFS/Pinata uploads remain verifiable if used later.
  const metadataHash = ethers.keccak256(raw);
  const productId = ethers.id("BATCH-2026-001");

  console.log("file        :", file);
  console.log("productId   :", productId);
  console.log("metadataHash:", metadataHash);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
