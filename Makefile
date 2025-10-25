# CeloReferEnhanced Makefile

# Default target
.DEFAULT_GOAL := help

# Variables
FOUNDRY_PROFILE ?= default
RPC_URL ?= http://localhost:8545
PRIVATE_KEY ?= 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# Colors for output
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

.PHONY: help install build test test-verbose test-gas clean deploy-local deploy-celo lint format

help: ## Show this help message
	@echo "$(GREEN)CeloReferEnhanced Development Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

install: ## Install dependencies
	@echo "$(GREEN)Installing dependencies...$(NC)"
	forge install
	@echo "$(GREEN)Dependencies installed successfully!$(NC)"

build: ## Build the contracts
	@echo "$(GREEN)Building contracts...$(NC)"
	forge build
	@echo "$(GREEN)Build completed successfully!$(NC)"

test: ## Run all tests
	@echo "$(GREEN)Running tests...$(NC)"
	forge test

test-verbose: ## Run tests with verbose output
	@echo "$(GREEN)Running tests with verbose output...$(NC)"
	forge test -vvv

test-gas: ## Run tests with gas reporting
	@echo "$(GREEN)Running tests with gas reporting...$(NC)"
	forge test --gas-report

test-coverage: ## Run tests with coverage reporting
	@echo "$(GREEN)Running tests with coverage reporting...$(NC)"
	forge coverage

test-specific: ## Run specific test (usage: make test-specific TEST=testName)
	@echo "$(GREEN)Running specific test: $(TEST)$(NC)"
	forge test --match-test $(TEST) -vvv

test-contract: ## Run tests for specific contract (usage: make test-contract CONTRACT=ContractName)
	@echo "$(GREEN)Running tests for contract: $(CONTRACT)$(NC)"
	forge test --match-contract $(CONTRACT) -vvv

clean: ## Clean build artifacts
	@echo "$(GREEN)Cleaning build artifacts...$(NC)"
	forge clean
	@echo "$(GREEN)Clean completed!$(NC)"

deploy-local: ## Deploy contracts locally (requires anvil)
	@echo "$(GREEN)Deploying contracts locally...$(NC)"
	forge script script/DeployLocal.s.sol:DeployLocalScript --rpc-url $(RPC_URL) --private-key $(PRIVATE_KEY) --broadcast -vvv

deploy-celo: ## Deploy contracts to Celo (requires environment variables)
	@echo "$(GREEN)Deploying contracts to Celo...$(NC)"
	@if [ -z "$(CELO_RPC_URL)" ]; then echo "$(RED)Error: CELO_RPC_URL not set$(NC)"; exit 1; fi
	@if [ -z "$(CELO_PRIVATE_KEY)" ]; then echo "$(RED)Error: CELO_PRIVATE_KEY not set$(NC)"; exit 1; fi
	forge script script/Deploy.s.sol:DeployScript --rpc-url $(CELO_RPC_URL) --private-key $(CELO_PRIVATE_KEY) --broadcast --verify -vvv

deploy-nft: ## Deploy only ReputationNFT to Celo (requires CELO_REFER_CONTRACT to be set)
	@echo "$(GREEN)Deploying ReputationNFT to Celo...$(NC)"
	@if [ -z "$(CELO_RPC_URL)" ]; then echo "$(RED)Error: CELO_RPC_URL not set$(NC)"; exit 1; fi
	@if [ -z "$(CELO_PRIVATE_KEY)" ]; then echo "$(RED)Error: CELO_PRIVATE_KEY not set$(NC)"; exit 1; fi
	@if [ -z "$(CELO_REFER_CONTRACT)" ]; then echo "$(RED)Error: CELO_REFER_CONTRACT not set$(NC)"; exit 1; fi
	forge script script/DeployReputationNFT.s.sol:DeployReputationNFTScript --rpc-url $(CELO_RPC_URL) --private-key $(CELO_PRIVATE_KEY) --broadcast --verify -vvv

simulate-deploy: ## Simulate deployment without broadcasting
	@echo "$(GREEN)Simulating deployment...$(NC)"
	forge script script/DeployLocal.s.sol:DeployLocalScript --rpc-url $(RPC_URL) -vvv

lint: ## Run linter (solhint)
	@echo "$(GREEN)Running linter...$(NC)"
	@if command -v solhint >/dev/null 2>&1; then \
		solhint 'src/**/*.sol' 'test/**/*.sol' 'script/**/*.sol'; \
	else \
		echo "$(YELLOW)solhint not installed. Install with: npm install -g solhint$(NC)"; \
	fi

format: ## Format code with forge fmt
	@echo "$(GREEN)Formatting code...$(NC)"
	forge fmt

check-format: ## Check if code is formatted correctly
	@echo "$(GREEN)Checking code formatting...$(NC)"
	forge fmt --check

anvil: ## Start local Anvil node
	@echo "$(GREEN)Starting Anvil local node...$(NC)"
	anvil --host 0.0.0.0 --port 8545

# Test specific components
test-main: ## Test main CeloReferEnhanced contract
	@echo "$(GREEN)Testing CeloReferEnhanced contract...$(NC)"
	forge test --match-contract CeloReferEnhancedTest -vvv

test-nft: ## Test ReputationNFT contract
	@echo "$(GREEN)Testing ReputationNFT contract...$(NC)"
	forge test --match-contract ReputationNFTTest -vvv

test-integration: ## Run integration tests
	@echo "$(GREEN)Running integration tests...$(NC)"
	forge test --match-contract IntegrationTest -vvv

# Development helpers
watch-test: ## Watch for changes and run tests
	@echo "$(GREEN)Watching for changes and running tests...$(NC)"
	@while true; do \
		inotifywait -r -e modify,create,delete src/ test/ 2>/dev/null; \
		clear; \
		echo "$(YELLOW)Files changed, running tests...$(NC)"; \
		make test; \
	done

size: ## Show contract sizes
	@echo "$(GREEN)Contract sizes:$(NC)"
	forge build --sizes

# Environment setup
setup-env: ## Setup environment file template
	@echo "$(GREEN)Creating .env template...$(NC)"
	@echo "# Deployment Configuration" > .env.example
	@echo "PRIVATE_KEY=your_private_key_here" >> .env.example
	@echo "CELO_RPC_URL=https://forno.celo.org" >> .env.example
	@echo "CELO_PRIVATE_KEY=your_celo_private_key_here" >> .env.example
	@echo "ATTESTATION_SIGNER=0x..." >> .env.example
	@echo "TREASURY_ADDRESS=0x..." >> .env.example
	@echo "NFT_BASE_URI=https://api.celorefer.com/nft/" >> .env.example
	@echo "NFT_NAME=CeloRefer Reputation" >> .env.example
	@echo "NFT_SYMBOL=CELOREFER" >> .env.example
	@echo "$(GREEN).env.example created! Copy to .env and fill in your values.$(NC)"

# Documentation
docs: ## Generate documentation
	@echo "$(GREEN)Generating documentation...$(NC)"
	forge doc

# Security
slither: ## Run Slither security analysis
	@echo "$(GREEN)Running Slither security analysis...$(NC)"
	@if command -v slither >/dev/null 2>&1; then \
		slither .; \
	else \
		echo "$(YELLOW)Slither not installed. Install with: pip install slither-analyzer$(NC)"; \
	fi

mythril: ## Run Mythril security analysis
	@echo "$(GREEN)Running Mythril security analysis...$(NC)"
	@if command -v myth >/dev/null 2>&1; then \
		myth analyze src/CeloReferEnhanced.sol; \
	else \
		echo "$(YELLOW)Mythril not installed. Install with: pip install mythril$(NC)"; \
	fi

# Quick commands
quick-test: build test ## Quick build and test
	@echo "$(GREEN)Quick test completed!$(NC)"

full-test: clean build test-coverage ## Full clean, build, and test with coverage
	@echo "$(GREEN)Full test suite completed!$(NC)"

# Show contract info
info: ## Show contract compilation info
	@echo "$(GREEN)Contract Information:$(NC)"
	@echo "Solidity version: $(shell grep pragma src/CeloReferEnhanced.sol | head -1)"
	@echo "Foundry version: $(shell forge --version)"
	@echo "Build profile: $(FOUNDRY_PROFILE)"