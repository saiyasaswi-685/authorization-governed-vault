#!/bin/sh
set -e

echo "======================================"
echo " Starting Authorization-Governed Vault "
echo "======================================"

# Compile smart contracts
echo "Compiling smart contracts..."
npx hardhat compile

# Deploy contracts
echo "Deploying contracts to local blockchain..."
npx hardhat run scripts/deploy.js --network localhost

echo "======================================"
echo " Deployment completed successfully 🎉 "
echo "======================================"

# Keep container running
tail -f /dev/null
