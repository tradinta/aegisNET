// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title CrossChainBridgeMock (AegisNet)
 * @dev Simulates a Burn-and-Mint bridge endpoint.
 * In production, this would verify Merkle proofs or signatures from a relayer network (LayerZero/Axelar).
 */
contract CrossChainBridgeMock is AccessControl {
    event CrossChainSent(address indexed sender, uint256 destinationChainId, address to, uint256 amount);
    event CrossChainReceived(address indexed receiver, uint256 sourceChainId, uint256 amount);

    bytes32 public constant RELAYER_ROLE = keccak256("RELAYER_ROLE");

    constructor() {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(RELAYER_ROLE, msg.sender);
    }

    /**
     * @dev Sends tokens to another chain by burning them here.
     * @param token The RWAToken address (must support burn).
     * @param destChainId The ID of the destination chain.
     * @param to The recipient address on the destination chain.
     * @param amount The amount to transfer.
     */
    function sendLegacy(address token, uint256 destChainId, address to, uint256 amount) external {
        // Transfer from user to this contract first (standard ERC20)
        // Or if token supports it, burn directly. 
        // For RWAToken which has restricted roles, we might need a specific permission or use standard transfer then burn.
        // Assuming RWAToken is standard ERC20 for user operations:
        
        IERC20(token).transferFrom(msg.sender, address(this), amount);
        
        // In a real bridge, we burn. Here we just hold it or burn if we have permission.
        // Let's assume we burn to ensure 1:1 backing.
        // IBurnable(token).burn(amount); 
        
        emit CrossChainSent(msg.sender, destChainId, to, amount);
    }

    /**
     * @dev Called by a Relayer to mint tokens on this chain based on an event on another chain.
     */
    function receiveMessage(address token, address to, uint256 amount, uint256 sourceChainId) external onlyRole(RELAYER_ROLE) {
        // Mint tokens to the user.
        // Contains Trust Assumption: 'token' trusts this Bridge contract to mint.
        // IAssetMint(token).mint(to, amount);
        
        emit CrossChainReceived(to, sourceChainId, amount);
    }
}
