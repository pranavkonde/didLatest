# Decentralized Identity Registry dApp

A complete decentralized identity management system built on Rootstock that allows users to create and manage their on-chain profiles linked to their wallet addresses. This project demonstrates how to build a full-stack dApp with smart contracts and a modern React frontend.

## 🚀 Features

### Smart Contract Features
- **Create Profile**: Users can create decentralized profiles with name, bio, and avatar
- **Update Profile**: Modify profile information anytime
- **Delete Profile**: Remove profile (sets exists to false)
- **Search Profiles**: Find profiles by name (case-insensitive)
- **Pagination**: Efficient retrieval of large datasets
- **Events**: Track all profile operations with events
- **Gas Optimized**: Efficient storage and retrieval patterns

### Frontend Features
- **Wallet Connection**: Connect with Rootstock wallets using RainbowKit
- **Profile Management**: Create, update, and delete profiles
- **Profile Search**: Search for profiles by name
- **Responsive Design**: Modern UI with Tailwind CSS
- **Dark Mode**: Built-in dark mode support
- **Real-time Updates**: Live profile data from the blockchain
- **Transaction Status**: Real-time transaction feedback

## 🏗️ Architecture

```
didLatest/
├── Contract/                 # Smart Contract (Foundry)
│   ├── src/
│   │   └── DecentralizedIdentityRegistry.sol
│   ├── test/
│   │   └── DecentralizedIdentityRegistry.t.sol
│   ├── script/
│   │   └── DeployDecentralizedIdentityRegistry.s.sol
│   └── foundry.toml
└── frontend/                # Frontend (Next.js)
    ├── src/
    │   ├── app/
    │   │   ├── page.tsx
    │   │   ├── layout.tsx
    │   │   └── providers.tsx
    │   └── lib/
    │       ├── wagmi.ts
    │       └── contract.ts
    └── package.json
```

## 🛠️ Tech Stack

### Smart Contract
- **Solidity**: Smart contract language
- **Foundry**: Development framework
- **Forge**: Testing and deployment
- **Rootstock**: Bitcoin-secured smart contract platform

### Frontend
- **Next.js 15**: React framework with App Router
- **TypeScript**: Type-safe development
- **Tailwind CSS**: Utility-first CSS framework
- **Wagmi**: React hooks for Ethereum
- **RainbowKit**: Wallet connection UI
- **Viem**: TypeScript interface for Ethereum
- **TanStack Query**: Data fetching and caching

## 🚀 Quick Start

### Prerequisites

1. **Node.js 18+** installed
2. **Foundry** installed ([Installation Guide](https://book.getfoundry.sh/getting-started/installation))
3. **A Rootstock wallet** (MetaMask, WalletConnect, etc.)
4. **tRBTC on Rootstock Testnet** ([Get from faucet](https://faucet.testnet.rsk.co/))

### 1. Clone and Setup

```bash
git clone <repository-url>
cd didLatest
```

### 2. Smart Contract Setup

```bash
cd Contract

# Install dependencies
forge install

# Run tests
forge test

# Set up environment variables
export PRIVATE_KEY="your_private_key_here"
export ROOTSTOCK_API_KEY="your_api_key_here" # Optional

# Deploy to Rootstock Testnet
forge script script/DeployDecentralizedIdentityRegistry.s.sol:DeployDecentralizedIdentityRegistry --rpc-url rootstock_testnet --broadcast --verify
```

### 3. Frontend Setup

```bash
cd ../frontend

# Install dependencies
npm install

# Set up environment variables
cp .env.example .env.local

# Update .env.local with your values:
# NEXT_PUBLIC_WALLET_CONNECT_PROJECT_ID=your_project_id
# NEXT_PUBLIC_CONTRACT_ADDRESS=0x_your_deployed_contract_address

# Start development server
npm run dev
```

### 4. Get WalletConnect Project ID

1. Go to [WalletConnect Cloud](https://cloud.walletconnect.com/)
2. Create a new project
3. Copy the Project ID to your `.env.local`

## 📖 Usage Guide

### For Users

1. **Connect Wallet**: Click "Connect Wallet" and select your preferred wallet
2. **Create Profile**: Fill in your name, bio, and avatar URL, then click "Create Profile"
3. **Update Profile**: Click "Edit Profile" to modify your information
4. **Search Profiles**: Use the search box to find profiles by name
5. **Delete Profile**: Click "Delete Profile" to remove your profile

### For Developers

#### Smart Contract Functions

```solidity
// Create a new profile
function createProfile(string memory name, string memory bio, string memory avatar) external

// Update entire profile
function updateProfile(string memory name, string memory bio, string memory avatar) external

// Update individual fields
function updateName(string memory name) external
function updateBio(string memory bio) external
function updateAvatar(string memory avatar) external

// Delete profile
function deleteProfile() external

// Query functions
function getProfile(address user) external view returns (Profile memory)
function hasProfile(address user) external view returns (bool)
function getTotalProfiles() external view returns (uint256)
function searchProfilesByName(string memory searchTerm) external view returns (address[] memory)
```

#### Frontend Integration

```typescript
// Read contract data
const { data: profile } = useReadContract({
  address: CONTRACT_ADDRESS,
  abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
  functionName: 'getProfile',
  args: [address],
});

// Write to contract
const { writeContract } = useWriteContract();

await writeContract({
  address: CONTRACT_ADDRESS,
  abi: DECENTRALIZED_IDENTITY_REGISTRY_ABI,
  functionName: 'createProfile',
  args: [name, bio, avatar],
});
```

## 🌐 Network Configuration

### Rootstock Testnet
- **Chain ID**: 31
- **RPC URL**: https://public-node.testnet.rsk.co
- **Currency**: tRBTC
- **Explorer**: https://explorer.testnet.rsk.co
- **Faucet**: https://faucet.testnet.rsk.co/

## 🧪 Testing

### Smart Contract Tests

```bash
cd Contract

# Run all tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run specific test
forge test --match-test testCreateProfile
```

### Frontend Tests

```bash
cd frontend

# Run tests (if configured)
npm test

# Run linting
npm run lint
```

## 🔧 Development

### Smart Contract Development

1. **Modify Contract**: Edit `src/DecentralizedIdentityRegistry.sol`
2. **Add Tests**: Create tests in `test/`
3. **Run Tests**: `forge test`
4. **Deploy**: Update deployment script and deploy

### Frontend Development

1. **Modify Components**: Edit files in `src/app/`
2. **Update Contract Integration**: Modify `src/lib/contract.ts`
3. **Add Features**: Create new components and hooks
4. **Test**: Run `npm run dev` and test in browser

## 📊 Gas Optimization

The smart contract is optimized for gas efficiency:

- **Efficient Storage**: Uses packed structs and mappings
- **Pagination**: Implements pagination for large datasets
- **String Operations**: Optimized string handling
- **Minimal External Calls**: Reduces gas costs

## 🔒 Security Features

- **Access Control**: Only profile owners can modify their profiles
- **Input Validation**: All parameters are validated
- **Length Limits**: Prevents gas issues with large inputs
- **Modifier Protection**: Proper access control modifiers

## 🚀 Deployment

### Smart Contract Deployment

```bash
# Deploy to Rootstock Testnet
forge script script/DeployDecentralizedIdentityRegistry.s.sol:DeployDecentralizedIdentityRegistry --rpc-url rootstock_testnet --broadcast --verify

# Verify contract (optional)
forge verify-contract <CONTRACT_ADDRESS> src/DecentralizedIdentityRegistry.sol:DecentralizedIdentityRegistry --chain-id 31 --etherscan-api-key $ROOTSTOCK_API_KEY
```

### Frontend Deployment

```bash
# Build for production
npm run build

# Deploy to Vercel
vercel

# Or deploy to any static hosting service
npm run export
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Rootstock](https://rootstock.io/) for the Bitcoin-secured smart contract platform
- [Foundry](https://book.getfoundry.sh/) for the development framework
- [Wagmi](https://wagmi.sh/) for React hooks
- [RainbowKit](https://www.rainbowkit.com/) for wallet connection UI
- [Next.js](https://nextjs.org/) for the React framework

## 📞 Support

If you have any questions or need help:

1. Check the documentation in each folder
2. Open an issue on GitHub
3. Join the Rootstock community

## 🔮 Future Enhancements

- [ ] Profile verification mechanisms
- [ ] Social features (following/followers)
- [ ] Profile badges and achievements
- [ ] Multi-chain support
- [ ] Profile templates
- [ ] Advanced search filters
- [ ] Profile analytics
- [ ] Integration with other dApps
