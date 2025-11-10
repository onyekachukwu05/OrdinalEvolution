# OrdinalEvolution 

> Dynamic NFTs that evolve based on Bitcoin blockchain metrics

OrdinalEvolution is a revolutionary NFT collection on the Stacks blockchain where each token evolves through multiple stages based on Bitcoin block data. Your NFT grows from an Egg to an Ancient being, creating a living, breathing connection between your collectible and Bitcoin's blockchain.

##  Features

- **5 Evolution Stages**: Egg → Hatchling → Juvenile → Adult → Ancient
- **Bitcoin Block-Based Evolution**: NFTs evolve based on real Bitcoin block data
- **Time-Locked Progression**: Each evolution requires ~1 day (144 blocks) of maturation
- **Rarity Scoring**: Unique rarity calculations based on blockchain metrics
- **Ownership Verification**: Only token owners can trigger evolution
- **Fully On-Chain**: All evolution logic lives on the Stacks blockchain

##  Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher
- [Stacks Wallet](https://www.hiro.so/wallet) for testing

##  Quick Start

### Installation

```bash
# Clone the repository
git clone https://github.com/onyekachukwu05/OrdinalEvolution.git
cd ordinal-evolution

# Install Clarinet (if not already installed)
# macOS
brew install clarinet

# Or download from releases
# https://github.com/hirosystems/clarinet/releases
```

### Local Development

```bash
# Check the contract
clarinet check

# Run tests
clarinet test

# Open Clarinet console for interactive testing
clarinet console

# Deploy to testnet
clarinet integrate
```

##  Contract Overview

### Core Functions

#### Minting
```clarity
(mint (name (string-ascii 64)))
```
Mint a new OrdinalEvolution NFT. Starts at the Egg stage.

- **Cost**: 1 STX (configurable)
- **Returns**: Token ID
- **Initial Stage**: Egg (Stage 0)

#### Evolution
```clarity
(evolve (token-id uint))
```
Evolve your NFT to the next stage.

- **Requirements**: 
  - Must be token owner
  - 144 blocks (~1 day) must pass since last evolution
  - Cannot be at max stage (Ancient)
- **Returns**: Success boolean

#### Query Functions
```clarity
(get-evolution-data (token-id uint))
(get-current-stage (token-id uint))
(calculate-evolution-eligibility (token-id uint))
(get-token-uri (token-id uint))
(get-owner (token-id uint))
```

##  Usage Examples

### Minting an NFT

```clarity
;; In Clarinet console
(contract-call? .ordinal-evolution mint "Genesis Phoenix")
```

### Checking Evolution Status

```clarity
(contract-call? .ordinal-evolution calculate-evolution-eligibility u1)

;; Returns:
;; {
;;   eligible: true/false,
;;   blocks-until-eligible: uint,
;;   current-stage: uint,
;;   next-stage: uint
;; }
```

### Evolving Your NFT

```clarity
(contract-call? .ordinal-evolution evolve u1)
```

### Checking NFT Details

```clarity
(contract-call? .ordinal-evolution get-evolution-data u1)

;; Returns:
;; {
;;   stage: uint,
;;   birth-block: uint,
;;   last-evolution-block: uint,
;;   evolution-count: uint,
;;   bitcoin-hash-influence: uint,
;;   rarity-score: uint
;; }
```

##  Evolution Stages

| Stage | Name | Block Requirement | Description |
|-------|------|-------------------|-------------|
| 0 | Egg | Birth | Your journey begins |
| 1 | Hatchling | 144 blocks | First signs of life |
| 2 | Juvenile | 288 blocks | Growing stronger |
| 3 | Adult | 432 blocks | Fully matured |
| 4 | Ancient | 576 blocks | Maximum evolution |

##  Project Structure

```
ordinal-evolution/
├── contracts/
│   ├── ordinal-evolution.clar    # Main NFT contract
│   └── traits/
│       └── nft-trait.clar        # NFT trait definition
├── tests/
│   └── ordinal-evolution.test.ts # Contract tests
├── settings/
│   └── Devnet.toml               # Network configuration
├── Clarinet.toml                 # Project configuration
└── README.md
```

##  Security Considerations

- **Ownership Verification**: Only token owners can evolve their NFTs
- **Time Locks**: Evolution requires minimum block height intervals
- **Max Supply**: Configurable supply cap prevents unlimited minting
- **Admin Controls**: Restricted to contract owner for critical parameters

##  Roadmap

- [ ] Core evolution mechanics
- [ ] Bitcoin block integration
- [ ] Enhanced rarity algorithms using Bitcoin hash data
- [ ] Visual trait generation based on evolution
- [ ] Marketplace integration
- [ ] Staking rewards for Ancient stage NFTs
- [ ] Cross-chain bridges
- [ ] Community governance