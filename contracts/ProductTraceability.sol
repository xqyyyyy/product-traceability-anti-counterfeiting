// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ProductTraceability
 * @notice Blockchain-based product registry, supply-chain event tracker, and
 *         metadata-hash verification for anti-counterfeiting demos.
 * @dev Combines ProductRegistry, SupplyChainTracker, and Verification from the
 *      project proposal into a single deployable contract with role-based access
 *      and an explicit product lifecycle state machine.
 */
contract ProductTraceability is AccessControl {
    bytes32 public constant MANUFACTURER_ROLE = keccak256("MANUFACTURER_ROLE");
    bytes32 public constant PROCESSOR_ROLE = keccak256("PROCESSOR_ROLE");
    bytes32 public constant DISTRIBUTOR_ROLE = keccak256("DISTRIBUTOR_ROLE");
    bytes32 public constant RETAILER_ROLE = keccak256("RETAILER_ROLE");

    enum ProductStatus {
        None,      // 0 - not registered
        Created,   // 1 - registered by manufacturer
        Processed, // 2 - processed
        Shipped,   // 3 - shipped by distributor
        Received,  // 4 - received by retailer
        ForSale    // 5 - available for retail
    }

    struct Product {
        bytes32 productId;
        bytes32 metadataHash;
        ProductStatus status;
        address manufacturer;
        uint256 registeredAt;
        bool exists;
    }

    struct SupplyEvent {
        ProductStatus fromStatus;
        ProductStatus toStatus;
        address actor;
        uint256 timestamp;
        string note;
    }

    mapping(bytes32 => Product) private products;
    mapping(bytes32 => SupplyEvent[]) private histories;

    event ProductRegistered(
        bytes32 indexed productId,
        bytes32 metadataHash,
        address indexed manufacturer,
        uint256 timestamp
    );

    event SupplyChainEventRecorded(
        bytes32 indexed productId,
        ProductStatus fromStatus,
        ProductStatus toStatus,
        address indexed actor,
        uint256 timestamp,
        string note
    );

    event ProductStatusUpdated(
        bytes32 indexed productId,
        ProductStatus previousStatus,
        ProductStatus newStatus
    );

    error EmptyProductId();
    error InvalidMetadataHash();
    error ProductAlreadyExists(bytes32 productId);
    error ProductNotFound(bytes32 productId);
    error InvalidStatusTransition(ProductStatus fromStatus, ProductStatus toStatus);
    error UnauthorizedRoleForTransition(ProductStatus toStatus);

    constructor(address admin) {
        require(admin != address(0), "Invalid admin");
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Manufacturer registers a new product with an immutable metadata hash.
     * @param productId Unique product identifier (e.g. keccak256 of SKU/batch).
     * @param metadataHash keccak256 hash of off-chain metadata JSON.
     */
    function registerProduct(
        bytes32 productId,
        bytes32 metadataHash
    ) external onlyRole(MANUFACTURER_ROLE) {
        if (productId == bytes32(0)) revert EmptyProductId();
        if (metadataHash == bytes32(0)) revert InvalidMetadataHash();
        if (products[productId].exists) revert ProductAlreadyExists(productId);

        products[productId] = Product({
            productId: productId,
            metadataHash: metadataHash,
            status: ProductStatus.Created,
            manufacturer: msg.sender,
            registeredAt: block.timestamp,
            exists: true
        });

        histories[productId].push(
            SupplyEvent({
                fromStatus: ProductStatus.None,
                toStatus: ProductStatus.Created,
                actor: msg.sender,
                timestamp: block.timestamp,
                note: "Product registered"
            })
        );

        emit ProductRegistered(productId, metadataHash, msg.sender, block.timestamp);
        emit ProductStatusUpdated(productId, ProductStatus.None, ProductStatus.Created);
        emit SupplyChainEventRecorded(
            productId,
            ProductStatus.None,
            ProductStatus.Created,
            msg.sender,
            block.timestamp,
            "Product registered"
        );
    }

    /**
     * @notice Append a supply-chain event and advance the product status.
     * @dev Enforces role + allowed one-step lifecycle transitions.
     */
    function recordSupplyChainEvent(
        bytes32 productId,
        ProductStatus newStatus,
        string calldata note
    ) external {
        _recordEvent(productId, newStatus, note);
    }

    /**
     * @notice Convenience wrapper matching the proposal interface.
     * @dev Identical authorization and transition rules to recordSupplyChainEvent.
     */
    function updateProductStatus(
        bytes32 productId,
        ProductStatus newStatus,
        string calldata note
    ) external {
        _recordEvent(productId, newStatus, note);
    }

    /**
     * @notice Read core on-chain product fields.
     */
    function getProduct(
        bytes32 productId
    )
        external
        view
        returns (
            bytes32 id,
            bytes32 metadataHash,
            ProductStatus status,
            address manufacturer,
            uint256 registeredAt,
            bool exists
        )
    {
        Product memory product = products[productId];
        return (
            product.productId,
            product.metadataHash,
            product.status,
            product.manufacturer,
            product.registeredAt,
            product.exists
        );
    }

    /**
     * @notice Return the full on-chain event history for a product.
     */
    function getProductHistory(
        bytes32 productId
    ) external view returns (SupplyEvent[] memory) {
        if (!products[productId].exists) revert ProductNotFound(productId);
        return histories[productId];
    }

    /**
     * @notice Compare a supplied metadata hash with the immutable on-chain hash.
     * @return matchResult True if the hashes are equal.
     */
    function verifyMetadataHash(
        bytes32 productId,
        bytes32 metadataHash
    ) external view returns (bool matchResult) {
        if (!products[productId].exists) revert ProductNotFound(productId);
        return products[productId].metadataHash == metadataHash;
    }

    function _recordEvent(
        bytes32 productId,
        ProductStatus newStatus,
        string calldata note
    ) private {
        Product storage product = products[productId];
        if (!product.exists) revert ProductNotFound(productId);

        ProductStatus current = product.status;
        _requireValidTransition(current, newStatus);
        _requireRoleForTransition(newStatus);

        product.status = newStatus;

        histories[productId].push(
            SupplyEvent({
                fromStatus: current,
                toStatus: newStatus,
                actor: msg.sender,
                timestamp: block.timestamp,
                note: note
            })
        );

        emit ProductStatusUpdated(productId, current, newStatus);
        emit SupplyChainEventRecorded(
            productId,
            current,
            newStatus,
            msg.sender,
            block.timestamp,
            note
        );
    }

    function _requireValidTransition(
        ProductStatus fromStatus,
        ProductStatus toStatus
    ) private pure {
        bool allowed = (fromStatus == ProductStatus.Created &&
            toStatus == ProductStatus.Processed) ||
            (fromStatus == ProductStatus.Processed &&
                toStatus == ProductStatus.Shipped) ||
            (fromStatus == ProductStatus.Shipped &&
                toStatus == ProductStatus.Received) ||
            (fromStatus == ProductStatus.Received &&
                toStatus == ProductStatus.ForSale);

        if (!allowed) revert InvalidStatusTransition(fromStatus, toStatus);
    }

    function _requireRoleForTransition(ProductStatus toStatus) private view {
        if (toStatus == ProductStatus.Processed) {
            _checkRole(PROCESSOR_ROLE);
        } else if (toStatus == ProductStatus.Shipped) {
            _checkRole(DISTRIBUTOR_ROLE);
        } else if (
            toStatus == ProductStatus.Received || toStatus == ProductStatus.ForSale
        ) {
            _checkRole(RETAILER_ROLE);
        } else {
            revert UnauthorizedRoleForTransition(toStatus);
        }
    }
}
