// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 修复版：initialized 标志，只能初始化一次。
contract WalletFixed {
    address public owner;
    bool private initialized;

    function initialize(address _owner) external {
        require(!initialized, "already initialized");
        initialized = true;
        owner = _owner;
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
