// Sources flattened with hardhat v2.30.0 https://hardhat.org

// SPDX-License-Identifier: MIT

// File @openzeppelin/contracts/access/IAccessControl.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.4.0) (access/IAccessControl.sol)

pragma solidity >=0.8.4;

/**
 * @dev External interface of AccessControl declared to support ERC-165 detection.
 */
interface IAccessControl {
    /**
     * @dev The `account` is missing a role.
     */
    error AccessControlUnauthorizedAccount(address account, bytes32 neededRole);

    /**
     * @dev The caller of a function is not the expected one.
     *
     * NOTE: Don't confuse with {AccessControlUnauthorizedAccount}.
     */
    error AccessControlBadConfirmation();

    /**
     * @dev Emitted when `newAdminRole` is set as ``role``'s admin role, replacing `previousAdminRole`
     *
     * `DEFAULT_ADMIN_ROLE` is the starting admin for all roles, despite
     * {RoleAdminChanged} not being emitted to signal this.
     */
    event RoleAdminChanged(bytes32 indexed role, bytes32 indexed previousAdminRole, bytes32 indexed newAdminRole);

    /**
     * @dev Emitted when `account` is granted `role`.
     *
     * `sender` is the account that originated the contract call. This account bears the admin role (for the granted role).
     * Expected in cases where the role was granted using the internal {AccessControl-_grantRole}.
     */
    event RoleGranted(bytes32 indexed role, address indexed account, address indexed sender);

    /**
     * @dev Emitted when `account` is revoked `role`.
     *
     * `sender` is the account that originated the contract call:
     *   - if using `revokeRole`, it is the admin role bearer
     *   - if using `renounceRole`, it is the role bearer (i.e. `account`)
     */
    event RoleRevoked(bytes32 indexed role, address indexed account, address indexed sender);

    /**
     * @dev Returns `true` if `account` has been granted `role`.
     */
    function hasRole(bytes32 role, address account) external view returns (bool);

    /**
     * @dev Returns the admin role that controls `role`. See {grantRole} and
     * {revokeRole}.
     *
     * To change a role's admin, use {AccessControl-_setRoleAdmin}.
     */
    function getRoleAdmin(bytes32 role) external view returns (bytes32);

    /**
     * @dev Grants `role` to `account`.
     *
     * If `account` had not been already granted `role`, emits a {RoleGranted}
     * event.
     *
     * Requirements:
     *
     * - the caller must have ``role``'s admin role.
     */
    function grantRole(bytes32 role, address account) external;

    /**
     * @dev Revokes `role` from `account`.
     *
     * If `account` had been granted `role`, emits a {RoleRevoked} event.
     *
     * Requirements:
     *
     * - the caller must have ``role``'s admin role.
     */
    function revokeRole(bytes32 role, address account) external;

    /**
     * @dev Revokes `role` from the calling account.
     *
     * Roles are often managed via {grantRole} and {revokeRole}: this function's
     * purpose is to provide a mechanism for accounts to lose their privileges
     * if they are compromised (such as when a trusted device is misplaced).
     *
     * If the calling account had been granted `role`, emits a {RoleRevoked}
     * event.
     *
     * Requirements:
     *
     * - the caller must be `callerConfirmation`.
     */
    function renounceRole(bytes32 role, address callerConfirmation) external;
}


// File @openzeppelin/contracts/utils/Context.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.0.1) (utils/Context.sol)

pragma solidity ^0.8.20;

/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}


// File @openzeppelin/contracts/utils/introspection/IERC165.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.4.0) (utils/introspection/IERC165.sol)

pragma solidity >=0.4.16;

/**
 * @dev Interface of the ERC-165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[ERC].
 *
 * Implementers can declare support of contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[ERC section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}


// File @openzeppelin/contracts/utils/introspection/ERC165.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.4.0) (utils/introspection/ERC165.sol)

pragma solidity ^0.8.20;

/**
 * @dev Implementation of the {IERC165} interface.
 *
 * Contracts that want to implement ERC-165 should inherit from this contract and override {supportsInterface} to check
 * for the additional interface id that will be supported. For example:
 *
 * ```solidity
 * function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
 *     return interfaceId == type(MyInterface).interfaceId || super.supportsInterface(interfaceId);
 * }
 * ```
 */
abstract contract ERC165 is IERC165 {
    /// @inheritdoc IERC165
    function supportsInterface(bytes4 interfaceId) public view virtual returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}


// File @openzeppelin/contracts/access/AccessControl.sol@v5.6.1

// Original license: SPDX_License_Identifier: MIT
// OpenZeppelin Contracts (last updated v5.6.0) (access/AccessControl.sol)

pragma solidity ^0.8.20;



/**
 * @dev Contract module that allows children to implement role-based access
 * control mechanisms. This is a lightweight version that doesn't allow enumerating role
 * members except through off-chain means by accessing the contract event logs. Some
 * applications may benefit from on-chain enumerability, for those cases see
 * {AccessControlEnumerable}.
 *
 * Roles are referred to by their `bytes32` identifier. These should be exposed
 * in the external API and be unique. The best way to achieve this is by
 * using `public constant` hash digests:
 *
 * ```solidity
 * bytes32 public constant MY_ROLE = keccak256("MY_ROLE");
 * ```
 *
 * Roles can be used to represent a set of permissions. To restrict access to a
 * function call, use {hasRole}:
 *
 * ```solidity
 * function foo() public {
 *     require(hasRole(MY_ROLE, msg.sender));
 *     ...
 * }
 * ```
 *
 * Roles can be granted and revoked dynamically via the {grantRole} and
 * {revokeRole} functions. Each role has an associated admin role, and only
 * accounts that have a role's admin role can call {grantRole} and {revokeRole}.
 *
 * By default, the admin role for all roles is `DEFAULT_ADMIN_ROLE`, which means
 * that only accounts with this role will be able to grant or revoke other
 * roles. More complex role relationships can be created by using
 * {_setRoleAdmin}.
 *
 * WARNING: The `DEFAULT_ADMIN_ROLE` is also its own admin: it has permission to
 * grant and revoke this role. Extra precautions should be taken to secure
 * accounts that have been granted it. We recommend using {AccessControlDefaultAdminRules}
 * to enforce additional security measures for this role.
 */
abstract contract AccessControl is Context, IAccessControl, ERC165 {
    struct RoleData {
        mapping(address account => bool) hasRole;
        bytes32 adminRole;
    }

    mapping(bytes32 role => RoleData) private _roles;

    bytes32 public constant DEFAULT_ADMIN_ROLE = 0x00;

    /**
     * @dev Modifier that checks that an account has a specific role. Reverts
     * with an {AccessControlUnauthorizedAccount} error including the required role.
     */
    modifier onlyRole(bytes32 role) {
        _checkRole(role);
        _;
    }

    /// @inheritdoc ERC165
    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(IAccessControl).interfaceId || super.supportsInterface(interfaceId);
    }

    /**
     * @dev Returns `true` if `account` has been granted `role`.
     */
    function hasRole(bytes32 role, address account) public view virtual returns (bool) {
        return _roles[role].hasRole[account];
    }

    /**
     * @dev Reverts with an {AccessControlUnauthorizedAccount} error if `_msgSender()`
     * is missing `role`. Overriding this function changes the behavior of the {onlyRole} modifier.
     */
    function _checkRole(bytes32 role) internal view virtual {
        _checkRole(role, _msgSender());
    }

    /**
     * @dev Reverts with an {AccessControlUnauthorizedAccount} error if `account`
     * is missing `role`.
     */
    function _checkRole(bytes32 role, address account) internal view virtual {
        if (!hasRole(role, account)) {
            revert AccessControlUnauthorizedAccount(account, role);
        }
    }

    /**
     * @dev Returns the admin role that controls `role`. See {grantRole} and
     * {revokeRole}.
     *
     * To change a role's admin, use {_setRoleAdmin}.
     */
    function getRoleAdmin(bytes32 role) public view virtual returns (bytes32) {
        return _roles[role].adminRole;
    }

    /**
     * @dev Grants `role` to `account`.
     *
     * If `account` had not been already granted `role`, emits a {RoleGranted}
     * event.
     *
     * Requirements:
     *
     * - the caller must have ``role``'s admin role.
     *
     * May emit a {RoleGranted} event.
     */
    function grantRole(bytes32 role, address account) public virtual onlyRole(getRoleAdmin(role)) {
        _grantRole(role, account);
    }

    /**
     * @dev Revokes `role` from `account`.
     *
     * If `account` had been granted `role`, emits a {RoleRevoked} event.
     *
     * Requirements:
     *
     * - the caller must have ``role``'s admin role.
     *
     * May emit a {RoleRevoked} event.
     */
    function revokeRole(bytes32 role, address account) public virtual onlyRole(getRoleAdmin(role)) {
        _revokeRole(role, account);
    }

    /**
     * @dev Revokes `role` from the calling account.
     *
     * Roles are often managed via {grantRole} and {revokeRole}: this function's
     * purpose is to provide a mechanism for accounts to lose their privileges
     * if they are compromised (such as when a trusted device is misplaced).
     *
     * If the calling account had been revoked `role`, emits a {RoleRevoked}
     * event.
     *
     * Requirements:
     *
     * - the caller must be `callerConfirmation`.
     *
     * May emit a {RoleRevoked} event.
     */
    function renounceRole(bytes32 role, address callerConfirmation) public virtual {
        if (callerConfirmation != _msgSender()) {
            revert AccessControlBadConfirmation();
        }

        _revokeRole(role, callerConfirmation);
    }

    /**
     * @dev Sets `adminRole` as ``role``'s admin role.
     *
     * Emits a {RoleAdminChanged} event.
     */
    function _setRoleAdmin(bytes32 role, bytes32 adminRole) internal virtual {
        bytes32 previousAdminRole = getRoleAdmin(role);
        _roles[role].adminRole = adminRole;
        emit RoleAdminChanged(role, previousAdminRole, adminRole);
    }

    /**
     * @dev Attempts to grant `role` to `account` and returns a boolean indicating if `role` was granted.
     *
     * Internal function without access restriction.
     *
     * May emit a {RoleGranted} event.
     */
    function _grantRole(bytes32 role, address account) internal virtual returns (bool) {
        if (!hasRole(role, account)) {
            _roles[role].hasRole[account] = true;
            emit RoleGranted(role, account, _msgSender());
            return true;
        } else {
            return false;
        }
    }

    /**
     * @dev Attempts to revoke `role` from `account` and returns a boolean indicating if `role` was revoked.
     *
     * Internal function without access restriction.
     *
     * May emit a {RoleRevoked} event.
     */
    function _revokeRole(bytes32 role, address account) internal virtual returns (bool) {
        if (hasRole(role, account)) {
            _roles[role].hasRole[account] = false;
            emit RoleRevoked(role, account, _msgSender());
            return true;
        } else {
            return false;
        }
    }
}


// File contracts/ProductTraceability.sol

// Original license: SPDX_License_Identifier: MIT
pragma solidity ^0.8.24;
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
