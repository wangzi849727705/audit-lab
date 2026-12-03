// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// 漏洞版：份额用向下取整（floor），首存者可通过「捐赠」膨胀份额价格，让后续存款者 0 份额。
contract ShareVault {
    IERC20 public asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    constructor(IERC20 _asset) {
        asset = _asset;
    }

    function deposit(uint256 amount) external returns (uint256 s) {
        uint256 totalAssets = asset.balanceOf(address(this)); // 含直接捐赠
        if (totalShares == 0) {
            s = amount;
        } else {
            s = (amount * totalShares) / totalAssets; // floor → 漏洞
        }
        asset.transferFrom(msg.sender, address(this), amount);
        shares[msg.sender] += s;
        totalShares += s;
    }

    function withdraw() external {
        uint256 s = shares[msg.sender];
        require(s > 0, "no shares");
        uint256 amount = (s * asset.balanceOf(address(this))) / totalShares;
        shares[msg.sender] = 0;
        totalShares -= s;
        asset.transfer(msg.sender, amount);
    }

    function totalAssets() external view returns (uint256) {
        return asset.balanceOf(address(this));
    }
}
