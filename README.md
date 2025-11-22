# ArchiveMint

A decentralized data storage protocol built on the Stacks blockchain that tracks next-generation memory technology, non-volatile storage, and advanced persistence architecture through synthetic exposure via NFT-based tokenization.

## Overview

ArchiveMint is a Clarity smart contract that enables users to mint, trade, and manage NFTs representing various next-generation storage technologies. Each NFT encapsulates metadata about storage capacity, performance metrics, and technology type, creating a unique digital representation of advanced memory architectures.

## Features

- **NFT-Based Storage Representation**: Mint non-fungible tokens representing different storage technology types
- **Multiple Storage Technologies**: Support for 5 advanced storage types (NVMe, Optane, 3D-NAND, MRAM, ReRAM)
- **Comprehensive Metadata**: Track capacity (TB), performance scores, timestamps, and custom metadata URIs
- **Built-in Marketplace**: List, purchase, and trade storage NFTs with integrated peer-to-peer transactions
- **Metadata Management**: Update and freeze metadata to maintain data integrity
- **Analytics & Tracking**: Monitor total storage capacity, holdings per user, and distribution by storage type
- **Protocol Controls**: Administrative functions to enable/disable protocol operations
- **Ownership Verification**: Secure transfer and ownership validation mechanisms

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Token Standard**: Non-Fungible Token (NFT)

### Storage Technology Types

| Type | ID | Description |
|------|-----|-------------|
| NVMe | 1 | Non-Volatile Memory Express |
| Optane | 2 | Intel Optane Memory Technology |
| 3D-NAND | 3 | Three-Dimensional NAND Flash |
| MRAM | 4 | Magnetoresistive Random-Access Memory |
| ReRAM | 5 | Resistive Random-Access Memory |

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-token-owner | Caller is not the token owner |
| u102 | err-token-exists | Token ID already exists |
| u103 | err-token-not-found | Token does not exist |
| u104 | err-invalid-storage-type | Invalid storage type specified |
| u105 | err-metadata-frozen | Metadata is frozen and cannot be modified |
| u106 | err-listing-not-found | Marketplace listing not found |
| u107 | err-insufficient-payment | Payment amount is insufficient |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment and interaction)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ArchiveMint
```

2. Install dependencies:
```bash
cd ArchiveMint_contract
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Minting an Archive NFT

```clarity
;; Mint a new storage NFT
;; Parameters: storage-type, capacity-tb, performance-score, metadata-uri
(contract-call? .ArchiveMint mint-archive-nft u1 u1000 u95 "ipfs://QmExample...")

;; Returns: (ok u1) - The token ID of the newly minted NFT
```

### Transferring an NFT

```clarity
;; Transfer NFT from sender to recipient
(contract-call? .ArchiveMint transfer-archive-nft u1 tx-sender 'ST1RECIPIENT...)

;; Returns: (ok true)
```

### Listing an NFT for Sale

```clarity
;; List token #1 for 100 STX (in microSTX: 100000000)
(contract-call? .ArchiveMint list-for-sale u1 u100000000)

;; Returns: (ok true)
```

### Purchasing an NFT

```clarity
;; Purchase a listed NFT
(contract-call? .ArchiveMint purchase-archive-nft u1)

;; Automatically transfers STX to seller and NFT to buyer
;; Returns: (ok true)
```

### Querying Token Information

```clarity
;; Get token metadata
(contract-call? .ArchiveMint get-token-metadata u1)

;; Returns metadata including storage-type, capacity-tb, performance-score, etc.
```

## Contract Functions Documentation

### Public Functions

#### mint-archive-nft
```clarity
(mint-archive-nft (storage-type uint) (capacity-tb uint) (performance-score uint) (metadata-uri (string-ascii 256)))
```
Creates a new storage technology NFT with specified parameters.

**Parameters:**
- `storage-type`: Storage technology type (1-5)
- `capacity-tb`: Storage capacity in terabytes
- `performance-score`: Performance rating (0-100 recommended)
- `metadata-uri`: URI pointing to additional metadata (max 256 chars)

**Returns:** `(ok token-id)` or error

---

#### transfer-archive-nft
```clarity
(transfer-archive-nft (token-id uint) (sender principal) (recipient principal))
```
Transfers NFT ownership from sender to recipient.

**Parameters:**
- `token-id`: The ID of the token to transfer
- `sender`: Current owner's principal
- `recipient`: New owner's principal

**Returns:** `(ok true)` or error

---

#### list-for-sale
```clarity
(list-for-sale (token-id uint) (price uint))
```
Lists an NFT for sale in the marketplace.

**Parameters:**
- `token-id`: The ID of the token to list
- `price`: Sale price in microSTX

**Returns:** `(ok true)` or error

---

#### cancel-listing
```clarity
(cancel-listing (token-id uint))
```
Removes an NFT listing from the marketplace.

**Parameters:**
- `token-id`: The ID of the token listing to cancel

**Returns:** `(ok true)` or error

---

#### purchase-archive-nft
```clarity
(purchase-archive-nft (token-id uint))
```
Purchases a listed NFT, transferring STX to seller and NFT to buyer.

**Parameters:**
- `token-id`: The ID of the token to purchase

**Returns:** `(ok true)` or error

---

#### update-metadata-uri
```clarity
(update-metadata-uri (token-id uint) (new-uri (string-ascii 256)))
```
Updates the metadata URI for an unfrozen token.

**Parameters:**
- `token-id`: The ID of the token to update
- `new-uri`: New metadata URI

**Returns:** `(ok true)` or error

---

#### freeze-metadata
```clarity
(freeze-metadata (token-id uint))
```
Permanently freezes token metadata, preventing further updates.

**Parameters:**
- `token-id`: The ID of the token to freeze

**Returns:** `(ok true)` or error

---

#### toggle-protocol
```clarity
(toggle-protocol (enabled bool))
```
Enables or disables protocol operations (owner only).

**Parameters:**
- `enabled`: Boolean to enable/disable protocol

**Returns:** `(ok true)` or error

---

### Read-Only Functions

#### get-last-token-id
```clarity
(get-last-token-id)
```
Returns the ID of the most recently minted token.

**Returns:** `(ok uint)`

---

#### get-token-owner
```clarity
(get-token-owner (token-id uint))
```
Returns the owner of a specific token.

**Returns:** `(ok (optional principal))`

---

#### get-token-metadata
```clarity
(get-token-metadata (token-id uint))
```
Returns complete metadata for a token.

**Returns:** `(ok (optional {...}))`

---

#### get-listing
```clarity
(get-listing (token-id uint))
```
Returns marketplace listing information for a token.

**Returns:** `(ok (optional {price: uint, seller: principal}))`

---

#### get-user-holdings
```clarity
(get-user-holdings (user principal))
```
Returns the number of NFTs owned by a specific user.

**Returns:** `(ok uint)`

---

#### get-storage-type-count
```clarity
(get-storage-type-count (storage-type uint))
```
Returns the total number of NFTs minted for a specific storage type.

**Returns:** `(ok uint)`

---

#### get-total-storage-capacity
```clarity
(get-total-storage-capacity)
```
Returns the cumulative storage capacity across all minted NFTs.

**Returns:** `(ok uint)`

---

#### get-protocol-status
```clarity
(get-protocol-status)
```
Returns whether the protocol is currently enabled.

**Returns:** `(ok bool)`

---

#### get-token-uri
```clarity
(get-token-uri (token-id uint))
```
Returns the metadata URI for a specific token.

**Returns:** `(ok (string-ascii 256))` or error

## Deployment Guide

### Local Deployment (Clarinet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. The contract is automatically deployed in the local environment.

3. Interact with the contract:
```clarity
(contract-call? .ArchiveMint mint-archive-nft u1 u500 u90 "ipfs://metadata")
```

### Testnet Deployment

1. Configure your Stacks testnet account in `Clarinet.toml`:
```toml
[project]
name = "ArchiveMint"

[accounts.deployer]
mnemonic = "your mnemonic here"
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer (Testnet)](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Update configuration for mainnet
3. Deploy using:
```bash
clarinet deploy --mainnet
```

4. Important: Verify contract address and functionality before announcing

## Testing

### Run Unit Tests

```bash
cd ArchiveMint_contract
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode for Development

```bash
npm run test:watch
```

### Test Coverage Areas

- NFT minting with various storage types
- Ownership transfer validation
- Marketplace listing and purchasing
- Metadata update and freeze operations
- Access control and permissions
- Error handling for edge cases

## Security Notes

### Best Practices

1. **Ownership Verification**: All transfer and modification functions verify caller is the token owner
2. **Metadata Immutability**: Once frozen, metadata cannot be altered, ensuring data integrity
3. **Protocol Controls**: Contract owner can disable minting in emergency situations
4. **Payment Security**: STX transfers use built-in `stx-transfer?` function with atomic operations
5. **Input Validation**: Storage type is validated against predefined constants

### Known Limitations

- Metadata URIs are limited to 256 ASCII characters
- Once metadata is frozen, it cannot be unfrozen
- Protocol disable affects all users, not individual accounts
- No built-in royalty mechanism for secondary sales

### Security Recommendations

1. **Freeze Metadata**: After finalizing token metadata, use `freeze-metadata` to prevent unauthorized changes
2. **Verify Listings**: Always check listing price before purchasing
3. **Test Transactions**: Use testnet for testing before mainnet operations
4. **Backup Data**: Store metadata URIs in decentralized storage (IPFS, Arweave)
5. **Monitor Events**: Track contract interactions for unusual activity

### Audit Status

This contract has not undergone a formal security audit. Users should conduct their own security review and use at their own risk. Consider engaging professional auditors before deploying to mainnet with significant value.

## Architecture

### Data Structures

**NFT Token**: Unique identifier for each storage technology representation

**Token Metadata Map**:
- storage-type: Technology classification
- capacity-tb: Storage capacity in terabytes
- performance-score: Numerical performance rating
- timestamp: Block height at minting
- metadata-uri: External metadata reference
- frozen: Immutability flag

**Storage Listings Map**: Marketplace data (price, seller)

**User Holdings Map**: Token count per principal

**Storage Type Count Map**: Distribution statistics

### State Variables

- `last-token-id`: Incrementing counter for NFT IDs
- `protocol-enabled`: Global protocol status flag
- `total-storage-capacity`: Aggregate capacity metric

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Write tests for new functionality
4. Ensure all tests pass (`npm test`)
5. Submit a pull request with detailed description

## License

This project is available under the MIT License. See LICENSE file for details.

## Contact & Support

For questions, issues, or contributions:
- Open an issue on GitHub
- Review existing documentation
- Check Stacks community forums

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Inspired by next-generation storage technologies and decentralized data persistence architectures.

---

**Version**: 1.0.0
**Last Updated**: 2024
**Blockchain**: Stacks
**Language**: Clarity
