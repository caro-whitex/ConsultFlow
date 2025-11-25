# ConsultFlow

A tokenized registry for consulting frameworks and advisory method IP protection on the Stacks blockchain. ConsultFlow enables consultants to register, protect, and monetize their consulting frameworks and advisory methodologies as SIP-009 compliant NFTs.

## Overview

ConsultFlow provides a decentralized platform for intellectual property protection in the consulting industry. Consultants can register their proprietary frameworks as non-fungible tokens, set licensing terms, and earn revenue from users who wish to implement their methodologies.

## Features

- **Framework Registration**: Register consulting frameworks and advisory methodologies as SIP-009 NFTs
- **IP Protection**: Timestamped on-chain registration providing proof of ownership
- **Licensing System**: Sell licenses to users who want to implement your frameworks
- **Revenue Tracking**: Automatic tracking of licensing revenue per framework
- **Endorsement System**: Community-driven ratings and reviews for frameworks
- **Ownership Transfer**: Transfer framework ownership through NFT transfers
- **Content Storage**: IPFS hash storage for framework documentation
- **Platform Fees**: Configurable platform fee mechanism (default 2.5%)
- **Flexible Pricing**: Framework creators can update pricing and availability

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-009 NFT
- **Clarity Version**: 3
- **Contract Name**: ConsultFlow

### Data Structures

**Framework Registry**
- Creator principal
- Title (max 100 characters)
- Description (max 500 characters)
- Category (max 50 characters)
- Registration block height
- License price in microSTX
- Sale availability status

**Framework Licenses**
- Framework ID and licensee mapping
- License timestamp
- Price paid
- License type

**Framework Endorsements**
- Rating (1-5 scale)
- Comment (max 200 characters)
- Endorsement timestamp

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for development tools)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ConsultFlow
```

2. Navigate to the contract directory:
```bash
cd ConsultFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet checks:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Framework

```clarity
(contract-call? .ConsultFlow register-framework
  "Strategic Growth Framework"
  u"A comprehensive framework for scaling B2B SaaS companies"
  "Business Strategy"
  "QmX1234...hash"  ;; IPFS content hash
  u1000000         ;; 1 STX license price
  true)            ;; Available for sale
```

### Purchase a License

```clarity
(contract-call? .ConsultFlow purchase-license
  u1               ;; Framework ID
  "commercial")    ;; License type
```

### Update Framework Pricing

```clarity
(contract-call? .ConsultFlow update-framework-pricing
  u1               ;; Framework ID
  u2000000         ;; New price: 2 STX
  true)            ;; Still for sale
```

### Endorse a Framework

```clarity
(contract-call? .ConsultFlow endorse-framework
  u1               ;; Framework ID
  u5               ;; Rating (1-5)
  u"Excellent framework, highly recommend!")
```

### Transfer Framework Ownership

```clarity
(contract-call? .ConsultFlow transfer-framework
  u1               ;; Framework ID
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)  ;; New owner
```

## Contract Functions Documentation

### Public Functions

#### `register-framework`
Registers a new consulting framework as an NFT.

**Parameters:**
- `title` (string-ascii 100): Framework title
- `description` (string-utf8 500): Framework description
- `category` (string-ascii 50): Category classification
- `content-hash` (string-ascii 64): IPFS or content hash
- `license-price` (uint): Price in microSTX
- `for-sale` (bool): Whether framework is available for licensing

**Returns:** `(ok uint)` - Framework ID

#### `purchase-license`
Purchase a license to use a consulting framework.

**Parameters:**
- `framework-id` (uint): ID of the framework
- `license-type` (string-ascii 20): Type of license (e.g., "commercial", "personal")

**Returns:** `(ok true)` on success

**Payment:** Automatically transfers STX to framework creator (minus platform fee)

#### `update-framework-pricing`
Update framework pricing and availability (creator only).

**Parameters:**
- `framework-id` (uint): ID of the framework
- `new-price` (uint): New license price in microSTX
- `for-sale` (bool): Availability status

**Returns:** `(ok true)` on success

#### `endorse-framework`
Endorse and rate a framework.

**Parameters:**
- `framework-id` (uint): ID of the framework
- `rating` (uint): Rating from 1 to 5
- `comment` (string-utf8 200): Endorsement comment

**Returns:** `(ok true)` on success

#### `transfer-framework`
Transfer framework ownership (NFT transfer).

**Parameters:**
- `framework-id` (uint): ID of the framework
- `recipient` (principal): New owner address

**Returns:** `(ok true)` on success

#### `update-platform-fee`
Update platform fee percentage (contract owner only).

**Parameters:**
- `new-fee-percentage` (uint): Fee in basis points (e.g., 250 = 2.5%)

**Returns:** `(ok true)` on success

**Constraints:** Maximum fee is 10% (1000 basis points)

### Read-Only Functions

#### `get-framework`
Retrieve framework details.

**Parameters:** `framework-id` (uint)
**Returns:** Framework metadata or none

#### `get-framework-content`
Get framework content hash.

**Parameters:** `framework-id` (uint)
**Returns:** Content hash or none

#### `has-license`
Check if a user has a license for a framework.

**Parameters:** `framework-id` (uint), `user` (principal)
**Returns:** `(ok true)` or `(ok false)`

#### `get-license-details`
Get license information for a specific user.

**Parameters:** `framework-id` (uint), `licensee` (principal)
**Returns:** License details or none

#### `get-endorsement`
Get endorsement details from a specific endorser.

**Parameters:** `framework-id` (uint), `endorser` (principal)
**Returns:** Endorsement details or none

#### `get-framework-revenue`
Get total revenue generated by a framework.

**Parameters:** `framework-id` (uint)
**Returns:** `(ok uint)` - Total revenue in microSTX

#### `get-framework-count`
Get total number of registered frameworks.

**Returns:** `(ok uint)` - Framework count

#### `get-platform-fee`
Get current platform fee percentage.

**Returns:** `(ok uint)` - Fee in basis points

#### `get-framework-owner`
Get the current owner of a framework NFT.

**Parameters:** `framework-id` (uint)
**Returns:** Owner principal or none

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control
- Only framework creators can update pricing and availability
- Only NFT owners can transfer framework ownership
- Only contract owner can update platform fees

### Payment Security
- All STX transfers use native `stx-transfer?` function
- Platform fees are automatically calculated and distributed
- License purchases are atomic transactions

### Input Validation
- License prices must be greater than zero
- Ratings are constrained to 1-5 range
- Duplicate licenses are prevented
- Platform fees capped at 10% maximum

### Best Practices

1. **Content Storage**: Store framework content on IPFS for immutability and availability
2. **License Types**: Use clear license type naming conventions (e.g., "commercial", "personal", "enterprise")
3. **Pricing**: Set license prices carefully; consider market rates and value provided
4. **Endorsements**: Only endorse frameworks you have actually used or reviewed
5. **Ownership Transfer**: Verify recipient addresses before transferring framework ownership

### Known Limitations

- String lengths are fixed; titles limited to 100 characters, descriptions to 500
- No built-in dispute resolution mechanism
- License enforcement depends on off-chain implementation
- Framework content is referenced by hash only; actual content stored off-chain

## Error Codes

- `u100`: Owner-only operation
- `u101`: Framework not found
- `u102`: Unauthorized operation
- `u103`: Framework already registered
- `u104`: Invalid price or rating
- `u105`: Payment failed
- `u106`: Framework not for sale
- `u107`: License already purchased

## Contributing

Contributions are welcome. Please ensure:
- All Clarinet checks pass
- Code follows existing style conventions
- Security considerations are documented

## License

This project is provided as-is for consulting IP protection purposes.

## Support

For questions or issues, please open an issue in the repository.
