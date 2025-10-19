# Decentralized Identity Registry

A decentralized identity management system built on Rootstock that allows users to create and manage their on-chain profiles linked to their wallet addresses.

## Features

- **Create Profile**: Users can create decentralized profiles with name, bio, and avatar
- **Update Profile**: Modify profile information anytime
- **Search Profiles**: Find profiles by name (case-insensitive)
- **Censorship Resistant**: All data stored on-chain
- **Verifiable**: Profiles are linked to wallet addresses
- **Gas Optimized**: Efficient storage and retrieval

## Smart Contract Functions

### Core Functions
- `createProfile(name, bio, avatar)` - Create a new profile
- `updateProfile(name, bio, avatar)` - Update entire profile
- `updateName(name)` - Update only the name
- `updateBio(bio)` - Update only the bio
- `updateAvatar(avatar)` - Update only the avatar
- `deleteProfile()` - Delete profile (sets exists to false)

### Query Functions
- `getProfile(address)` - Get profile for an address
- `hasProfile(address)` - Check if profile exists
- `getTotalProfiles()` - Get total number of profiles
- `getAllRegisteredAddresses()` - Get all registered addresses
- `getRegisteredAddresses(offset, limit)` - Get addresses with pagination
- `searchProfilesByName(term)` - Search profiles by name

## Deployment Instructions

### Prerequisites
1. Install Foundry: https://book.getfoundry.sh/getting-started/installation
2. Get Rootstock testnet RBTC from faucet: https://faucet.testnet.rsk.co/
3. Set up your private key as an environment variable

### Environment Setup
```bash
# Set your private key (without 0x prefix)
export PRIVATE_KEY="your_private_key_here"

# Optional: Set Rootstock API key for verification
export ROOTSTOCK_API_KEY="your_api_key_here"
```

### Deploy to Rootstock Testnet
```bash
# Compile contracts
forge build

# Run tests
forge test

# Deploy to Rootstock Testnet
forge script script/DeployDecentralizedIdentityRegistry.s.sol:DeployDecentralizedIdentityRegistry --rpc-url rootstock_testnet --broadcast --verify

# Or deploy without verification
forge script script/DeployDecentralizedIdentityRegistry.s.sol:DeployDecentralizedIdentityRegistry --rpc-url rootstock_testnet --broadcast
```

### Verify Contract (Optional)
```bash
forge verify-contract <CONTRACT_ADDRESS> src/DecentralizedIdentityRegistry.sol:DecentralizedIdentityRegistry --chain-id 31 --etherscan-api-key $ROOTSTOCK_API_KEY
```

## Testing

Run the comprehensive test suite:
```bash
forge test
```

Run tests with gas reporting:
```bash
forge test --gas-report
```

## Contract Details

- **Network**: Rootstock Testnet
- **Chain ID**: 31
- **Currency**: tRBTC
- **RPC URL**: https://public-node.testnet.rsk.co
- **Explorer**: https://explorer.testnet.rsk.co

## Gas Optimization

The contract is optimized for gas efficiency:
- Uses efficient storage patterns
- Implements pagination for large datasets
- Optimized string operations
- Minimal external calls

## Security Features

- Only profile owners can modify their profiles
- Input validation for all parameters
- Length limits to prevent gas issues
- Proper access control modifiers

## Events

- `ProfileCreated(address indexed user, string name, uint256 timestamp)`
- `ProfileUpdated(address indexed user, string name, uint256 timestamp)`
- `ProfileDeleted(address indexed user, uint256 timestamp)`

## Next Steps

After deployment, you can:
1. Integrate with the frontend application
2. Add additional profile fields
3. Implement profile verification mechanisms
4. Add social features like following/followers
5. Implement profile badges or achievements