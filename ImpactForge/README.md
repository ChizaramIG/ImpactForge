# ImpactForge

A Bitcoin-native contribution and recognition platform built on Stacks blockchain.

## Overview

ImpactForge is a decentralized contribution system for managing contributor profiles, tracking initiative deliveries, and distributing tokens on-chain. The platform enables transparent recognition of impact and immutable contribution records backed by Bitcoin's security.

## Features

- **Contributor Onboarding**: Register new participants with initial impact levels
- **Initiative Management**: Ecosystem stewards can launch initiatives with token allocations and impact tiers
- **Delivery Tracking**: Contributors can commit to and deliver initiatives with verified records on-chain
- **Token Distribution**: Automatic allocation of tokens upon initiative delivery
- **Impact System**: Dynamic scoring based on accumulated contribution points
- **Transparent Analytics**: Read-only functions for querying contributor profiles, initiative details, and platform statistics

## Contract Functions

### Public Functions

#### `onboard-contributor`
Initializes a new contributor profile with default values.

**Returns:** `(ok true)` or error code

#### `launch-initiative (mission, token-allocation, impact-tier)`
Creates a new initiative (ecosystem steward only).

**Parameters:**
- `mission`: Initiative mission statement (max 50 characters)
- `token-allocation`: Token value for completion
- `impact-tier`: Difficulty/impact metric

**Returns:** New initiative ID or error code

#### `commit-to-initiative (initiative-id)`
Starts delivery tracking for a specific initiative.

**Parameters:**
- `initiative-id`: ID of the initiative to commit to

**Returns:** `(ok true)` or error code

#### `deliver-initiative (initiative-id, quality-score)`
Completes an initiative and distributes tokens.

**Parameters:**
- `initiative-id`: ID of the delivered initiative
- `quality-score`: Quality metric

**Returns:** `{ tokens, new-impact }` or error code

#### `withdraw-tokens`
Claims all accumulated tokens from delivered initiatives.

**Returns:** `{ withdrawn-tokens, remaining-tokens }` or error code

### Read-Only Functions

#### `get-contributor-profile (contributor)`
Retrieves complete profile data for a contributor.

#### `get-initiative-details (initiative-id)`
Returns details about a specific initiative.

#### `get-contributor-initiative-log (contributor, initiative-id)`
Fetches delivery and token status for a contributor's initiative.

#### `get-total-tokens-issued`
Returns total tokens distributed across the platform.

## Data Structures

### Contributor Profile
```clarity
{
  impact-level: uint,
  contribution-points: uint,
  tokens-earned: uint,
  initiatives-delivered: uint,
  last-contribution: uint
}
```

### Initiative
```clarity
{
  mission: (string-ascii 50),
  token-allocation: uint,
  impact-tier: uint,
  is-live: bool
}
```

### Initiative Log
```clarity
{
  delivery-status: uint,
  token-issued: bool,
  verification-block: uint
}
```

## Error Codes

- `u401` - Forbidden (not ecosystem steward)
- `u402` - Insufficient impact
- `u403` - Invalid initiative ID
- `u404` - Token already distributed
- `u405` - Initiative paused/inactive
- `u406` - Contributor already onboarded
- `u407` - Contributor not onboarded
- `u408` - Initiative not committed

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy impactforge
```

## Testing

Run the test suite:

```bash
clarinet test
```

## Use Cases

- **Open Source Projects**: Track and reward code contributions with tokens
- **DAOs**: Manage contributor compensation and impact measurement
- **Grant Programs**: Distribute funding based on deliverable completion
- **Community Building**: Incentivize community initiatives with transparent rewards
- **Research Initiatives**: Fund and track research projects with milestone-based payouts

## Benefits

- **Immutable Records**: All contributions permanently secured by Bitcoin
- **Transparent Distribution**: Complete audit trail of token issuance
- **Verifiable Impact**: On-chain proof of initiative delivery
- **Portable Reputation**: Contributors own their impact scores
- **Decentralized**: No central authority controlling contributions

## Token Economics

The platform uses a flexible token allocation system where:
- Each initiative has a customizable token allocation
- Contributors accumulate tokens across multiple initiatives
- Token allocations can represent project value or complexity
- Impact levels increase based on total contribution points

## Integration Examples

### Web3 Frontend
```javascript
// Onboard a new contributor
await contractCall({
  contractAddress: 'SP...',
  contractName: 'impactforge',
  functionName: 'onboard-contributor',
  functionArgs: []
});

// Commit to an initiative
await contractCall({
  contractAddress: 'SP...',
  contractName: 'impactforge',
  functionName: 'commit-to-initiative',
  functionArgs: [uintCV(initiativeId)]
});

// Deliver an initiative
await contractCall({
  contractAddress: 'SP...',
  contractName: 'impactforge',
  functionName: 'deliver-initiative',
  functionArgs: [uintCV(initiativeId), uintCV(qualityScore)]
});
```

## Governance

The ecosystem steward role can be transitioned to a DAO or multi-sig for decentralized initiative management. Future versions may include:
- Community voting on initiative proposals
- Peer review of deliveries
- Automated quality scoring mechanisms

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
