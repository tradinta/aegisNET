# AegisNet Architecture

## High-Level Overview

AegisNet is a **Multi-Chain Tokenization & Settlement Framework** designed for high-value real-world assets (RWAs). It prioritizes **upgradeability**, **compliance controls**, and **cross-chain finality**.

```mermaid
graph TD
    User([User]) -->|Interacts| Proxy[ERC1967 Proxy]
    Proxy -->|Delegates Call| LogicV1[RWAToken V1 Implementation]
    
    subgraph "Compliance Layer"
        LogicV1 -->|Check Whitelist| Controller[AssetController]
        Controller -->|Manage| Whitelist[(On-Chain Registry)]
    end

    subgraph "Cross-Chain Settlement"
        LogicV1 -->|Burn| Bridge[CrossChainBridgeMock]
        Bridge -->|Relay Message| DestChain[Destination Chain]
    end
```

## Core Components

### 1. Upgradeable Asset Core (UUPS Pattern)
We utilize the **Universal Upgradeable Proxy Standard (UUPS)** over Transparent Proxies for cost efficiency and simplicity in permission management.
- **Proxy**: Holds the state (balances, allowances).
- **Implementation**: Holds the logic. Can be swapped out by the `UPGRADER_ROLE` to fix bugs or add compliance features without migrating state.

### 2. The "Controller" Pattern
To separate "Token Mechanics" (ERC20 standard) from "Business Logic" (Compliance), we introduce an `AssetController`.
- **RWAToken**: Pure storage and standard interface.
- **AssetController**: implementation of complex whitelist logic, limit enforcement, and pause triggers.
- *Why?* Allows the compliance logic to be upgraded independently of the token contract.

### 3. Cross-Chain Settlement
Instead of a "wrapper" that locks tokens, AegisNet uses a **Burn-and-Mint** model for canonical settlement.
- **Chain A (Source)**: Tokens are BURNED.
- **Relayer**: Verifies transaction finality.
- **Chain B (Dest)**: Equivalent tokens are MINTED.
- *Benefit*: Eliminates "honeypot" risk of large bridge lockers. 

## Data Flow: Cross-Chain Transfer
1. User calls `crossChainTransfer(destChainId, amount)` on Chain A.
2. Contracts checks `whitelist` on both chains (simulated).
3. Tokens are burned on Chain A.
4. `CrossChainSent` event is emitted.
5. Off-chain Relayer detects event, verifies signatures.
6. Relayer calls `receiveCrossChain(amount, user)` on Chain B.
7. Tokens are minted on Chain B.
