#!/bin/bash

echo "Testing CeloReferEnhanced contract compilation and basic tests..."

# Build the contracts
echo "Building contracts..."
forge build

if [ $? -eq 0 ]; then
    echo "✅ Contracts compiled successfully!"
else
    echo "❌ Compilation failed!"
    exit 1
fi

# Run a quick test to verify everything works
echo "Running basic tests..."
forge test --match-test testDeployment -v

if [ $? -eq 0 ]; then
    echo "✅ Basic tests passed!"
else
    echo "❌ Tests failed!"
    exit 1
fi

echo "🎉 All checks passed! The contracts are ready for deployment."