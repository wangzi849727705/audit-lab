// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

// 复刻 Faillapop FP_PowersellerNFT.checkPrivilege：返回 bool，而非 revert。
contract MockPowersellerNFT {
    mapping(address => bool) public powerseller;

    function setPowerseller(address a, bool b) external {
        powerseller[a] = b;
    }

    function checkPrivilege(address user) external view returns (bool) {
        return powerseller[user];
    }
}

// 复刻 FP_Vault.claimRewards 漏洞：忽略 checkPrivilege 返回值。
contract BuggyRewardVault {
    address public nft;
    uint256 public maxClaimable;
    mapping(address => uint256) public claimed;

    constructor(address _nft) {
        nft = _nft;
    }

    receive() external payable {}

    function setMax(uint256 m) external {
        maxClaimable = m;
    }

    function claimRewards() external {
        // 漏洞：checkPrivilege 的返回值被完全丢弃
        nft.call(abi.encodeWithSignature("checkPrivilege(address)", msg.sender));
        require(claimed[msg.sender] < maxClaimable, "max reached");
        uint256 amount = maxClaimable - claimed[msg.sender];
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "pay failed");
        claimed[msg.sender] = maxClaimable;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

// 修复版：校验 checkPrivilege 返回值。
contract FixedRewardVault {
    address public nft;
    uint256 public maxClaimable;
    mapping(address => uint256) public claimed;

    constructor(address _nft) {
        nft = _nft;
    }

    receive() external payable {}

    function setMax(uint256 m) external {
        maxClaimable = m;
    }

    function claimRewards() external {
        (bool ok, bytes memory data) = nft.call(
            abi.encodeWithSignature("checkPrivilege(address)", msg.sender)
        );
        require(ok && abi.decode(data, (bool)), "not privileged");
        require(claimed[msg.sender] < maxClaimable, "max reached");
        uint256 amount = maxClaimable - claimed[msg.sender];
        (bool p, ) = payable(msg.sender).call{value: amount}("");
        require(p, "pay failed");
        claimed[msg.sender] = maxClaimable;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
