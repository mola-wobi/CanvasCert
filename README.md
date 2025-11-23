# CanvasCert

A Stacks blockchain smart contract that issues non-fungible tokens (NFTs) as on-chain certificates of authenticity and detailed provenance records for physical artwork.

## Overview

CanvasCert provides a decentralized solution for authenticating and tracking the ownership history of physical artwork. Each certificate is minted as a unique NFT on the Stacks blockchain, containing comprehensive metadata about the artwork and an immutable provenance trail that records every ownership transfer and significant event.

## Features

### Certificate Management
- **NFT Minting**: Issue unique certificates with comprehensive artwork metadata
- **SIP-009 Compliance**: Implements standard NFT functions for ecosystem compatibility
- **Metadata Storage**: On-chain storage of artwork title, artist, creation year, medium, dimensions, image hash, and certificate URI

### Provenance Tracking
- **Immutable History**: Automatic recording of all ownership transfers with timestamps
- **Custom Notes**: Token owners can add provenance entries with descriptive notes
- **Block Height Timestamps**: Uses Stacks block height for verifiable timing

### Authentication
- **Image Hash Verification**: Verify artwork authenticity by comparing SHA-256 hashes
- **Authorized Minters**: Multi-party minting support with role-based access control
- **Owner-Only Operations**: Strict access control for sensitive functions

### Access Control
- **Contract Owner Privileges**: Administrative functions for managing authorized minters
- **Token Owner Rights**: Only token owners can transfer or add provenance notes
- **Minter Authorization**: Flexible system for delegating minting permissions

## Technical Specifications

| Specification | Details |
|--------------|---------|
| Blockchain | Stacks |
| Language | Clarity |
| Clarity Version | 3 |
| NFT Standard | SIP-009 Compatible |
| Token Name | canvas-cert |
| Max Provenance Entries | 20 per token |

### Data Structures

**Artwork Metadata**
- `title`: string-ascii (100 chars)
- `artist`: string-ascii (100 chars)
- `creation-year`: uint
- `medium`: string-ascii (100 chars)
- `dimensions`: string-ascii (50 chars)
- `image-hash`: buff (32 bytes)
- `certificate-uri`: string-ascii (256 chars)

**Provenance Entry**
- `owner`: principal
- `timestamp`: uint (block height)
- `notes`: string-ascii (200 chars)

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-NOT-FOUND | Token or data not found |
| u102 | ERR-ALREADY-EXISTS | Resource already exists |
| u103 | ERR-NOT-TOKEN-OWNER | Caller is not the token owner |
| u104 | ERR-INVALID-INPUT | Invalid input parameters |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (for running tests)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CanvasCert
```

2. Install dependencies:
```bash
cd CanvasCert_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

## Usage Examples

### Minting a Certificate

```clarity
(contract-call? .CanvasCert mint-certificate
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
    "Starry Night"                                 ;; title
    "Vincent van Gogh"                             ;; artist
    u1889                                          ;; creation-year
    "Oil on canvas"                                ;; medium
    "73.7 cm x 92.1 cm"                           ;; dimensions
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; image-hash
    "https://example.com/certificate/1"           ;; certificate-uri
)
```

### Transferring a Certificate

```clarity
(contract-call? .CanvasCert transfer
    u1                                            ;; token-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; sender
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; recipient
)
```

### Adding a Provenance Note

```clarity
(contract-call? .CanvasCert add-provenance-note
    u1                                            ;; token-id
    "Exhibited at National Gallery, 2024"         ;; notes
)
```

### Verifying Authenticity

```clarity
(contract-call? .CanvasCert verify-certificate
    u1                                            ;; token-id
    0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; provided-hash
)
```

### Authorizing a Minter

```clarity
;; Add authorized minter (contract owner only)
(contract-call? .CanvasCert set-minter
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; minter
    true                                          ;; authorized
)

;; Remove authorized minter
(contract-call? .CanvasCert set-minter
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; minter
    false                                         ;; authorized
)
```

### Querying Data

```clarity
;; Get artwork metadata
(contract-call? .CanvasCert get-artwork-metadata u1)

;; Get provenance history
(contract-call? .CanvasCert get-provenance u1)

;; Get token owner
(contract-call? .CanvasCert get-owner u1)

;; Get token URI
(contract-call? .CanvasCert get-token-uri u1)

;; Check if address is authorized minter
(contract-call? .CanvasCert is-authorized-minter 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)

;; Get last minted token ID
(contract-call? .CanvasCert get-last-token-id)
```

## Contract Functions

### Public Functions

#### mint-certificate
Mints a new certificate NFT with complete artwork metadata.

**Parameters:**
- `recipient` (principal): Address to receive the NFT
- `title` (string-ascii 100): Artwork title
- `artist` (string-ascii 100): Artist name
- `creation-year` (uint): Year artwork was created
- `medium` (string-ascii 100): Artistic medium
- `dimensions` (string-ascii 50): Physical dimensions
- `image-hash` (buff 32): SHA-256 hash of artwork image
- `certificate-uri` (string-ascii 256): URI to certificate metadata

**Returns:** `(response uint uint)` - Token ID on success

**Authorization:** Contract owner or authorized minters only

---

#### transfer
Transfers certificate ownership and automatically records provenance.

**Parameters:**
- `token-id` (uint): ID of the certificate to transfer
- `sender` (principal): Current owner address
- `recipient` (principal): New owner address

**Returns:** `(response bool uint)`

**Authorization:** Token owner only (sender must be tx-sender)

---

#### add-provenance-note
Adds a custom note to the certificate's provenance history.

**Parameters:**
- `token-id` (uint): ID of the certificate
- `notes` (string-ascii 200): Descriptive note to add

**Returns:** `(response bool uint)`

**Authorization:** Token owner only

---

#### set-minter
Grants or revokes minting authorization for an address.

**Parameters:**
- `minter` (principal): Address to authorize/deauthorize
- `authorized` (bool): Authorization status

**Returns:** `(response bool uint)`

**Authorization:** Contract owner only

---

### Read-Only Functions

#### get-token-uri
Returns the certificate URI for a token (SIP-009 compliant).

**Parameters:** `token-id` (uint)

**Returns:** `(response (optional (string-ascii 256)) uint)`

---

#### get-owner
Returns the current owner of a token.

**Parameters:** `token-id` (uint)

**Returns:** `(response (optional principal) uint)`

---

#### get-last-token-id
Returns the ID of the most recently minted token.

**Parameters:** None

**Returns:** `(response uint uint)`

---

#### get-artwork-metadata
Returns complete metadata for a certificate.

**Parameters:** `token-id` (uint)

**Returns:** `(response (optional {...}) uint)`

---

#### get-provenance
Returns the complete provenance history for a certificate.

**Parameters:** `token-id` (uint)

**Returns:** `(response (optional (list 20 {...})) uint)`

---

#### is-authorized-minter
Checks if an address has minting authorization.

**Parameters:** `address` (principal)

**Returns:** `(response bool uint)`

---

#### verify-certificate
Verifies artwork authenticity by comparing image hashes.

**Parameters:**
- `token-id` (uint): Certificate to verify
- `provided-hash` (buff 32): Hash to compare against stored hash

**Returns:** `(response bool uint)` - `true` if hashes match

## Deployment Guide

### Local Development

1. Start the Clarinet console:
```bash
cd CanvasCert_contract
clarinet console
```

2. Run tests:
```bash
npm test
```

Or using Clarinet:
```bash
clarinet test
```

### Testnet Deployment

1. Configure your testnet wallet in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet wallet in `settings/Mainnet.toml`

2. Ensure sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Network Configuration Files

- **Devnet**: `CanvasCert_contract/settings/Devnet.toml`
- **Testnet**: `CanvasCert_contract/settings/Testnet.toml`
- **Mainnet**: `CanvasCert_contract/settings/Mainnet.toml`

## Security Notes

### Access Control
- The contract owner is set at deployment time to `tx-sender`
- Only the contract owner can authorize additional minters
- Token transfers require the sender to be the actual tx-sender
- Provenance notes can only be added by the current token owner

### Data Integrity
- Image hashes use 32-byte buffers (suitable for SHA-256)
- Provenance entries are append-only with a maximum of 20 entries per token
- Block height is used for tamper-proof timestamps
- All metadata is stored on-chain for permanence

### Recommended Practices
- Store artwork image hashes using SHA-256 for collision resistance
- Keep certificate URIs pointing to decentralized storage (IPFS, Arweave)
- Verify image hashes before accepting physical artwork
- Maintain secure control of authorized minter accounts
- Consider the 20-entry provenance limit for long-term ownership tracking

### Limitations
- Provenance history is limited to 20 entries per token
- String fields have maximum character limits
- No built-in mechanism for updating metadata after minting
- Contract owner cannot be transferred after deployment

## Testing

Run the test suite:

```bash
cd CanvasCert_contract
npm test
```

Tests are located in `CanvasCert_contract/tests/CanvasCert.test.ts`.

## Project Structure

```
CanvasCert/
├── README.md
├── CanvasCert_contract/
│   ├── Clarinet.toml
│   ├── package.json
│   ├── tsconfig.json
│   ├── vitest.config.js
│   ├── contracts/
│   │   └── CanvasCert.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   └── tests/
│       └── CanvasCert.test.ts
```

## License

See LICENSE file for details.

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.
