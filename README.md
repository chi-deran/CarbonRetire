# CarbonRetire

A Clarity smart contract for permanently retiring carbon credits with transparent proof of environmental impact achievement on the Stacks blockchain.

## Overview

CarbonRetire provides an immutable, on-chain solution for carbon credit retirement, offering transparent verification of environmental impact. Each retirement is permanently recorded with comprehensive metadata including amount, timestamp, block height, and optional project information, creating an auditable trail of environmental contributions.

## Features

- **Carbon Credit Issuance**: Issue carbon credits with project details, vintage year, and amount
- **Credit Certification**: Owner-controlled certification process to validate legitimate credits
- **Permanent Retirement**: Retire carbon credits with immutable on-chain proof
- **User Tracking**: Complete tracking of individual user retirement history and totals
- **Global Statistics**: Track total carbon retired across the entire platform
- **Third-Party Verification**: Read-only functions enable external verification of retirements
- **Access Control**: Owner-only functions for certification and contract pause capabilities
- **Safety Features**: Contract pause mechanism and comprehensive validation checks

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Testing Framework**: Vitest with Clarinet SDK

### Data Structures

**Carbon Credits**
- `credit-id`: Unique identifier for each credit
- `issuer`: Principal that issued the credit
- `amount`: Quantity of carbon credits (in tons)
- `project-name`: Name of the carbon offset project (max 100 characters)
- `vintage-year`: Year the carbon offset was generated
- `certified`: Boolean indicating certification status
- `retired`: Boolean indicating retirement status

**Retirements**
- `retirement-id`: Unique identifier for each retirement event
- `credit-id`: Reference to the retired carbon credit
- `retiree`: Principal that retired the credit
- `amount`: Quantity retired
- `timestamp`: Stacks block height at retirement
- `reason`: Optional description for retirement (max 200 characters)
- `block-height`: Block height when retirement occurred

### Error Codes

- `u100` - `err-owner-only`: Action requires contract owner privileges
- `u101` - `err-not-found`: Credit or retirement record not found
- `u102` - `err-invalid-amount`: Invalid amount specified (zero or exceeds available)
- `u103` - `err-unauthorized`: Action not authorized (contract paused)
- `u104` - `err-already-retired`: Credit has already been retired
- `u105` - `err-invalid-credit`: Credit is not certified

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- Node.js (v18 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CarbonRetire
```

2. Navigate to the contract directory:
```bash
cd CarbonRetire_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify installation:
```bash
clarinet test
```

## Usage Examples

### Issuing a Carbon Credit

```clarity
(contract-call? .CarbonRetire issue-carbon-credit
  u1                              ;; credit-id
  u100                            ;; amount (100 tons)
  "Solar Farm Project Alpha"      ;; project-name
  u2024                           ;; vintage-year
)
```

### Certifying a Credit (Owner Only)

```clarity
(contract-call? .CarbonRetire certify-credit u1)
```

### Retiring Carbon Credits

```clarity
(contract-call? .CarbonRetire retire-carbon-credit
  u1                                          ;; credit-id
  u100                                        ;; amount to retire
  "Corporate carbon offset Q4 2024"          ;; reason
)
```

### Querying Credit Information

```clarity
;; Get specific carbon credit details
(contract-call? .CarbonRetire get-carbon-credit u1)

;; Get retirement details
(contract-call? .CarbonRetire get-retirement u0)

;; Get total carbon retired globally
(contract-call? .CarbonRetire get-total-carbon-retired)

;; Get user's total retired amount
(contract-call? .CarbonRetire get-user-retirement-total 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Verification

```clarity
;; Verify a retirement exists and retrieve its details
(contract-call? .CarbonRetire verify-retirement u0)
```

## Contract Functions Documentation

### Public Functions

#### `issue-carbon-credit`
Issues a new carbon credit to the blockchain.

**Parameters:**
- `credit-id` (uint): Unique identifier for the credit
- `amount` (uint): Quantity of carbon credits in tons
- `project-name` (string-ascii 100): Name of the offset project
- `vintage-year` (uint): Year the offset was generated

**Returns:** `(response bool uint)`

**Requirements:**
- Credit ID must not already exist
- Amount must be greater than zero

---

#### `certify-credit`
Certifies a carbon credit as legitimate (owner-only).

**Parameters:**
- `credit-id` (uint): ID of the credit to certify

**Returns:** `(response bool uint)`

**Requirements:**
- Must be called by contract owner
- Credit must exist

---

#### `retire-carbon-credit`
Permanently retires carbon credits with immutable on-chain proof.

**Parameters:**
- `credit-id` (uint): ID of the credit to retire
- `amount` (uint): Quantity to retire
- `reason` (string-ascii 200): Description of retirement purpose

**Returns:** `(response uint uint)` - Returns the retirement ID on success

**Requirements:**
- Contract must not be paused
- Credit must exist and be certified
- Credit must not already be retired
- Amount must be greater than zero and not exceed credit amount

---

#### `set-contract-paused`
Pauses or unpauses the contract (owner-only).

**Parameters:**
- `paused` (bool): True to pause, false to unpause

**Returns:** `(response bool uint)`

**Requirements:**
- Must be called by contract owner

---

### Read-Only Functions

#### `get-carbon-credit`
Retrieves details of a specific carbon credit.

**Parameters:**
- `credit-id` (uint): ID of the credit

**Returns:** `(optional { issuer: principal, amount: uint, project-name: (string-ascii 100), vintage-year: uint, certified: bool, retired: bool })`

---

#### `get-retirement`
Retrieves details of a specific retirement.

**Parameters:**
- `retirement-id` (uint): ID of the retirement

**Returns:** `(optional { credit-id: uint, retiree: principal, amount: uint, timestamp: uint, reason: (string-ascii 200), block-height: uint })`

---

#### `get-total-carbon-retired`
Returns the total amount of carbon retired globally.

**Returns:** `(response uint uint)`

---

#### `get-user-retirement-total`
Returns the total amount of carbon retired by a specific user.

**Parameters:**
- `user` (principal): The user's principal

**Returns:** `(response uint uint)`

---

#### `get-user-retirement-count`
Returns the number of retirement transactions by a user.

**Parameters:**
- `user` (principal): The user's principal

**Returns:** `(response uint uint)`

---

#### `get-user-retirement-at-index`
Retrieves a specific retirement ID for a user by index.

**Parameters:**
- `user` (principal): The user's principal
- `index` (uint): The index in the user's retirement list

**Returns:** `(optional { retirement-id: uint })`

---

#### `get-retirement-nonce`
Returns the next retirement ID to be issued.

**Returns:** `(response uint uint)`

---

#### `is-contract-paused`
Checks if the contract is currently paused.

**Returns:** `(response bool uint)`

---

#### `get-contract-owner`
Returns the contract owner's principal.

**Returns:** `(response principal uint)`

---

#### `verify-retirement`
Verifies if a retirement exists and returns its details.

**Parameters:**
- `retirement-id` (uint): ID of the retirement to verify

**Returns:** `(response { exists: bool, retirement: (optional retirement-data) } uint)`

---

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .CarbonRetire get-contract-owner)
```

### Testnet Deployment

1. Configure your network in `Clarinet.toml`:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Thoroughly test on testnet before mainnet deployment
2. Configure mainnet settings:
```bash
clarinet deployments generate --mainnet
```

3. Review and deploy:
```bash
clarinet deployments apply --mainnet
```

4. Verify deployment:
```bash
clarinet deployments check --mainnet
```

## Testing

Run the test suite:
```bash
npm test
```

Run tests with coverage:
```bash
npm run test:report
```

Watch mode for development:
```bash
npm run test:watch
```

## Security Notes

### Access Control
- Only the contract owner can certify credits and pause the contract
- The contract owner is set at deployment time and cannot be changed
- Credits must be certified before they can be retired

### Validation Checks
- All amounts are validated to be greater than zero
- Credits cannot be retired multiple times
- Retirement amounts cannot exceed the credit amount
- Contract can be paused to halt retirements in emergency situations

### Immutability Guarantees
- Retirement records are permanent and cannot be modified
- Block heights provide temporal proof of retirement
- All data is stored on-chain for maximum transparency

### Best Practices
1. **Credit Verification**: Always verify credits are certified before attempting retirement
2. **Owner Key Security**: Protect the contract owner private key with maximum security measures
3. **Testing**: Thoroughly test all operations on testnet before mainnet deployment
4. **Monitoring**: Monitor contract events and state changes regularly
5. **Documentation**: Keep detailed records of credit issuance and certification
6. **Audit Trail**: Use the reason field in retirements for comprehensive audit trails

### Known Considerations
- Once a credit is retired, it cannot be un-retired
- The contract owner role is permanent and set at deployment
- Pausing the contract only prevents new retirements, not queries
- Credit amounts are in whole units (not fractional)
- String fields have character limits (project-name: 100, reason: 200)

## License

ISC

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the repository.
