// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title AssetController
 * @dev Manages compliance (Whitelist) and directs the RWAToken.
 * This contract holds the 'CONTROLLER_ROLE' on the RWAToken.
 */
contract AssetController is AccessControl {
    bytes32 public constant COMPLIANCE_OFFICER = keccak256("COMPLIANCE_OFFICER");
    
    mapping(address => bool) private _whitelist;
    
    event WhitelistUpdated(address indexed account, bool status);

    constructor(address initialAdmin, address complianceOfficer) {
        _grantRole(DEFAULT_ADMIN_ROLE, initialAdmin);
        _grantRole(COMPLIANCE_OFFICER, complianceOfficer);
    }

    function setWhitelist(address account, bool status) external onlyRole(COMPLIANCE_OFFICER) {
        _whitelist[account] = status;
        emit WhitelistUpdated(account, status);
    }

    function isWhitelisted(address account) external view returns (bool) {
        return _whitelist[account];
    }

    /**
     * @dev Called by the Token to validate a transfer (Conceptual hook).
     * In a full implementation, RWAToken would call this.
     */
    function validateTransfer(address from, address to) external view returns (bool) {
        // Minting (from 0) or Burning (to 0) is generally allowed if initiator is authorized.
        // Peer-to-peer requires both to be whitelisted.
        if (from == address(0) || to == address(0)) {
            return true;
        }
        return _whitelist[from] && _whitelist[to];
    }
}
