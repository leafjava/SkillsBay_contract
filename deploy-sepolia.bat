@echo off
REM Windows 部署脚本

REM 加载环境变量
call .env

REM 部署到 Sepolia
forge script script/DeployContracts.s.sol:DeployContracts --rpc-url %SEPOLIA_RPC_URL% --broadcast --verify -vvvv

echo Deployment complete!
pause
