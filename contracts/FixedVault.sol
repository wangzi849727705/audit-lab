// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

// 修复版：用 Solidity checked 算术替代汇编，正确校验「未锁定余额 >= 金额」。
contract FixedVault {
    mapping(address => uint256) public balance;
    mapping(address => uint256) public lockedFunds;

    modifier enoughStaked(address user, uint256 amount) {
        require(balance[user] - lockedFunds[user] >= amount, "Not enough unlocked funds");
        _;
    }

    function doStake() external payable {
        balance[msg.sender] += msg.value;
    }

    function doLock(address user, uint256 amount) external {
        lockedFunds[user] += amount;
    }

    function doUnstake(uint256 amount) external enoughStaked(msg.sender, amount) {
        balance[msg.sender] -= amount;
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "unstake failed");
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
