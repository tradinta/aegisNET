# Architectural Decisions Records (ADR)

## ADR-001: Use of UUPS over Transparent Proxy Pattern

### Context
We need to support upgradeability for the RWA tokens to handle changing regulatory requirements.

### Decision
We chose **UUPS (Universal Upgradeable Proxy Standard)**.

### Rationale
- **Gas Efficiency**: UUPS places the upgrade logic in the implementation, removing the overhead of the `ProxyAdmin` contract read on every call.
- **Safety**: UUPS requires the new implementation to explicitly support upgrades, reducing the risk of accidental bricking (upgrading to a non-upgradeable contract).
- **Simplicity**: Easier permission management; the `UPGRADER_ROLE` is stored in the same storage slot context.

---

## ADR-002: Separation of Token and Controller Logic

### Context
Complex compliance rules (whitelist, transfer limits, jurisdiction checks) bloat the ERC20 standard and make gas costs unpredictable.

### Decision
Separate the `AssetController` from the `RWAToken`.

### Rationale
- **Modularity**: Compliance rules can be swapped entirely without touching the core token storage.
- **Gas**: Simple transfers can be optimized if compliance checks are toggled off or simplified in the Controller.

---

## ADR-003: Burn-and-Mint for Cross-Chain Settlement

### Context
Lock-and-Mint bridges create massive "honeypots" on the source chain, which are prime targets for hacks.

### Decision
Use **Burn-and-Mint** mechanics where possible.

### Rationale
- **Security**: No funds are locked. The liability moves with the token.
- **Capital Efficiency**: No need to maintain idle liquidity on the source chain.
