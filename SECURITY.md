# Security Design & Threat Model

## Philosophy
Security is not an afterthought; it is a first-class citizen in AegisNet. We assume **Zero Trust** for external inputs and **Least Privilege** for administrative roles.

## Threat Model

| Component | Threat | Impact | Mitigation Strategy |
|-----------|--------|--------|---------------------|
| **Asset Token** | Admin Key Compromise | Attacker mints infinite tokens | **Multi-Sig Governance** required for `MINTER_ROLE`. Timelock for `UPGRADER_ROLE`. |
| **Bridge** | Relayer Failure | User funds stuck in limbo | **Emergency Release** function triggerable by a Security Council after 7-day delay. |
| **Compliance** | Failed Sanctions Check | Illegal transfer occurs | **Atomic Checks**: Transfers revert if `isWhitelisted(to)` returns false. |
| **Upgrade** | Malicious Implementation | Contract self-destruct / logic takeover | **UUPS Safeguard**: New implementation must implement `proposeUpgrade` interface to prevent bricking. |

## Emergency Procedures

### 1. Circuit Breakers (Pausable)
Every asset contract inherits `Pausable`.
- **Trigger**: Detected anomaly (e.g., massive outflow in 1 block).
- **Action**: `COMPLIANCE_ROLE` calls `pause()`.
- **Effect**: All transfers, mints, and burns are reverted.

### 2. Access Control Split
We avoid a single "Super Admin".
- `UPGRADER_ROLE`: Can upgrade code. Held by Timelock.
- `MINTER_ROLE`: Can mint tokens. Held by Bridge/Controller.
- `COMPLIANCE_ROLE`: Can freeze accounts. Held by Legal/Compliance backend.
- `DEFAULT_ADMIN_ROLE`: Can grant/revoke roles. Held by Cold Storage Multi-Sig.

## Trust Assumptions
1. **Relayer Liveness**: We assume the off-chain relayer will eventually process events.
2. **Chain Finality**: We assume the underlying L1 (Ethereum/Polygon) does not reorg > 64 blocks.
