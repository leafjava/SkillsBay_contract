#!/bin/bash

# 加载环境变量
source .env

# 部署到 Sepolia
forge script script/DeployContracts.s.sol:DeployContracts \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  -vvvv

echo "Deployment complete!"
