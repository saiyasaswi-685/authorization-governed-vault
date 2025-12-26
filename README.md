# Authorization-Governed Vault System for Controlled Asset Withdrawals

## Overview

This project implements an authorization-governed vault system where withdrawals
are allowed only after explicit on-chain validation of off-chain generated
authorizations.

The system is composed of two smart contracts with clearly separated
responsibilities:

- SecureVault: Holds funds and executes withdrawals
- AuthorizationManager: Validates and consumes withdrawal authorizations

This separation enforces strong security boundaries and prevents unauthorized or
replayed withdrawals.

---

## System Architecture

The architecture follows a two-contract design:

Off-chain signer generates a withdrawal authorization  
↓  
AuthorizationManager verifies and consumes the authorization  
↓  
SecureVault transfers funds to the recipient  

The vault never performs cryptographic verification and relies exclusively on the
AuthorizationManager for permission validation.

---

## Authorization Design

Each authorization is generated off-chain and is deterministically bound to:

- Vault contract address
- Blockchain network (chainId)
- Recipient address
- Withdrawal amount
- Unique nonce

Authorization identifier:

keccak256(
  abi.encode(
    vaultAddress,
    chainId,
    recipient,
    amount,
    nonce
  )
)

This ensures that authorizations:
- Cannot be reused
- Cannot be replayed on another vault
- Cannot be replayed on another network
- Are valid for exactly one successful withdrawal

---

## Replay Protection

Replay protection is enforced inside the AuthorizationManager contract:

- Each authorization identifier is stored after successful use
- Any reuse attempt causes a deterministic revert
- Authorization state is updated before any value transfer

This guarantees exactly-once execution for each authorization.

---

## Contract Responsibilities

### SecureVault
- Accepts native currency deposits from any address
- Requests authorization validation
- Executes withdrawals only after authorization approval
- Emits events for deposits and withdrawals

### AuthorizationManager
- Validates authorization authenticity
- Tracks authorization usage
- Prevents duplicate or replayed withdrawals
- Emits events when authorizations are consumed

---

## Security Properties and Invariants

- Vault balance never becomes negative
- Each authorization can be used only once
- Unauthorized callers cannot influence privileged state transitions
- State updates occur before external value transfers
- Cross-contract calls cannot produce duplicated effects
- Initialization logic executes exactly once via constructors

---

## Events and Observability

The system emits the following events:

- Deposit: Emitted when funds are deposited into the vault
- AuthorizationConsumed: Emitted when an authorization is used
- Withdrawal: Emitted when funds are withdrawn from the vault

These events provide full on-chain observability.

---

## Local Deployment (Docker)

### Prerequisites
- Docker
- Docker Compose

### Run the system

From the repository root:

docker-compose up --build

This will:
1. Start a local blockchain node
2. Compile the smart contracts
3. Deploy AuthorizationManager
4. Deploy SecureVault with the AuthorizationManager address
5. Output deployed contract addresses and network information to logs

RPC endpoint:
http://localhost:8545

---

## Assumptions and Limitations

- Authorization generation is performed off-chain
- Signer identity management is out of scope
- Only native blockchain currency is supported
- Automated tests are optional and not included

---

## Conclusion

This implementation demonstrates a secure, deterministic, and replay-safe
authorization-governed vault system. The clear separation of custody and
authorization logic preserves critical invariants even under adversarial
execution conditions.
