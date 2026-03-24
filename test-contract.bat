@echo off
echo ========================================
echo 测试合约连接
echo ========================================
echo.

echo 查询 SkillNFT nextSkillId...
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "nextSkillId()" --rpc-url http://127.0.0.1:8545
echo.

echo 查询技能 1 信息...
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getSkillInfo(uint256)" 1 --rpc-url http://127.0.0.1:8545
echo.

echo 查询技能 2 信息...
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getSkillInfo(uint256)" 2 --rpc-url http://127.0.0.1:8545
echo.

echo 查询技能 3 信息...
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getSkillInfo(uint256)" 3 --rpc-url http://127.0.0.1:8545
echo.

pause
