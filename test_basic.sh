#!/bin/bash

echo "Running basic functionality tests..."

# Test just the deployment and basic registration
forge test --match-test testDeployment -v
forge test --match-test testGenesisRegistration -v
forge test --match-test testUserRegistration -v

echo "Basic tests completed."