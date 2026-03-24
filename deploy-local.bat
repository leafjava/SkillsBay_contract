@echo off
echo ========================================
echo SkillsBay 本地部署脚本
echo ========================================
echo.

echo 步骤 1: 编译合约...
forge build
if %errorlevel% neq 0 (
    echo 编译失败！
    pause
    exit /b 1
)
echo 编译成功！
echo.

echo 步骤 2: 部署到本地 Anvil 网络...
echo 使用 Anvil 默认账户 (0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266)
echo.

set PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

forge script script/DeployContracts.s.sol:DeployContracts ^
    --rpc-url http://127.0.0.1:8545 ^
    --broadcast ^
    -vvvv

if %errorlevel% neq 0 (
    echo 部署失败！
    pause
    exit /b 1
)

echo.
echo ========================================
echo 部署成功！
echo ========================================
echo.
echo 合约地址已保存在 broadcast 目录中
echo 查看: SkillsBay_contract\broadcast\DeployContracts.s.sol\31337\run-latest.json
echo.
pause
