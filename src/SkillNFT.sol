// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title SkillNFT - 技能 NFT 合约
/// @notice 每个技能作为一个 NFT，用户购买后获得技能使用权
/// @dev 继承 ERC721 标准，支持技能元数据和激活状态管理
contract SkillNFT is ERC721, Ownable {
    
    // ============ 状态变量 ============
    
    /// @notice 技能信息结构体
    struct SkillInfo {
        string name;           // 技能名称
        string description;    // 技能描述
        uint256 price;         // 技能价格（wei）
        bool isActive;         // 是否激活可购买
        string metadataURI;    // 元数据 URI
    }
    
    /// @notice 下一个技能 ID
    uint256 public nextSkillId = 1;
    
    /// @notice 技能 ID => 技能信息
    mapping(uint256 => SkillInfo) public skills;
    
    /// @notice 用户地址 => 技能 ID => 是否拥有
    mapping(address => mapping(uint256 => bool)) public userSkills;
    
    /// @notice 技能 ID => 购买次数
    mapping(uint256 => uint256) public skillPurchaseCount;
    
    // ============ 事件 ============
    
    event SkillCreated(uint256 indexed skillId, string name, uint256 price);
    event SkillPurchased(address indexed buyer, uint256 indexed skillId, uint256 price);
    event SkillActivated(uint256 indexed skillId, bool isActive);
    event SkillPriceUpdated(uint256 indexed skillId, uint256 newPrice);
    
    // ============ 构造函数 ============
    
    constructor() ERC721("SkillBay Skill", "SKILL") Ownable(msg.sender) {}
    
    // ============ 管理员函数 ============
    
    /// @notice 创建新技能
    /// @param name 技能名称
    /// @param description 技能描述
    /// @param price 技能价格
    /// @param metadataURI 元数据 URI
    function createSkill(
        string memory name,
        string memory description,
        uint256 price,
        string memory metadataURI
    ) external onlyOwner returns (uint256) {
        uint256 skillId = nextSkillId++;
        
        skills[skillId] = SkillInfo({
            name: name,
            description: description,
            price: price,
            isActive: true,
            metadataURI: metadataURI
        });
        
        emit SkillCreated(skillId, name, price);
        return skillId;
    }
    
    /// @notice 更新技能价格
    function updateSkillPrice(uint256 skillId, uint256 newPrice) external onlyOwner {
        require(skills[skillId].price > 0, "Skill does not exist");
        skills[skillId].price = newPrice;
        emit SkillPriceUpdated(skillId, newPrice);
    }
    
    /// @notice 激活/停用技能
    function setSkillActive(uint256 skillId, bool isActive) external onlyOwner {
        require(skills[skillId].price > 0, "Skill does not exist");
        skills[skillId].isActive = isActive;
        emit SkillActivated(skillId, isActive);
    }
    
    /// @notice 提取合约余额
    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No balance to withdraw");
        payable(owner()).transfer(balance);
    }
    
    // ============ 用户函数 ============
    
    /// @notice 购买技能
    /// @param skillId 技能 ID
    function purchaseSkill(uint256 skillId) external payable {
        SkillInfo memory skill = skills[skillId];
        
        require(skill.price > 0, "Skill does not exist");
        require(skill.isActive, "Skill is not active");
        require(!userSkills[msg.sender][skillId], "Already own this skill");
        require(msg.value >= skill.price, "Insufficient payment");
        
        // 记录用户拥有该技能
        userSkills[msg.sender][skillId] = true;
        skillPurchaseCount[skillId]++;
        
        // 退还多余的 ETH
        if (msg.value > skill.price) {
            payable(msg.sender).transfer(msg.value - skill.price);
        }
        
        emit SkillPurchased(msg.sender, skillId, skill.price);
    }
    
    // ============ 查询函数 ============
    
    /// @notice 检查用户是否拥有某个技能
    function hasSkill(address user, uint256 skillId) external view returns (bool) {
        return userSkills[user][skillId];
    }
    
    /// @notice 获取技能信息
    function getSkillInfo(uint256 skillId) external view returns (SkillInfo memory) {
        require(skills[skillId].price > 0, "Skill does not exist");
        return skills[skillId];
    }
    
    /// @notice 获取用户拥有的所有技能
    function getUserSkills(address user) external view returns (uint256[] memory) {
        uint256 count = 0;
        
        // 第一次遍历：计算数量
        for (uint256 i = 1; i < nextSkillId; i++) {
            if (userSkills[user][i]) {
                count++;
            }
        }
        
        // 第二次遍历：填充数组
        uint256[] memory ownedSkills = new uint256[](count);
        uint256 index = 0;
        for (uint256 i = 1; i < nextSkillId; i++) {
            if (userSkills[user][i]) {
                ownedSkills[index] = i;
                index++;
            }
        }
        
        return ownedSkills;
    }
    
    /// @notice 批量获取技能信息
    function getSkillsBatch(uint256[] memory skillIds) external view returns (SkillInfo[] memory) {
        SkillInfo[] memory result = new SkillInfo[](skillIds.length);
        for (uint256 i = 0; i < skillIds.length; i++) {
            result[i] = skills[skillIds[i]];
        }
        return result;
    }
}
