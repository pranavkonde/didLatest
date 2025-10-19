# Decentralized Identity Registry Frontend

A modern Next.js frontend for the Decentralized Identity Registry dApp built on Rootstock.

## Features

- **Wallet Connection**: Connect with Rootstock wallets using RainbowKit
- **Profile Management**: Create, update, and delete decentralized profiles
- **Profile Search**: Search for profiles by name
- **Responsive Design**: Modern UI with Tailwind CSS
- **Dark Mode**: Built-in dark mode support
- **Real-time Updates**: Live profile data from the blockchain

## Tech Stack

- **Next.js 15**: React framework with App Router
- **TypeScript**: Type-safe development
- **Tailwind CSS**: Utility-first CSS framework
- **Wagmi**: React hooks for Ethereum
- **RainbowKit**: Wallet connection UI
- **Viem**: TypeScript interface for Ethereum
- **TanStack Query**: Data fetching and caching

## Getting Started

### Prerequisites

1. Node.js 18+ installed
2. A Rootstock wallet (MetaMask, WalletConnect, etc.)
3. Some tRBTC on Rootstock Testnet (get from faucet)

### Installation

1. Install dependencies:
```bash
npm install
```

2. Set up environment variables:
```bash
cp .env.example .env.local
```

3. Update `.env.local` with your values:
```env
NEXT_PUBLIC_WALLET_CONNECT_PROJECT_ID=your_wallet_connect_project_id
NEXT_PUBLIC_CONTRACT_ADDRESS=0x_your_deployed_contract_address
```

4. Get a WalletConnect Project ID:
   - Go to [WalletConnect Cloud](https://cloud.walletconnect.com/)
   - Create a new project
   - Copy the Project ID

5. Deploy the smart contract and update the contract address

### Development

Start the development server:
```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

### Building for Production

```bash
npm run build
npm start
```

## Usage

### Connecting Your Wallet

1. Click the "Connect Wallet" button
2. Select your preferred wallet
3. Approve the connection

### Creating a Profile

1. Ensure your wallet is connected
2. Fill in your profile information:
   - **Name**: Your display name (required, max 100 characters)
   - **Bio**: A short description about yourself (max 500 characters)
   - **Avatar URL**: Link to your profile picture (max 200 characters)
3. Click "Create Profile"
4. Confirm the transaction in your wallet

### Updating Your Profile

1. Click "Edit Profile" on your existing profile
2. Modify the fields you want to change
3. Click "Update Profile"
4. Confirm the transaction

### Searching Profiles

1. Enter a name in the search box
2. Click "Search"
3. View the results (addresses of matching profiles)

## Smart Contract Integration

The frontend integrates with the `DecentralizedIdentityRegistry` smart contract deployed on Rootstock Testnet.

### Contract Functions Used

- `createProfile(name, bio, avatar)` - Create a new profile
- `updateProfile(name, bio, avatar)` - Update entire profile
- `deleteProfile()` - Delete profile
- `getProfile(address)` - Get profile data
- `hasProfile(address)` - Check if profile exists
- `getTotalProfiles()` - Get total profile count
- `searchProfilesByName(term)` - Search profiles by name

## Network Configuration

The app is configured for Rootstock Testnet:
- **Chain ID**: 31
- **RPC URL**: https://public-node.testnet.rsk.co
- **Currency**: tRBTC
- **Explorer**: https://explorer.testnet.rsk.co

## Customization

### Adding New Features

1. Update the contract ABI in `src/lib/contract.ts`
2. Add new hooks in the main page component
3. Create new UI components as needed

### Styling

The app uses Tailwind CSS for styling. You can customize:
- Colors in `tailwind.config.js`
- Global styles in `src/app/globals.css`
- Component-specific styles

### Wallet Support

RainbowKit supports many wallets out of the box. To add custom wallets, update the configuration in `src/lib/wagmi.ts`.

## Troubleshooting

### Common Issues

1. **Wallet not connecting**: Ensure you're on Rootstock Testnet
2. **Transaction failing**: Check you have enough tRBTC for gas
3. **Profile not updating**: Wait for transaction confirmation
4. **Search not working**: Ensure the contract is deployed and address is correct

### Getting Testnet RBTC

Get testnet RBTC from the official faucet:
- [Rootstock Testnet Faucet](https://faucet.testnet.rsk.co/)

### Network Issues

If you have trouble connecting to Rootstock Testnet:
1. Add the network manually in your wallet
2. Use the RPC URL: `https://public-node.testnet.rsk.co`
3. Set Chain ID to `31`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

MIT License - see LICENSE file for details