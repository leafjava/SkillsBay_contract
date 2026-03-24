// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title SkillMarket - 技能市场合约
/// @notice 管理技能购买、支付处理和激活通知
/// @dev 与 SkillNFT 配合使用，处理支付逻辑和 Telegram Bot 集成
contract SkillMarket is Ownable, ReentrancyGuard {
    
    // ============ 状态变量 ============
    
    /// @notice 购买记录结构体
    struct Purchase {
        address buyer;          // 购买者地址
        uint256 skillId;        // 技能 ID
        uint256 amount;         // 支付金额
        uint256 timestamp;      // 购买时间
        bool isActivated;       // 是否已激活
        string telegramUserId;  // Telegram 用户 ID
    }
    
    /// @notice 购买 ID 计数器
    uint256 public nextPurchaseId = 1;
    
    /// @notice 购买 ID => 购买记录
    mapping(uint256 => Purchase) public purchases;
    
    /// @notice 用户地址 => 购买 ID 列表
    mapping(address => uint256[]) public userPurchases;
    
    /// @notice Telegram 用户 ID => 以太坊地址
    mapping(string => address) public telegramToAddress;
    
    /// @notice 协议费率（基点，100 = 1%）
    uint256 public protocolFeeBps = 500; // 5%
    
    /// @notice 累计协议费
    uint256 public accumulatedFees;
    
    // ============ 事件 ============
    
    event PurchaseCreated(
        uint256 indexed purchaseId,
        address indexed buyer,
        uint256 indexed skillId,
        uint256 amount,
        string telegramUserId
    );
    
    event PurchaseActivated(uint256 indexed purchaseId, uint256 timestamp);
    event TelegramLinked(string telegramUserId, address indexed ethAddress);
    event ProtocolFeeUpdated(uint256 newFeeBps);
    event FeesWithdrawn(address indexed to, uint256 amount);
    
    // ============ 构造函数 ============
    
    constructor() Ownable(msg.sender) {}
    
    // ============ 用户函数 ============
    
    /// @notice 创建购买记录（从前端调用）
    /// @param skillId 技能 ID
    /// @param telegramUserId Telegram 用户 ID
    function createPurchase(
        uint256 skillId,
        string memory telegramUserId
    ) external payable nonReentrant returns (uint256) {
        require(msg.value > 0, "Payment required");
        require(bytes(telegramUserId).length > 0, "Telegram ID required");
        
        uint256 purchaseId = nextPurchaseId++;
        
        // 计算协议费
        uint256 protocolFee = (msg.value * protocolFeeBps) / 10000;
        accumulatedFees += protocolFee;
        
        // 创建购买记录
        purchases[purchaseId] = Purchase({
            buyer: msg.sender,
            skillId: skillId,
            amount: msg.value,
            timestamp: block.timestamp,
            isActivated: false,
            telegramUserId: telegramUserId
        });
        
        userPurchases[msg.sender].push(purchaseId);
        
        // 关联 Telegram ID 和以太坊地址
        if (telegramToAddress[telegramUserId] == address(0)) {
            telegramToAddress[telegramUserId] = msg.sender;
            emit TelegramLinked(telegramUserId, msg.sender);
        }
        
        emit PurchaseCreated(purchaseId, msg.sender, skillId, msg.value, telegramUserId);
        
        return purchaseId;
    }
    
    /// @notice 激活购买（由后端或管理员调用）
    /// @param purchaseId 购买 ID
    function activatePurchase(uint256 purchaseId) external onlyOwner {
        Purchase storage purchase = purchases[purchaseId];
        require(purchase.buyer != address(0), "Purchase does not exist");
        require(!purchase.isActivated, "Already activated");
        
        purchase.isActivated = true;
        
        emit PurchaseActivated(purchaseId, block.timestamp);
    }
    
    // ============ 查询函数 ============
    
    /// @notice 获取购买记录
    function getPurchase(uint256 purchaseId) external view returns (Purchase memory) {
        return purchases[purchaseId];
    }
    
    /// @notice 获取用户的所有购买记录
    function getUserPurchases(address user) external view returns (uint256[] memory) {
        return userPurchases[user];
    }
    
    /// @notice 通过 Telegram ID 获取以太坊地址
    function getAddressByTelegram(string memory telegramUserId) external view returns (address) {
        return telegramToAddress[telegramUserId];
    }
    
    /// @notice 获取待激活的购买记录（用于后端轮询）
    function getPendingPurchases(uint256 fromId, uint256 limit) 
        external 
        view 
        returns (uint256[] memory) 
    {
        uint256 count = 0;
        uint256 endId = fromId + limit;
        if (endId > nextPurchaseId) {
            endId = nextPurchaseId;
        }
        
        // 计算待激活数量
        for (uint256 i = fromId; i < endId; i++) {
            if (purchases[i].buyer != address(0) && !purchases[i].isActivated) {
                count++;
            }
        }
        
        // 填充结果数组
        uint256[] memory pending = new uint256[](count);
        uint256 index = 0;
        for (uint256 i = fromId; i < endId; i++) {
            if (purchases[i].buyer != address(0) && !purchases[i].isActivated) {
                pending[index] = i;
                index++;
            }
        }
        
        return pending;
    }
    
    // ============ 管理员函数 ============
    
    /// @notice 更新协议费率
    function setProtocolFee(uint256 newFeeBps) external onlyOwner {
        require(newFeeBps <= 1000, "Fee too high"); // 最高 10%
        protocolFeeBps = newFeeBps;
        emit ProtocolFeeUpdated(newFeeBps);
    }
    
    /// @notice 提取协议费
    function withdrawFees() external onlyOwner nonReentrant {
        uint256 amount = accumulatedFees;
        require(amount > 0, "No fees to withdraw");
        
        accumulatedFees = 0;
        payable(owner()).transfer(amount);
        
        emit FeesWithdrawn(owner(), amount);
    }
    
    /// @notice 紧急提取（仅限所有者）
    function emergencyWithdraw() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "No balance");
        payable(owner()).transfer(balance);
    }
}
