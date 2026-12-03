// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 漏洞版：initialize 无任何保护，任何人可重复调用抢 owner。
contract Wallet {
    address public owner;

    function initialize(address _owner) external {
        owner = _owner; // 无 initialized 标志、无访问控制
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    function withdraw() external onlyOwner {
        (bool ok, ) = payable(owner).call{value: address(this).balance}("");
        require(ok, "withdraw failed");
    }

    receive() external payable {}
}
