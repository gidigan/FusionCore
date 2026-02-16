# FusionCore

A smart contract system for managing fusion reactors, energy credits, power generation tracking, and research contributions in the fusion energy ecosystem on the Stacks blockchain.

## Overview

FusionCore provides blockchain-based primitives for fusion energy and breakthrough power generation technology. The contract enables transparent management of fusion reactors, tracks power generation events, rewards research contributions, and implements a fungible token system for energy credits (EGC).

## Features

- **Fusion Reactor Registry**: Register and manage fusion reactor assets with capacity tracking and status management
- **Power Generation Tracking**: Record and verify power generation events with efficiency ratings
- **Energy Credit Token (EGC)**: Fungible token system where energy producers earn credits (1 MWh = 100 EGC)
- **Research Contribution System**: Submit and verify research contributions with token rewards
- **Reactor Status Management**: Track reactor lifecycle states (active, inactive, maintenance, decommissioned)
- **Ownership Verification**: Built-in ownership tracking and authorization controls
- **Transfer Capabilities**: Transfer energy credits between participants

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: Fungible Token (FT)
- **Token Symbol**: EGC (Energy Credit)
- **Capacity Range**: 1 MW to 10,000 MW per reactor

### Contract Architecture

The contract implements the following data structures:

- **Reactors Map**: Stores reactor metadata including owner, name, capacity, status, total generation, and maintenance records
- **Power Generation Events**: Tracks individual energy production events with timestamp, amount, and efficiency ratings
- **Research Contributions**: Records research submissions with descriptions, credit awards, and verification status
- **Reactor Ownership**: Maps principals to their reactor ownership
- **Energy Credit Balances**: Tracks token holdings per account

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FusionCore
```

2. Navigate to the contract directory:
```bash
cd FusionCore_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Fusion Reactor

Register a new fusion reactor with a specified name and capacity:

```clarity
(contract-call? .FusionCore register-reactor "Fusion Reactor Alpha" u1000)
;; Returns: (ok u1) - reactor ID
```

Parameters:
- `name`: ASCII string (max 50 characters)
- `capacity`: Reactor capacity in megawatts (must be > 0)

### Record Power Generation

Record a power generation event and receive energy credits:

```clarity
(contract-call? .FusionCore record-power-generation u1 u500 u85)
;; Returns: (ok u1) - event ID
;; Mints: 50,000 EGC tokens (500 MWh * 100)
```

Parameters:
- `reactor-id`: The reactor's unique identifier
- `energy-amount`: Energy generated in megawatt-hours
- `efficiency-rating`: Efficiency percentage (0-100)

### Submit Research Contribution

Submit a research contribution for verification:

```clarity
(contract-call? .FusionCore submit-research-contribution
  u"Novel plasma confinement technique using magnetic field optimization"
  u10000)
;; Returns: (ok u1) - contribution ID
```

Parameters:
- `description`: UTF-8 string description (max 256 characters)
- `credits-requested`: Number of energy credits requested

### Verify Research Contribution (Owner Only)

Verify a research contribution and award credits:

```clarity
(contract-call? .FusionCore verify-research-contribution u1)
;; Returns: (ok true)
;; Mints the requested credits to the contributor
```

### Update Reactor Status

Change a reactor's operational status:

```clarity
(contract-call? .FusionCore update-reactor-status u1 u3)
;; Returns: (ok true)
;; Sets reactor to maintenance mode
```

Status codes:
- `u1`: Active
- `u2`: Inactive
- `u3`: Maintenance
- `u4`: Decommissioned

### Transfer Energy Credits

Transfer EGC tokens to another principal:

```clarity
(contract-call? .FusionCore transfer-credits u1000 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok true)
```

## Contract Functions Documentation

### Public Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `register-reactor` | `name: string-ascii 50`, `capacity: uint` | `(response uint uint)` | Register a new fusion reactor |
| `record-power-generation` | `reactor-id: uint`, `energy-amount: uint`, `efficiency-rating: uint` | `(response uint uint)` | Record power generation and mint credits |
| `submit-research-contribution` | `description: string-utf8 256`, `credits-requested: uint` | `(response uint uint)` | Submit research for verification |
| `verify-research-contribution` | `contribution-id: uint` | `(response bool uint)` | Verify contribution and award credits (owner only) |
| `update-reactor-status` | `reactor-id: uint`, `new-status: uint` | `(response bool uint)` | Update reactor operational status |
| `transfer-credits` | `amount: uint`, `recipient: principal` | `(response bool uint)` | Transfer energy credits to recipient |

### Read-Only Functions

| Function | Parameters | Returns | Description |
|----------|------------|---------|-------------|
| `get-reactor` | `reactor-id: uint` | Reactor details | Retrieve reactor information |
| `get-generation-event` | `event-id: uint` | Event details | Retrieve power generation event |
| `get-research-contribution` | `contribution-id: uint` | Contribution details | Retrieve research contribution |
| `get-energy-credit-balance` | `account: principal` | `uint` | Get EGC token balance |
| `get-total-reactors` | - | `uint` | Get total number of reactors |
| `get-total-energy-generated` | - | `uint` | Get cumulative energy generated |
| `get-total-research-contributions` | - | `uint` | Get total research submissions |
| `is-reactor-owner` | `owner: principal`, `reactor-id: uint` | `bool` | Check reactor ownership |
| `get-token-name` | - | `string` | Returns "Energy Credit" |
| `get-token-symbol` | - | `string` | Returns "EGC" |
| `get-total-supply` | - | `uint` | Get total EGC token supply |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-owner-only` | Function restricted to contract owner |
| `u101` | `err-not-found` | Resource not found |
| `u102` | `err-already-exists` | Resource already exists |
| `u103` | `err-insufficient-balance` | Insufficient token balance |
| `u104` | `err-reactor-inactive` | Reactor not in active status |
| `u105` | `err-invalid-amount` | Invalid amount parameter |
| `u106` | `err-unauthorized` | Unauthorized action |

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks testnet wallet in Clarinet:
```bash
clarinet integrate
```

2. Update the testnet settings in `settings/Testnet.toml` with your deployment parameters

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and update mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX tokens for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Verify the contract on the Stacks Explorer

### Configuration Files

The project includes environment-specific configuration:

- `settings/Devnet.toml` - Local development environment
- `settings/Testnet.toml` - Testnet deployment configuration
- `settings/Mainnet.toml` - Production deployment configuration

## Security Notes

### Access Control

- **Owner-Only Functions**: `verify-research-contribution` can only be called by the contract owner
- **Ownership Verification**: Power generation recording and status updates require reactor ownership
- **Authorization Checks**: All critical functions include authorization assertions

### Best Practices

1. **Reactor Registration**: Validate capacity parameters before registration (1-10,000 MW range enforced)
2. **Power Generation**: Only active reactors can record generation events
3. **Efficiency Ratings**: Automatically validated to be within 0-100% range
4. **Token Transfers**: Amount validation prevents zero or negative transfers
5. **Research Verification**: Contributions cannot be verified twice (prevents double-minting)

### Known Limitations

- Reactor metadata is immutable except for status and maintenance timestamps
- No built-in mechanism to deregister or transfer reactor ownership
- Research contribution verification is centralized to contract owner
- Energy credit minting is unlimited based on power generation claims

### Audit Recommendations

Before production deployment:

1. Conduct a professional smart contract security audit
2. Implement comprehensive unit and integration tests
3. Consider adding multi-signature requirements for owner functions
4. Add time-locks or governance mechanisms for critical operations
5. Implement reactor ownership transfer functionality if needed
6. Add maximum supply caps if token economics require it

## Token Economics

### Energy Credit Generation

- **Generation Ratio**: 1 MWh = 100 EGC tokens
- **Minting Mechanism**: Automatic minting upon power generation recording
- **Research Rewards**: Variable amounts based on contribution value (owner-determined)
- **Total Supply**: Unlimited (grows with energy generation and research rewards)

### Use Cases

- Track and trade renewable energy production
- Incentivize fusion energy research and development
- Create transparent power generation markets
- Enable peer-to-peer energy credit trading
- Reward breakthrough technology contributions

## Development

### Project Structure

```
FusionCore/
├── FusionCore_contract/
│   ├── contracts/
│   │   └── FusionCore.clar          # Main contract
│   ├── settings/
│   │   ├── Devnet.toml              # Development config
│   │   ├── Testnet.toml             # Testnet config
│   │   └── Mainnet.toml             # Mainnet config
│   ├── Clarinet.toml                # Clarinet configuration
│   ├── package.json                 # Node dependencies
│   └── tsconfig.json                # TypeScript config
└── README.md                        # Documentation
```

### Testing

Create tests in the `tests/` directory following Clarinet testing conventions:

```bash
clarinet test
```

### Local Console

Start an interactive Clarity REPL:

```bash
clarinet console
```

## License

This project's license should be specified by the project maintainers.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Version

Current version: 1.0.0

---

Built with Clarity on the Stacks blockchain.
