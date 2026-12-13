# Base Identity Hub

A decentralized identity and verifiable attestation protocol deployed on the Base L2 network. Base Identity Hub allows users to anchor human-readable handles on-chain and enables verified issuers to attach cryptographic attestations to wallet addresses for Web3 reputation scoring.

## Core Mechanics
* **Verifiable Attestations:** Whitelisted attesters can issue timestamped, schema-backed proofs (`bytes32 schemaHash`) to any wallet address, creating a composable on-chain reputation layer.
* **Sovereign Handle Registry:** Users can register unique on-chain handles with a minimal anti-spam fee that automatically routes to the protocol treasury.
* **Instant Revocation:** Issuers and protocol administrators retain the ability to revoke compromised or expired attestations without deleting historical audit logs.

## Architecture & Security
Developed using Solidity `0.8.37`. The protocol enforces strict access control modifiers (`onlyAdmin`, `whenNotHalted`) and applies the Checks-Effects-Interactions pattern across all treasury withdrawal functions to eliminate reentrancy risks.
