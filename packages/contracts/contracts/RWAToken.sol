// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

/**
 * @title RWAToken (AegisNet)
 * @dev UUPS Upgradeable Token for Real World Assets.
 * Logic is separated: Token is storage/transfers, AssetController is compliance.
 */
contract RWAToken is Initializable, ERC20Upgradeable, AccessControlUpgradeable, PausableUpgradeable, UUPSUpgradeable {
    bytes32 public constant UPGRADER_ROLE = keccak256("UPGRADER_ROLE");
    bytes32 public constant CONTROLLER_ROLE = keccak256("CONTROLLER_ROLE"); // Formerly MINTER/COMPLIANCE

    // Interface to the controller for compliance hooks
    address public assetController;

    event ControllerUpdated(address indexed newController);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(
        string memory name,
        string memory symbol,
        address defaultAdmin,
        address _controller
    ) public initializer {
        __ERC20_init(name, symbol);
        __AccessControl_init();
        __Pausable_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, defaultAdmin);
        _grantRole(UPGRADER_ROLE, defaultAdmin);
        _grantRole(CONTROLLER_ROLE, _controller);
        
        assetController = _controller;
    }

    function setController(address _newController) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(_newController != address(0), "Invalid controller");
        assetController = _newController;
        _grantRole(CONTROLLER_ROLE, _newController);
        emit ControllerUpdated(_newController);
    }

    function pause() external onlyRole(CONTROLLER_ROLE) {
        _pause();
    }

    function unpause() external onlyRole(CONTROLLER_ROLE) {
        _unpause();
    }

    function mint(address to, uint256 amount) external onlyRole(CONTROLLER_ROLE) {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyRole(CONTROLLER_ROLE) {
        _burn(from, amount);
    }

    /**
     * @dev Hook that is called before any transfer of tokens. 
     * Calls the AssetController to validate the transfer.
     */
    function _update(address from, address to, uint256 value) internal override whenNotPaused {
        if (assetController != address(0)) {
            // Enforce compliance via external controller
            bool allowed = IAssetController(assetController).validateTransfer(from, to);
            require(allowed, "RWAToken: Transfer rejected by compliance controller");
        }
        
        super._update(from, to, value);
    }

    /**
     * @dev Required by UUPS pattern. Authorizes the upgrade.
     */
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(UPGRADER_ROLE) {}
}

interface IAssetController {
    function validateTransfer(address from, address to) external view returns (bool);
}
