// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {SkillNFT} from "../src/SkillNFT.sol";
import {SkillMarket} from "../src/SkillMarket.sol";

/// @title DeployContracts - 部署脚本
/// @notice 部署 SkillNFT 和 SkillMarket 合约到 Sepolia 测试网
contract DeployContracts is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // 1. 部署 SkillNFT
        SkillNFT skillNFT = new SkillNFT();
        console.log("SkillNFT deployed at:", address(skillNFT));
        
        // 2. 部署 SkillMarket
        SkillMarket skillMarket = new SkillMarket();
        console.log("SkillMarket deployed at:", address(skillMarket));
        
        // 3. 创建示例技能
        uint256 skill1 = skillNFT.createSkill(
            "AI Image Generation",
            "Generate images using AI models",
            0.001 ether,
            "ipfs://QmExample1"
        );
        console.log("Created skill 1:", skill1);
        
        uint256 skill2 = skillNFT.createSkill(
            "Code Review Assistant",
            "AI-powered code review and suggestions",
            0.002 ether,
            "ipfs://QmExample2"
        );
        console.log("Created skill 2:", skill2);
        
        uint256 skill3 = skillNFT.createSkill(
            "Language Translation",
            "Real-time language translation service",
            0.0015 ether,
            "ipfs://QmExample3"
        );
        console.log("Created skill 3:", skill3);
        
        vm.stopBroadcast();
        
        console.log("\n=== Deployment Summary ===");
        console.log("SkillNFT:", address(skillNFT));
        console.log("SkillMarket:", address(skillMarket));
        console.log("Skills created: 3");
    }
}
