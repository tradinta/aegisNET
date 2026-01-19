# AssetForge: Real World Asset Tokenization Platform

> **Role Showcase**: Tech Lead - Blockchain
> 
> This project demonstrates a production-grade architecture for tokenizing Real World Assets (RWAs), designed with security, scalability, and compliance in mind.

## 🏗 Architecture Overview

The system allows for the creation and management of regulatory-compliant digital assets.

### Core Components

1.  **AssetFactory (`AssetFactory.sol`)**: 
    - Implements the **Factory Pattern** to standardize asset deployment.
    - Maintains an on-chain registry of all valid assets for discoverability.
    
2.  **RWA Token (`RWAToken.sol`)**:
    - **Compliance-First**: Extends ERC-20 with `AccessControl` and `Pausable`.
    - **Whitelist Logic**: Overrides `_update` to enforce that both sender and receiver must be KYC whitelisted (simulated via `COMPLIANCE_ROLE`).
    - **Role-Based Access Control (RBAC)**: Separates `MINTER_ROLE` (Technical/Automated) from `COMPLIANCE_ROLE` (Legal/Regulatory).

3.  **YieldVault (`YieldVault.sol`)**:
    - Represents "Stablecoin Infrastructure" or "DeFi Integration".
    - Uses `SafeERC20` for reliable token handling.
    - Protected by `ReentrancyGuard` to prevent reentrancy attacks.

## 🔒 Security & Design Decisions

- **Upgradeability (Future-Proofing)**: While current contracts are immutable for simplicity, the architecture supports moving to UUPS proxies by separating storage and logic (not fully implemented in this demo but planned).
- **Access Control**: Used `AccessControl` over `Ownable` to granularly assign permissions. Admin doesn't need to be the same entity as the Compliance Officer.
- **Checks-Effects-Interactions**: Strictly followed in `YieldVault` to ensure state is updated before external calls.

## 🛠 Tech Stack

- **Smart Contracts**: Solidity 0.8.20, Hardhat, OpenZeppelin.
- **Frontend**: Next.js 14, TailwindCSS, RainbowKit, Wagmi (Viem).
- **Monorepo**: Managed via npm workspaces for shared config and easy local development.

## 🚀 Getting Started

### Prerequisites
- Node.js v18+
- npm

### Installation
```bash
npm install
```

### Running Tests
(Located in `packages/contracts`)
```bash
npm run test:contracts
```
