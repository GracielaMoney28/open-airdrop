# Open Airdrop

Smart contract suite for airdrop with a focus on user privacy, verifiability, and low-friction UX.

## Overview

Open Airdrop is a decentralized token distribution platform built on the Stacks blockchain. It enables projects to distribute tokens fairly and transparently while maintaining recipient privacy through cryptographic proofs and providing a seamless user experience.

## Features

- **Privacy-Preserving**: Merkle tree-based eligibility verification without exposing full recipient lists
- **Verifiable Claims**: Cryptographic proof validation for airdrop eligibility
- **Low-Friction UX**: Simple claim process with minimal steps
- **Fraud Prevention**: One-time claim enforcement per eligible address
- **Flexible Distribution**: Support for multiple airdrop campaigns
- **On-Chain Registry**: Transparent tracking of all claims and distributions

## Architecture

The system provides comprehensive airdrop functionality:
- Merkle tree-based eligibility proofs
- On-chain registry for claim tracking
- Multi-campaign support
- Automated token distribution
- Admin controls for campaign management

## Smart Contracts

### airdrop-registry
On-chain registry maintaining records for airdrop and proofs. This contract handles:
- Airdrop campaign creation and management
- Merkle root storage for privacy-preserving eligibility
- Claim validation and processing
- Distribution tracking and auditing
- Registry of all eligible participants and claims
- Campaign lifecycle management

## Use Cases

- **Token Launches**: Fair distribution of new tokens to communities
- **Community Rewards**: Reward active community members
- **Governance Token Distribution**: Distribute voting tokens to stakeholders
- **Retroactive Rewards**: Reward early adopters and contributors
- **Marketing Campaigns**: Attract new users through token incentives
- **Liquidity Mining**: Bootstrap liquidity pools with token rewards

## Technology Stack

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Proof System**: Merkle tree-based eligibility verification

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Git

### Installation

```bash
git clone <repository-url>
cd open-airdrop
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy locally
clarinet integrate
```

## Airdrop Process

1. **Campaign Creation**: Admin creates airdrop campaign with token allocation
2. **Merkle Root Setup**: Set merkle root containing all eligible addresses
3. **Claim Period**: Users submit merkle proofs to claim tokens
4. **Verification**: Contract validates proof against stored merkle root
5. **Distribution**: Tokens automatically transferred upon successful verification
6. **Registry Update**: Claim recorded in on-chain registry

## Privacy Features

- Merkle tree proofs allow verification without revealing full recipient list
- Only eligible users can claim tokens
- No on-chain exposure of unclaimed addresses
- Complete transparency for claimed addresses

## Security

Security measures include:
- Cryptographic proof validation
- One-time claim enforcement
- Admin-only campaign management
- Token allocation verification
- Time-locked campaign periods
- Comprehensive error handling

## Testing

Test coverage includes:
- Merkle proof validation
- Claim processing
- Double-claim prevention
- Campaign management
- Edge cases and error conditions

```bash
npm test
```

## Contributing

We welcome contributions! Please ensure:
- Tests pass completely
- Merkle proof logic is correct
- Documentation is thorough
- Security considerations are addressed

## License

MIT

## Contact

For questions or support, please open an issue in the repository.
