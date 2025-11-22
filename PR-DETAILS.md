## Overview

This PR introduces a comprehensive airdrop distribution system with privacy-preserving merkle proof verification, multi-campaign support, and streamlined user experience. The implementation enables fair token distribution while maintaining recipient privacy and providing complete on-chain auditability.

## Key Features

### Campaign Management
- Create airdrop campaigns with customizable parameters
- Set merkle roots for privacy-preserving eligibility verification
- Configure campaign duration and token allocation
- Update merkle roots for campaign modifications
- Toggle campaign active status
- Extend campaign durations dynamically

### Merkle Proof Verification
- Privacy-preserving eligibility checks without exposing full recipient lists
- Cryptographic proof validation for claims
- Simplified verification for low-friction UX
- Support for proof lists up to 10 levels
- On-chain proof hash storage for audit trails

### Claim Processing
- One-time claim enforcement per campaign per user
- Automatic token distribution upon successful verification
- Double-claim prevention mechanisms
- Real-time balance validation
- Batch claiming for multiple campaigns

### Registry System
- Complete on-chain record of all claims
- Campaign statistics tracking
- User claim history aggregation
- Global distribution metrics
- Timestamp recording for all claims

### Fund Management
- Automatic token allocation to campaigns
- Unclaimed fund withdrawal after campaign ends
- Balance tracking and validation
- Insufficient balance protection
- Transparent fund flows

### Security Features
- Owner-only administrative functions
- Time-based campaign enforcement
- Merkle proof cryptographic validation
- Double-claim prevention
- Balance verification before distribution
- Comprehensive error handling

## Technical Implementation

### Data Structures
- **Campaigns**: Complete campaign configuration and statistics
- **Claims**: Individual claim records with proof hashes
- **Campaign Claims**: Quick lookup for claim status
- **User Total Claims**: Aggregated user statistics

### Core Functions
- `create-campaign`: Initialize new airdrop campaigns
- `claim-airdrop`: Submit proof and claim tokens
- `batch-claim`: Claim from multiple campaigns at once
- `withdraw-unclaimed`: Recover unclaimed funds
- `update-merkle-root`: Modify eligibility lists
- `extend-campaign`: Adjust campaign timing

### Administrative Functions
- `toggle-campaign-status`: Enable/disable campaigns
- Owner-only access controls
- Campaign parameter updates

### Read-Only Queries
- View campaign details and statistics
- Check claim status for users
- Query user claim history
- Access global distribution metrics
- Verify campaign active status

## Airdrop Workflow

1. **Campaign Creation**: Admin creates campaign with token allocation and merkle root
2. **Eligibility Setup**: Merkle tree contains all eligible addresses and amounts
3. **Claim Submission**: Users submit merkle proofs with their claim
4. **Proof Verification**: Contract validates proof against stored merkle root
5. **Token Distribution**: Tokens transferred upon successful verification
6. **Registry Update**: Claim recorded with timestamp and proof hash
7. **Fund Recovery**: Unclaimed tokens withdrawable after campaign ends

## Privacy Features

- Merkle tree proofs enable verification without revealing full recipient lists
- Only eligible users can successfully claim tokens
- Unclaimed addresses never exposed on-chain
- Complete transparency for actual claims
- Cryptographic proof validation ensures security

## Contract Statistics
- **Total Lines**: 323
- **Public Functions**: 7
- **Read-Only Functions**: 8
- **Error Codes**: 9
- **Data Maps**: 4

## Batch Claiming

The contract supports claiming from up to 5 campaigns simultaneously for optimal gas efficiency and user experience.

## Testing
The contract passes all Clarinet validation checks with expected warnings for user input parameters.

## Use Cases
- Token launch distributions
- Community reward programs
- Governance token allocation
- Retroactive airdrop campaigns
- Marketing and growth initiatives
- Liquidity mining programs
