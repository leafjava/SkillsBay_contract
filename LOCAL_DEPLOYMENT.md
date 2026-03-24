# SkillsBay 本地部署指南

## 前置要求

确保已安装 Foundry：
```bash
# 检查是否已安装
forge --version
anvil --version
```

如果未安装，访问：https://book.getfoundry.sh/getting-started/installation

## 本地部署步骤

### 1. 启动本地测试网

打开第一个终端窗口，运行：
```bash
start-anvil.bat
```

或者直接运行：
```bash
anvil
```

Anvil 会启动一个本地以太坊节点，监听在 `http://127.0.0.1:8545`

默认会创建 10 个测试账户，每个账户有 10000 ETH。

### 2. 部署合约

保持 Anvil 运行，打开第二个终端窗口，运行：
```bash
deploy-local.bat
```

或者手动执行：
```bash
# 编译合约
forge build

# 部署到本地网络
forge script script/DeployContracts.s.sol:DeployContracts \
    --rpc-url http://127.0.0.1:8545 \
    --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
    --broadcast \
    -vvvv
```

### 3. 查看部署结果

部署成功后，合约地址会显示在终端中，也会保存在：
```
broadcast/DeployContracts.s.sol/31337/run-latest.json
```

## 默认测试账户

Anvil 提供的第一个账户（用于部署）：
- 地址: `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`
- 私钥: `0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80`
- 余额: 10000 ETH

其他测试账户可以在 Anvil 启动时看到。

## 与合约交互

### 使用 cast 命令行工具

```bash
# 查询 SkillNFT 合约
cast call <SKILL_NFT_ADDRESS> "name()" --rpc-url http://127.0.0.1:8545

# 查询技能数量
cast call <SKILL_NFT_ADDRESS> "skillCount()" --rpc-url http://127.0.0.1:8545

# 购买技能
cast send <SKILL_NFT_ADDRESS> "purchaseSkill(uint256)" 1 \
    --value 0.001ether \
    --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
    --rpc-url http://127.0.0.1:8545
```

### 在前端中使用

在 AttentionLive 前端的 `.env.local` 中配置：
```env
NEXT_PUBLIC_CHAIN_ID=31337
NEXT_PUBLIC_RPC_URL=http://127.0.0.1:8545
NEXT_PUBLIC_SKILL_NFT_ADDRESS=<部署的 SkillNFT 地址>
NEXT_PUBLIC_SKILL_MARKET_ADDRESS=<部署的 SkillMarket 地址>
```

在 MetaMask 中添加本地网络：
- 网络名称: Localhost 8545
- RPC URL: http://127.0.0.1:8545
- Chain ID: 31337
- 货币符号: ETH

然后导入测试账户的私钥即可使用。

## 重新部署

如果需要重新部署（清空状态）：
1. 停止 Anvil (Ctrl+C)
2. 重新启动 Anvil
3. 再次运行部署脚本

## 故障排除

### 问题：forge: command not found
解决：安装 Foundry - https://book.getfoundry.sh/getting-started/installation

### 问题：连接被拒绝
解决：确保 Anvil 正在运行

### 问题：nonce 错误
解决：重启 Anvil 或使用 `--reset` 标志

### 问题：编译失败
解决：运行 `forge install` 安装依赖
