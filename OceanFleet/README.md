# OceanFleet - Maritime Trading Company Profit Distribution

A decentralized smart contract system for distributing trading voyage profits to ship investors on the Stacks blockchain.

## Overview

OceanFleet is a Clarity smart contract that manages a maritime trading company's profit distribution system. Investors can own vessels in the fleet and receive proportional profits from successful trading voyages. The contract is governed by a Fleet Admiral who manages expeditions and vessel registrations.

## Key Features

- **Vessel Ownership Management**: Track and transfer vessel ownership between investors
- **Voyage Expeditions**: Launch profitable trading expeditions with automatic profit calculation
- **Proportional Profit Distribution**: Profits distributed based on vessel ownership percentage
- **Withdrawal Tracking**: Prevent double withdrawals with built-in safeguards
- **Fleet Admiral Controls**: Centralized management for expedition launches and vessel registration

## Contract Architecture

### Constants

- `FLEET_ADMIRAL`: The contract deployer who has administrative privileges
- Error codes for various failure scenarios (400-406 range)

### Data Storage

- **total-fleet-vessels**: Total number of vessels in the fleet (default: 1,000,000)
- **voyage-expedition-id**: Counter for tracking expedition IDs
- **investor-vessels**: Maps investor addresses to their vessel count
- **voyage-expeditions**: Maps expedition IDs to expedition data
- **profit-withdrawals**: Tracks which investors have withdrawn from which expeditions

## Public Functions

### Administrative Functions (Fleet Admiral Only)

#### `register-vessel-ownership`
```clarity
(register-vessel-ownership (investor principal) (vessel-count uint))
```
Registers or updates an investor's vessel ownership.

**Parameters:**
- `investor`: The principal address of the investor
- `vessel-count`: Number of vessels to assign

**Requirements:**
- Only callable by Fleet Admiral
- Vessel count must be greater than 0

#### `launch-voyage-expedition`
```clarity
(launch-voyage-expedition (total-bounty uint))
```
Creates a new profitable voyage expedition.

**Parameters:**
- `total-bounty`: Total profit amount to be distributed

**Returns:** New expedition ID

**Requirements:**
- Only callable by Fleet Admiral
- Total bounty must be greater than 0

#### `end-expedition`
```clarity
(end-expedition (expedition-id uint))
```
Marks an expedition as no longer profitable (ends profit withdrawals).

**Parameters:**
- `expedition-id`: ID of the expedition to end

### Investor Functions

#### `transfer-vessels`
```clarity
(transfer-vessels (recipient principal) (vessel-count uint))
```
Transfer vessel ownership to another investor.

**Parameters:**
- `recipient`: Address to receive the vessels
- `vessel-count`: Number of vessels to transfer

**Requirements:**
- Sender must own sufficient vessels
- Vessel count must be greater than 0

#### `withdraw-profits`
```clarity
(withdraw-profits (expedition-id uint))
```
Withdraw profits from a specific expedition.

**Parameters:**
- `expedition-id`: ID of the expedition to withdraw from

**Returns:** Profit amount withdrawn

**Requirements:**
- Caller must own vessels
- Cannot withdraw twice from same expedition
- Expedition must still be profitable
- Must have profit share greater than 0

## Read-Only Functions

### `get-vessel-ownership`
```clarity
(get-vessel-ownership (investor principal))
```
Returns the number of vessels owned by an investor.

### `get-voyage-expedition`
```clarity
(get-voyage-expedition (expedition-id uint))
```
Returns expedition details including:
- `total-bounty`: Total profit for the expedition
- `bounty-per-vessel`: Profit per vessel
- `sailed-at`: Block height when expedition launched
- `is-profitable`: Whether profits can still be withdrawn

### `has-withdrawn-profits`
```clarity
(has-withdrawn-profits (expedition-id uint) (investor principal))
```
Checks if an investor has already withdrawn profits from an expedition.

### `get-total-fleet-vessels`
```clarity
(get-total-fleet-vessels)
```
Returns the total number of vessels in the fleet.

### `get-current-expedition-id`
```clarity
(get-current-expedition-id)
```
Returns the ID of the most recent expedition.

### `get-potential-profit`
```clarity
(get-potential-profit (investor principal) (expedition-id uint))
```
Calculates the potential profit for an investor from a specific expedition.

## Profit Distribution Model

Profits are distributed proportionally based on vessel ownership:

```
Investor Profit = (Investor Vessels / Total Fleet Vessels) × Total Expedition Bounty
```

For example:
- Total fleet: 1,000,000 vessels
- Investor owns: 50,000 vessels (5%)
- Expedition bounty: 1,000,000 STX
- Investor profit: 50,000 STX

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 400 | ERR_ADMIRAL_ONLY | Function can only be called by Fleet Admiral |
| 401 | ERR_NOT_INVESTOR | Caller does not own any vessels |
| 402 | ERR_INSUFFICIENT_VESSELS | Insufficient vessels for the operation |
| 403 | ERR_PROFIT_WITHDRAWN | Profits already withdrawn for this expedition |
| 404 | ERR_NO_PROFITS | No profits available to withdraw |
| 405 | ERR_INVALID_INVESTMENT | Invalid investment amount (zero or negative) |
| 406 | ERR_VOYAGE_NOT_FOUND | Expedition ID does not exist |

## Usage Examples

### For Fleet Admiral

```clarity
;; Register a new investor with 10,000 vessels
(contract-call? .oceanfleet register-vessel-ownership 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECGF7P0 u10000)

;; Launch a new expedition with 500,000 STX bounty
(contract-call? .oceanfleet launch-voyage-expedition u500000000000)

;; End an expedition
(contract-call? .oceanfleet end-expedition u1)
```

### For Investors

```clarity
;; Transfer 1,000 vessels to another investor
(contract-call? .oceanfleet transfer-vessels 'SP2HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECGF7P1 u1000)

;; Withdraw profits from expedition 1
(contract-call? .oceanfleet withdraw-profits u1)

;; Check vessel ownership
(contract-call? .oceanfleet get-vessel-ownership 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX17ECGF7P0)
```

## Security Considerations

1. **Centralization Risk**: The Fleet Admiral has significant control over the system
2. **No Token Integration**: The contract doesn't handle actual STX transfers automatically
3. **Immutable Fleet Size**: Total vessel count is fixed and cannot be changed
4. **No Vessel Validation**: No checks to ensure vessel registrations don't exceed total fleet size

## Deployment

This contract is written in Clarity for the Stacks blockchain. To deploy:

1. Ensure you have a Stacks wallet and STX for deployment fees
2. Use the Stacks CLI or a deployment tool like Clarinet
3. The deployer will automatically become the Fleet Admiral

## Contributing

When contributing to this contract, consider:
- Gas optimization for large-scale operations
- Adding events for better transaction tracking
- Implementing time-based expedition mechanics
- Adding vessel validation and fleet size management