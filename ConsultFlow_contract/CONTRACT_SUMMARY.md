# ConsultFlow Smart Contract

## Overview
ConsultFlow is a tokenized registry for consulting frameworks and advisory method IP protection on the Stacks blockchain using Clarity 3.

## Key Features

### 1. **NFT-Based Ownership**
- Each consulting framework is represented as a unique SIP-009 compliant NFT
- Framework creators receive an NFT upon registration
- NFTs can be transferred, allowing ownership changes

### 2. **Framework Registration**
- Register consulting frameworks with title, description, category, and content hash
- Store content references (IPFS hashes) for off-chain content
- Set licensing prices and availability
- Track registration block height for provenance

### 3. **Licensing System**
- Purchase licenses to use consulting frameworks
- Prevents duplicate licensing (one license per user per framework)
- Automatic revenue split: creator receives payment minus platform fee (default 2.5%)
- Support for different license types
- Complete license tracking with timestamps and pricing

### 4. **Revenue Management**
- Automatic STX payments to framework creators
- Platform fee collection (2.5% default, adjustable up to 10%)
- Revenue tracking per framework
- Transparent payment distribution

### 5. **Social Features**
- Framework endorsements with 1-5 star ratings
- User comments and feedback
- Timestamped endorsements for trust building

### 6. **Framework Management**
- Update pricing and availability (creator only)
- Transfer ownership via NFT transfer
- Query framework details, licenses, and revenue
- Check license status for users

## Public Functions

### Write Functions
- `register-framework` - Register a new consulting framework
- `purchase-license` - Buy a license to use a framework
- `update-framework-pricing` - Update price and availability (creator only)
- `endorse-framework` - Rate and review a framework (1-5 stars)
- `transfer-framework` - Transfer framework ownership
- `update-platform-fee` - Update platform fee percentage (owner only)

### Read-Only Functions
- `get-framework` - Get framework details
- `get-framework-content` - Get content hash
- `has-license` - Check if user has license
- `get-license-details` - Get license information
- `get-endorsement` - Get user's endorsement
- `get-framework-revenue` - Get total revenue for framework
- `get-framework-count` - Get total number of frameworks
- `get-platform-fee` - Get current platform fee
- `get-framework-owner` - Get NFT owner

## Error Codes
- `u100` - Owner only operation
- `u101` - Framework not found
- `u102` - Unauthorized access
- `u103` - Already registered
- `u104` - Invalid price
- `u105` - Payment failed
- `u106` - Framework not for sale
- `u107` - Already licensed

## Use Cases

1. **Consultants**: Protect and monetize proprietary consulting methodologies
2. **Advisory Firms**: Register and license their frameworks to other consultants
3. **Knowledge Marketplaces**: Create a marketplace for consulting IP
4. **Professional Development**: License proven frameworks for learning
5. **Quality Assurance**: Use endorsements to identify high-quality frameworks

## Technical Details
- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Token Standard**: SIP-009 NFT
- **Payment Token**: STX
- **Compilation Status**: ✓ Verified and working

## Next Steps
1. Run `npm install` to install testing dependencies
2. Run `npm test` to execute the test suite
3. Deploy to testnet for integration testing
4. Consider adding: batch operations, framework categories, dispute resolution
