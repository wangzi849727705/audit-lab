// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 漏洞版：外部调用在状态更新之前（违反 CEI），可被重入抽干。
contract Vault {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    // 漏洞点：先 call 转账，后清零余额
    function withdraw() external {
        uint256 bal = balances[msg.sender];
        require(bal > 0, "no balance");
        (bool ok, ) = payable(msg.sender).call{value: bal}("");
        require(ok, "transfer failed");
        balances[msg.sender] = 0; // 状态更新太晚
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
