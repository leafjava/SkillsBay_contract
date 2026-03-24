# SkillsBay 部署指南

## 前置准备

### 1. 安装 Foundry

```bash
# Linux/Mac
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Windows
# 下载并安装 foundryup-windows
```

### 2. 安装依赖

```bash
cd SkillsBay_contract
forge install OpenZeppelin/openzeppelin-contracts
```

### 3. 配置环境变量

```bash
cp .env.example .env
```

编辑 `.env` 文件：

```bash
# 你的私钥（不要加 0x 前缀）
PRIVATE_KEY=your_private_key_here

# Sepolia RPC URL（从 Alchemy 或 Infura 获取）
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY

# Etherscan API Key（用于验证合约）
ETHERSCAN_API_KEY=your_etherscan_api_key_here
```

### 4. 获取测试 ETH

访问 Sepolia 水龙头获取测试 ETH：
- https://sepoliafaucet.com/
- https://www.alchemy.com/faucets/ethereum-sepolia

## 部署步骤

### 1. 编译合约

```bash
forge build
```

### 2. 部署到 Sepolia

**Linux/Mac:**
```bash
chmod +x deploy-sepolia.sh
./deploy-sepolia.sh
```

**Windows:**
```bash
deploy-sepolia.bat
```

### 3. 记录合约地址

部署成功后，你会看到类似输出：

```
SkillNFT deployed at: 0x1234...
SkillMarket deployed at: 0x5678...
Created skill 1: 1
Created skill 2: 2
Created skill 3: 3
```

**重要：** 复制这些地址，需要更新到前端配置！

## 更新前端配置

编辑 `SkillsBay/lib/contracts/skills.ts`：

```typescript
export const SKILL_NFT_ADDRESS = "0x你的SkillNFT地址" as `0x${string}`;
export const SKILL_MARKET_ADDRESS = "0x你的SkillMarket地址" as `0x${string}`;
```

## 验证部署

### 1. 在 Etherscan 查看

访问：
- SkillNFT: `https://sepolia.etherscan.io/address/你的SkillNFT地址`
- SkillMarket: `https://sepolia.etherscan.io/address/你的SkillMarket地址`

### 2. 测试合约功能

```bash
# 查看技能信息
cast call 你的SkillNFT地址 "getSkillInfo(uint256)" 1 --rpc-url $SEPOLIA_RPC_URL

# 查看下一个技能 ID
cast call 你的SkillNFT地址 "nextSkillId()" --rpc-url $SEPOLIA_RPC_URL
```

## 常见问题

### Q: 部署失败，提示 gas 不足
A: 确保你的钱包有足够的 Sepolia ETH（至少 0.05 ETH）

### Q: 合约验证失败
A: 检查 ETHERSCAN_API_KEY 是否正确配置

### Q: 找不到 forge 命令
A: 确保已安装 Foundry 并运行 `foundryup`

## 下一步

1. 更新前端合约地址
2. 启动前端开发服务器：`cd SkillsBay && pnpm dev`
3. 连接 MetaMask 到 Sepolia 测试网
4. 测试购买技能功能

## 合约管理

### 创建新技能

```bash
cast send 你的SkillNFT地址 \
  "createSkill(string,string,uint256,string)" \
  "New Skill" \
  "Description" \
  1000000000000000 \
  "ipfs://metadata" \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```

### 更新技能价格

```bash
cast send 你的SkillNFT地址 \
  "updateSkillPrice(uint256,uint256)" \
  1 \
  2000000000000000 \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```

### 提取合约余额

```bash
cast send 你的SkillNFT地址 \
  "withdraw()" \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```
