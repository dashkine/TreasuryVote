# TreasuryVote

A decentralized autonomous organization (DAO) treasury allocation voting system built on Stacks blockchain using Clarity smart contracts.

## Description

TreasuryVote is a democratic treasury management system that enables community members to propose, vote on, and execute treasury fund allocations. The system implements a robust voting mechanism with quorum requirements and approval thresholds to ensure responsible treasury management.

## Features

- **Voter Registration**: Community members can register to participate in governance
- **Proposal Creation**: Registered voters can create treasury allocation proposals
- **Democratic Voting**: Time-bound voting periods with transparent vote tracking
- **Quorum Requirements**: 50% voter participation required for proposal validity
- **Approval Thresholds**: 60% approval rate needed for proposal execution
- **Treasury Management**: Secure fund deposits and allocations
- **Execution Controls**: Automated execution of passed proposals
- **Transparency**: All votes and proposals are publicly readable

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Voting Period**: 1,440 blocks (~1 day)
- **Quorum Threshold**: 50% of registered voters
- **Approval Threshold**: 60% of votes cast

## Smart Contract Architecture

### Data Structures

- **Proposals**: Store proposal details including proposer, recipient, amount, title, description, voting period, and vote counts
- **Votes**: Track individual voter choices for each proposal
- **Voters**: Manage voter registration and voting power

### Key Constants

```clarity
VOTING_PERIOD: 1440 blocks (~1 day)
QUORUM_THRESHOLD: 50% participation required
APPROVAL_THRESHOLD: 60% approval needed
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) - For running tests
- [Stacks CLI](https://docs.stacks.co/build/command-line-interface) - For deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TreasuryVote
```

2. Install dependencies:
```bash
cd TreasuryVote_contract
npm install
```

3. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register as Voter

```clarity
(contract-call? .TreasuryVote register-voter)
```

### Create Treasury Allocation Proposal

```clarity
(contract-call? .TreasuryVote create-proposal
  'SP1ABCD...  ; recipient address
  u1000000     ; amount in microSTX
  "Community Grant"
  "Funding for community development project"
)
```

### Vote on Proposal

```clarity
;; Vote in favor
(contract-call? .TreasuryVote vote u1 true)

;; Vote against
(contract-call? .TreasuryVote vote u1 false)
```

### Execute Passed Proposal

```clarity
(contract-call? .TreasuryVote execute-proposal u1)
```

### Query Proposal Status

```clarity
(contract-call? .TreasuryVote get-proposal u1)
(contract-call? .TreasuryVote has-proposal-passed u1)
```

## Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `register-voter` | Register to participate in voting | None |
| `create-proposal` | Create new treasury allocation proposal | `recipient`, `amount`, `title`, `description` |
| `vote` | Vote on an active proposal | `proposal-id`, `vote-for` (bool) |
| `execute-proposal` | Execute a passed proposal | `proposal-id` |
| `deposit-to-treasury` | Deposit funds to treasury (admin only) | `amount` |

### Read-Only Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `get-proposal` | Get proposal details | `proposal-id` |
| `get-voter` | Get voter information | `voter` (principal) |
| `get-vote` | Get specific vote details | `proposal-id`, `voter` |
| `get-proposal-counter` | Get total number of proposals | None |
| `get-total-voters` | Get number of registered voters | None |
| `get-treasury-balance` | Get current treasury balance | None |
| `has-proposal-passed` | Check if proposal meets passing criteria | `proposal-id` |

## Deployment Guide

### Local Deployment (Devnet)

1. Start local devnet:
```bash
clarinet integrate
```

2. Deploy contract:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR_UNAUTHORIZED` | Caller not authorized for this action |
| u101 | `ERR_PROPOSAL_NOT_FOUND` | Proposal ID does not exist |
| u102 | `ERR_PROPOSAL_EXPIRED` | Voting period has ended |
| u103 | `ERR_PROPOSAL_NOT_ACTIVE` | Proposal voting period still active |
| u104 | `ERR_ALREADY_VOTED` | User has already voted on this proposal |
| u105 | `ERR_INSUFFICIENT_FUNDS` | Treasury has insufficient funds |
| u106 | `ERR_PROPOSAL_NOT_PASSED` | Proposal did not meet passing requirements |
| u107 | `ERR_PROPOSAL_ALREADY_EXECUTED` | Proposal has already been executed |
| u108 | `ERR_INVALID_AMOUNT` | Invalid amount specified |

## Security Notes

### Governance Security

- **Quorum Protection**: Requires 50% voter participation to prevent governance attacks by small groups
- **Super-majority Requirements**: 60% approval threshold ensures broad community consensus
- **Time-locked Voting**: 1-day voting periods provide adequate deliberation time
- **Single Vote Enforcement**: Prevents double voting through vote tracking

### Access Control

- **Voter Registration**: Only registered voters can create proposals and vote
- **Admin Controls**: Treasury deposits restricted to contract owner
- **Execution Guards**: Multiple checks prevent unauthorized proposal execution

### Economic Security

- **Balance Verification**: Proposals cannot exceed available treasury funds
- **Execution Protection**: Proposals can only be executed once
- **Amount Validation**: Zero and negative amounts are rejected

### Best Practices

1. **Thoroughly Review Proposals**: Examine recipient addresses and amounts before voting
2. **Active Participation**: Maintain voter engagement to ensure effective governance
3. **Regular Treasury Monitoring**: Track treasury balance and allocation history
4. **Security Audits**: Consider professional security audits before mainnet deployment

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new features
4. Ensure all tests pass
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions and support:
- Create an issue in the repository
- Review the Clarity documentation
- Join the Stacks community forums

---

*Built with ❤️ using Clarity on Stacks*