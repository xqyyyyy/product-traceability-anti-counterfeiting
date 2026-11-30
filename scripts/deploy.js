const fs = require("fs");
const path = require("path");
const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const network = await hre.ethers.provider.getNetwork();

  console.log("Deploying ProductTraceability");
  console.log("  network :", hre.network.name);
  console.log("  chainId :", network.chainId.toString());
  console.log("  deployer:", deployer.address);

  const Factory = await hre.ethers.getContractFactory("ProductTraceability");
  const contract = await Factory.deploy(deployer.address);
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  const tx = contract.deploymentTransaction();
  const receipt = tx ? await tx.wait() : null;

  // Grant demo roles to the deployer so a single test wallet can exercise the flow.
  const roles = [
    await contract.MANUFACTURER_ROLE(),
    await contract.PROCESSOR_ROLE(),
    await contract.DISTRIBUTOR_ROLE(),
    await contract.RETAILER_ROLE(),
  ];
  for (const role of roles) {
    const txGrant = await contract.grantRole(role, deployer.address);
    await txGrant.wait();
  }

  const info = {
    network: hre.network.name,
    chainId: network.chainId.toString(),
    contractName: "ProductTraceability",
    contractAddress: address,
    deployer: deployer.address,
    deploymentTxHash: tx ? tx.hash : "",
    deploymentBlock: receipt ? receipt.blockNumber : "",
    compiler: "0.8.24",
    optimizer: { enabled: true, runs: 200 },
    evmVersion: "cancun",
    openzeppelinContracts: "5.1.0",
    deploymentTool: "Hardhat",
    deployedAt: new Date().toISOString(),
    constructorArgs: [deployer.address],
    etherscanUrl:
      hre.network.name === "sepolia"
        ? `https://sepolia.etherscan.io/address/${address}`
        : "",
  };

  const outDir = path.join(__dirname, "..", "deployment");
  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(
    path.join(outDir, "deployment-information.json"),
    JSON.stringify(info, null, 2)
  );
  fs.writeFileSync(
    path.join(outDir, "deployment-information.txt"),
    Object.entries(info)
      .map(([k, v]) => `${k}: ${typeof v === "object" ? JSON.stringify(v) : v}`)
      .join("\n") + "\n"
  );

  console.log("Deployed at:", address);
  if (tx) console.log("Tx hash   :", tx.hash);
  console.log("Saved deployment/deployment-information.json");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
