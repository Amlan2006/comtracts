# CeloReferEnhanced Deployment and Testing Guide

This guide covers how to deploy and test the CeloReferEnhanced smart contract system.

## Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation) installed
- Node.js and npm (for additional tooling)
- Git

## Quick Start

1. **Install dependencies:**
   ```bash
   make install
   # or
   forge install
   ```

2. **Build contracts:**
   ```bash
   make build
   # or
   forge build
   ```

3. **Run tests:**
   ```bash
   make test
   # or
   forge test
   ```

## Testing

### Running All Tests
```bash
# Basic test run
make test

# Verbose output
make test-verbose

# With gas reporting
make test-gas

# With coverage
make test-coverage
```

### Running Specific Tests
```bash
# Test specific contract
make test-contract CONTRACT=CeloReferEnhancedTest

# Test specific function
make test-specific TEST=testUserRegistration

# Test main contract only
make test-main

# Test NFT contract only
make test-nft

# Run integration tests
make test-integration
```

### Test Structure

- **`test/CeloReferEnhanced.t.sol`**: Main contract functionality tests
- **`test/ReputationNFT.t.sol`**: Soulbound NFT tests (separate contract)
- **`test/Integration.t.sol`**: End-to-end integration tests

## Local Deployment

### Start Local Node
```bash
# Start Anvil (local Ethereum node)
make anvil
# or
anvil --host 0.0.0.0 --port 8545
```

### Deploy Locally
```bash
# Deploy with mock tokens for testing
make deploy-local

# Or manually:
forge script script/DeployLocal.s.sol:DeployLocalScript \
  --rpc-url http://localhost:8545 \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
  --broadcast -vvv
```

The local deployment includes:
- Mock cUSD token with 1M supply
- CeloReferEnhanced contract with test configuration
- ReputationNFT contract
- Genesis user registration
- Test quests and active season
- Enterprise partner subscription for deployer
- Test reputation NFT minted for deployer

## Celo Mainnet Deployment

### Environment Setup
```bash
# Create environment file
make setup-env

# Edit .env file with your values
cp .env.example .env
```

Required environment variables:
```bash
CELO_RPC_URL=https://forno.celo.org
CELO_PRIVATE_KEY=your_private_key_here
ATTESTATION_SIGNER=0x...
TREASURY_ADDRESS=0x...
NFT_BASE_URI=https://api.celorefer.com/nft/
NFT_NAME="CeloRefer Reputation"
NFT_SYMBOL=CELOREFER
```

### Deploy to Celo
```bash
# Deploy to Celo mainnet (both contracts)
make deploy-celo

# Deploy only ReputationNFT (if CeloReferEnhanced is already deployed)
make deploy-nft

# Or manually:
forge script script/Deploy.s.sol:DeployScript \
  --rpc-url $CELO_RPC_URL \
  --private-key $CELO_PRIVATE_KEY \
  --broadcast --verify -vvv
```

### Simulate Deployment
```bash
# Test deployment without broadcasting
make simulate-deploy
```

## Contract Addresses

### Celo Mainnet
- **cUSD Token**: `0x765DE816845861e75A25fCA122bb6898B8B1282a`

### After Deployment
The deployment scripts will output the deployed contract addresses. Save these for your frontend integration.

## Testing Scenarios

### 1. Basic Referral Flow
```solidity
// Register genesis user
celoRefer.registerGenesis("GENESIS");

// Register referred user
celoRefer.register("GENESIS");

// Record action and distribute rewards
celoRefer.recordActionAndDistributeRewards(user, 1000 * 10**18);
```

### 2. Quest System
```solidity
// Create quest
celoRefer.createQuest("Test Quest", "Description", 5, 100 * 10**18);

// Complete quest by getting referrals
// Quest auto-completes when target is reached

// Claim reward
celoRefer.claimQuestReward(questId);
```

### 3. Seasonal Competition
```solidity
// Start season
celoRefer.startSeason(30 days, 10000 * 10**18, 5);

// Activity during season is tracked automatically

// End season
celoRefer.endSeason();

// Distribute rewards
celoRefer.distributeSeasonRewards(winners, amounts);
```

### 4. Reputation NFTs
```solidity
// Mint soulbound NFT
reputationNFT.mint(user);

// NFT is non-transferable
// Metadata reflects user's reputation
```



## Key Features Tested

### ✅ Core Functionality
- User registration (genesis and referred)
- Multi-level referral tracking (2 levels)
- Dynamic reward rates based on badge tiers
- Platform fee collection

### ✅ Badge System
- Bronze (0+ referrals): 5% + 2% rewards
- Silver (5+ referrals): 10% + 4% rewards  
- Gold (15+ referrals): 15% + 6% rewards
- Platinum (50+ referrals): 20% + 8% rewards

### ✅ Quest System
- Quest creation and management
- Automatic progress tracking
- Reward claiming mechanism

### ✅ Seasonal Competitions
- Season management
- Leaderboard tracking
- Prize distribution

### ✅ Partner System
- Partner authorization
- Subscription tiers (Free, Basic, Pro, Enterprise)
- Customization levels



### ✅ Reputation NFTs
- Soulbound token implementation
- Dynamic metadata
- Transfer restrictions

### ✅ Security Features
- Reentrancy protection
- Access controls
- Input validation
- Emergency functions

## Gas Optimization

The contracts are optimized for gas efficiency:
- Batch operations where possible
- Efficient storage patterns
- Minimal external calls
- Optimized loops and calculations

Run gas reports:
```bash
make test-gas
```

## Security Analysis

### Static Analysis
```bash
# Run Slither (if installed)
make slither

# Run Mythril (if installed)  
make mythril
```

### Manual Testing
All critical paths are covered by comprehensive tests:
- Edge cases and error conditions
- Access control verification
- Mathematical calculations
- State transitions

## Troubleshooting

### Common Issues

1. **"Insufficient funds" error**
   - Ensure deployer account has enough ETH/CELO for gas
   - Fund the contract with cUSD for rewards

2. **"Invalid referral code" error**
   - Ensure genesis user is registered first
   - Use correct referral codes from registered users

3. **"Not authorized partner" error**
   - Authorize partner address using `authorizePartner()`

4. **Test failures**
   - Run `make clean && make build` to rebuild
   - Check for correct test setup in `setUp()` functions

### Getting Help

1. Check test outputs for detailed error messages
2. Use verbose mode: `make test-verbose`
3. Review contract events in test logs
4. Verify contract state using view functions

## Development Workflow

```bash
# 1. Make changes to contracts
# 2. Format code
make format

# 3. Run tests
make test

# 4. Check gas usage
make test-gas

# 5. Run security analysis
make slither

# 6. Deploy locally for testing
make deploy-local

# 7. Deploy to testnet/mainnet
make deploy-celo
```

## Contract Verification

After deployment to Celo, contracts will be automatically verified if you have:
- Etherscan API key configured
- Used the `--verify` flag

Manual verification can be done through the Celo Explorer.

## Monitoring and Maintenance

### Key Metrics to Monitor
- Total users registered
- Referral conversion rates
- Reward distribution amounts
- Quest completion rates
- Season participation
- Platform fee collection

### Regular Maintenance
- Monitor contract balances
- Update quest rewards
- Manage seasonal competitions
- Review partner subscriptions
- Update treasury and fee settings

## Support

For technical support or questions about deployment:
1. Check the test files for usage examples
2. Review the contract documentation
3. Test locally before mainnet deployment
4. Use the Makefile commands for consistent operations