# SkillsBay 部署检查清单

## ✅ 部署前准备

### 环境配置
- [ ] 安装 Foundry (`forge --version`)
- [ ] 安装 Node.js 18+ (`node --version`)
- [ ] 安装 pnpm (`pnpm --version`)
- [ ] 配置 `.env` 文件
  - [ ] PRIVATE_KEY
  - [ ] SEPOLIA_RPC_URL
  - [ ] ETHERSCAN_API_KEY

### 资金准备
- [ ] 钱包有足够的 Sepolia ETH（至少 0.05 ETH）
- [ ] 从水龙头获取测试币：https://sepoliafaucet.com/

## 🚀 合约部署

### 编译和测试
- [ ] `forge build` 编译成功
- [ ] `forge test` 测试通过
- [ ] 检查合约代码无明显错误

### 部署到 Sepolia
- [ ] 运行部署脚本
  ```bash
  ./deploy-sepolia.sh  # Linux/Mac
  # 或
  deploy-sepolia.bat   # Windows
  ```
- [ ] 记录合约地址
  - [ ] SkillNFT: `0x________________`
  - [ ] SkillMarket: `0x________________`
- [ ] 在 Etherscan 验证合约
  - [ ] SkillNFT 已验证
  - [ ] SkillMarket 已验证

### 验证部署
- [ ] 检查技能是否创建成功（应该有 3 个技能）
- [ ] 测试读取函数
  ```bash
  cast call $SKILL_NFT_ADDRESS "nextSkillId()" --rpc-url $SEPOLIA_RPC_URL
  # 应该返回 4 (0x0000...0004)
  ```

## 🎨 前端配置

### 更新合约地址
- [ ] 编辑 `SkillsBay/lib/contracts/skills.ts`
- [ ] 填入 SKILL_NFT_ADDRESS
- [ ] 填入 SKILL_MARKET_ADDRESS

### 本地测试
- [ ] `pnpm install` 安装依赖
- [ ] `pnpm dev` 启动开发服务器
- [ ] 访问 http://localhost:3000
- [ ] 连接 MetaMask（Sepolia 测试网）
- [ ] 查看技能列表
- [ ] 测试购买功能

### 功能测试
- [ ] 钱包连接正常
- [ ] 技能列表显示正确
- [ ] 可以查看技能详情
- [ ] 购买流程完整
- [ ] 购买后显示在 "My Skills"
- [ ] 交易在 Etherscan 可查

## 📱 Telegram 集成（可选）

### Bot 创建
- [ ] 在 @BotFather 创建 Bot
- [ ] 记录 Bot Token: `__________________`
- [ ] 记录 Bot Username: `@__________________`

### WebApp 配置
- [ ] 部署前端到 Vercel
  ```bash
  cd SkillsBay
  vercel --prod
  ```
- [ ] 记录部署 URL: `https://__________________.vercel.app`
- [ ] 在 BotFather 设置 WebApp URL
  ```
  /setmenubutton
  选择 Bot
  输入 URL
  ```

### Bot 功能测试
- [ ] 创建 bot.py 脚本
- [ ] 添加 /skills 命令
- [ ] 测试 Deep Link 参数传递
- [ ] 测试 Telegram 用户 ID 获取

### 后端监听（可选）
- [ ] 创建监听脚本
- [ ] 配置环境变量
- [ ] 测试购买事件监听
- [ ] 测试自动激活功能
- [ ] 测试 Telegram 通知发送

## 🧪 完整流程测试

### 用户购买流程
1. [ ] 用户在 Telegram Bot 点击技能按钮
2. [ ] Mini App 打开并接收 startapp 参数
3. [ ] 显示正确的技能详情
4. [ ] 用户连接 MetaMask
5. [ ] 确认支付交易
6. [ ] 交易成功上链
7. [ ] 购买记录创建成功
8. [ ] Telegram ID 关联成功

### 激活流程
1. [ ] 后端监听到购买事件
2. [ ] 调用 activatePurchase
3. [ ] 激活交易成功
4. [ ] 发送 Telegram 通知
5. [ ] 用户收到激活消息

## 📊 监控和维护

### 合约监控
- [ ] 设置 Etherscan 通知
- [ ] 监控合约余额
- [ ] 定期检查购买记录
- [ ] 监控协议费累积

### 前端监控
- [ ] 配置 Vercel Analytics
- [ ] 监控页面加载速度
- [ ] 检查错误日志
- [ ] 监控用户行为

### 后端监控
- [ ] 监听服务运行状态
- [ ] 检查事件处理延迟
- [ ] 监控 RPC 调用次数
- [ ] 备份重要数据

## 🔒 安全检查

### 合约安全
- [ ] 私钥安全存储（不要提交到 Git）
- [ ] 合约所有权正确设置
- [ ] 协议费率合理（5%）
- [ ] 紧急提取功能可用

### 前端安全
- [ ] 环境变量正确配置
- [ ] 不暴露敏感信息
- [ ] HTTPS 部署
- [ ] CSP 策略配置

### Bot 安全
- [ ] Bot Token 安全存储
- [ ] 验证 Telegram WebApp 数据
- [ ] 防止重放攻击
- [ ] 限制管理员权限

## 📝 文档更新

- [ ] 更新 README.md
- [ ] 记录合约地址
- [ ] 更新部署文档
- [ ] 添加使用示例
- [ ] 更新 FAQ

## 🎉 上线准备

- [ ] 所有测试通过
- [ ] 文档完整
- [ ] 监控配置完成
- [ ] 备份计划就绪
- [ ] 团队培训完成

## 📞 紧急联系

- 合约问题：检查 Etherscan
- 前端问题：查看 Vercel 日志
- Bot 问题：检查 Telegram Bot API
- RPC 问题：联系 Alchemy/Infura 支持

---

**完成日期**: _______________
**部署人员**: _______________
**审核人员**: _______________
