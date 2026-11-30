const { expect } = require("chai");
const { ethers } = require("hardhat");
const { loadFixture } = require("@nomicfoundation/hardhat-toolbox/network-helpers");

const Status = {
  None: 0,
  Created: 1,
  Processed: 2,
  Shipped: 3,
  Received: 4,
  ForSale: 5,
};

describe("ProductTraceability", function () {
  async function deployFixture() {
    const [admin, manufacturer, processor, distributor, retailer, outsider] =
      await ethers.getSigners();

    const Factory = await ethers.getContractFactory("ProductTraceability");
    const contract = await Factory.deploy(admin.address);
    await contract.waitForDeployment();

    const manufacturerRole = await contract.MANUFACTURER_ROLE();
    const processorRole = await contract.PROCESSOR_ROLE();
    const distributorRole = await contract.DISTRIBUTOR_ROLE();
    const retailerRole = await contract.RETAILER_ROLE();

    await contract.connect(admin).grantRole(manufacturerRole, manufacturer.address);
    await contract.connect(admin).grantRole(processorRole, processor.address);
    await contract.connect(admin).grantRole(distributorRole, distributor.address);
    await contract.connect(admin).grantRole(retailerRole, retailer.address);

    const productId = ethers.id("BATCH-2026-001");
    const metadata = {
      name: "Organic Green Tea",
      batch: "BATCH-2026-001",
      origin: "Hangzhou",
      manufacturedAt: "2026-11-01",
    };
    const metadataHash = ethers.keccak256(
      ethers.toUtf8Bytes(JSON.stringify(metadata))
    );

    return {
      contract,
      admin,
      manufacturer,
      processor,
      distributor,
      retailer,
      outsider,
      productId,
      metadata,
      metadataHash,
      manufacturerRole,
    };
  }

  describe("Positive tests", function () {
    it("TC-P01: manufacturer registers a new product", async function () {
      const { contract, manufacturer, productId, metadataHash } =
        await loadFixture(deployFixture);

      await expect(contract.connect(manufacturer).registerProduct(productId, metadataHash))
        .to.emit(contract, "ProductRegistered")
        .withArgs(productId, metadataHash, manufacturer.address, (ts) => ts > 0n);

      const product = await contract.getProduct(productId);
      expect(product.exists).to.equal(true);
      expect(product.status).to.equal(Status.Created);
      expect(product.metadataHash).to.equal(metadataHash);
      expect(product.manufacturer).to.equal(manufacturer.address);
    });

    it("TC-P02: authorized participants complete full lifecycle", async function () {
      const {
        contract,
        manufacturer,
        processor,
        distributor,
        retailer,
        productId,
        metadataHash,
      } = await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await contract
        .connect(processor)
        .recordSupplyChainEvent(productId, Status.Processed, "Processed at plant A");
      await contract
        .connect(distributor)
        .recordSupplyChainEvent(productId, Status.Shipped, "Shipped to warehouse B");
      await contract
        .connect(retailer)
        .recordSupplyChainEvent(productId, Status.Received, "Received at store C");
      await contract
        .connect(retailer)
        .updateProductStatus(productId, Status.ForSale, "Listed for retail");

      const product = await contract.getProduct(productId);
      expect(product.status).to.equal(Status.ForSale);

      const history = await contract.getProductHistory(productId);
      expect(history.length).to.equal(5);
      expect(history[0].toStatus).to.equal(Status.Created);
      expect(history[4].toStatus).to.equal(Status.ForSale);
    });

    it("TC-P03: consumer verifies matching metadata hash", async function () {
      const { contract, manufacturer, productId, metadataHash } =
        await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      expect(await contract.verifyMetadataHash(productId, metadataHash)).to.equal(true);
    });
  });

  describe("Negative tests", function () {
    it("TC-N01: unauthorized account cannot register a product", async function () {
      const { contract, outsider, productId, metadataHash, manufacturerRole } =
        await loadFixture(deployFixture);

      await expect(contract.connect(outsider).registerProduct(productId, metadataHash))
        .to.be.revertedWithCustomError(contract, "AccessControlUnauthorizedAccount")
        .withArgs(outsider.address, manufacturerRole);
    });

    it("TC-N02: duplicate product ID is rejected", async function () {
      const { contract, manufacturer, productId, metadataHash } =
        await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await expect(contract.connect(manufacturer).registerProduct(productId, metadataHash))
        .to.be.revertedWithCustomError(contract, "ProductAlreadyExists")
        .withArgs(productId);
    });

    it("TC-N03: unauthorized distributor cannot process a product", async function () {
      const { contract, manufacturer, distributor, productId, metadataHash } =
        await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await expect(
        contract
          .connect(distributor)
          .recordSupplyChainEvent(productId, Status.Processed, "illegal")
      ).to.be.revertedWithCustomError(contract, "AccessControlUnauthorizedAccount");
    });

    it("TC-N04: unknown product cannot be updated", async function () {
      const { contract, processor, productId } = await loadFixture(deployFixture);

      await expect(
        contract
          .connect(processor)
          .recordSupplyChainEvent(productId, Status.Processed, "missing")
      )
        .to.be.revertedWithCustomError(contract, "ProductNotFound")
        .withArgs(productId);
    });
  });

  describe("Boundary tests", function () {
    it("TC-B01: empty product ID is rejected", async function () {
      const { contract, manufacturer, metadataHash } = await loadFixture(deployFixture);

      await expect(
        contract.connect(manufacturer).registerProduct(ethers.ZeroHash, metadataHash)
      ).to.be.revertedWithCustomError(contract, "EmptyProductId");
    });

    it("TC-B02: zero metadata hash is rejected", async function () {
      const { contract, manufacturer, productId } = await loadFixture(deployFixture);

      await expect(
        contract.connect(manufacturer).registerProduct(productId, ethers.ZeroHash)
      ).to.be.revertedWithCustomError(contract, "InvalidMetadataHash");
    });

    it("TC-B03: verify on unknown product reverts", async function () {
      const { contract, productId, metadataHash } = await loadFixture(deployFixture);

      await expect(contract.verifyMetadataHash(productId, metadataHash))
        .to.be.revertedWithCustomError(contract, "ProductNotFound")
        .withArgs(productId);
    });

    it("TC-B04: modified metadata fails hash verification", async function () {
      const { contract, manufacturer, productId, metadata, metadataHash } =
        await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);

      const tampered = { ...metadata, origin: "Fake Origin" };
      const tamperedHash = ethers.keccak256(
        ethers.toUtf8Bytes(JSON.stringify(tampered))
      );

      expect(await contract.verifyMetadataHash(productId, metadataHash)).to.equal(true);
      expect(await contract.verifyMetadataHash(productId, tamperedHash)).to.equal(false);
    });
  });

  describe("State-transition tests", function () {
    it("TC-S01: skipping Created -> Received reverts", async function () {
      const { contract, manufacturer, retailer, productId, metadataHash } =
        await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await expect(
        contract
          .connect(retailer)
          .recordSupplyChainEvent(productId, Status.Received, "skip")
      )
        .to.be.revertedWithCustomError(contract, "InvalidStatusTransition")
        .withArgs(Status.Created, Status.Received);
    });

    it("TC-S02: cannot move backwards from Processed to Created", async function () {
      const {
        contract,
        manufacturer,
        processor,
        productId,
        metadataHash,
      } = await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await contract
        .connect(processor)
        .recordSupplyChainEvent(productId, Status.Processed, "ok");

      await expect(
        contract
          .connect(processor)
          .recordSupplyChainEvent(productId, Status.Created, "back")
      ).to.be.revertedWithCustomError(contract, "InvalidStatusTransition");
    });

    it("TC-S03: repeated same-status transition reverts", async function () {
      const {
        contract,
        manufacturer,
        processor,
        productId,
        metadataHash,
      } = await loadFixture(deployFixture);

      await contract.connect(manufacturer).registerProduct(productId, metadataHash);
      await contract
        .connect(processor)
        .recordSupplyChainEvent(productId, Status.Processed, "first");

      await expect(
        contract
          .connect(processor)
          .recordSupplyChainEvent(productId, Status.Processed, "again")
      ).to.be.revertedWithCustomError(contract, "InvalidStatusTransition");
    });
  });
});
