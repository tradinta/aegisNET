// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./RWAToken.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title AssetFactory
 * @dev Factory pattern for deploying new RWAToken contracts.
 */
contract AssetFactory is AccessControl {
    event AssetDeployed(address indexed assetAddress, string name, string symbol, address indexed admin);

    address[] public deployedAssets;

    constructor() {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    /**
     * @dev Deploys a new RWAToken contract.
     * @param name Name of the asset (e.g., "Gold Reserve").
     * @param symbol Symbol of the asset (e.g., "GOLD").
     * @param complianceOfficer Address that will hold COMPLIANCE_ROLE.
     */
    function deployAsset(
        string memory name, 
        string memory symbol, 
        address complianceOfficer
    ) external returns (address) {
        // Deploy new RWAToken
        // The factory doesn't necessarily need admin rights, the user deploying it becomes admin.
        RWAToken newToken = new RWAToken(name, symbol, msg.sender, complianceOfficer);
        
        deployedAssets.push(address(newToken));
        
        emit AssetDeployed(address(newToken), name, symbol, msg.sender);
        
        return address(newToken);
    }

    /**
     * @dev Returns all assets deployed by this factory.
     */
    function getDeployedAssets() external view returns (address[] memory) {
        return deployedAssets;
    }
}
