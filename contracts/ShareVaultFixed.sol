// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// 修复版：份额向上取整（ceil），后续存款者至少拿到 1 份额，不被 0 份额抽干。
// 注：生产级更稳妥的做法是虚拟份额（OpenZeppelin ERC4626 的 _decimalsOffset / dead shares），
//     这里用 ceil 作为清晰的最小修复演示。
contract ShareVaultFixed {
    IERC20 public asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    constructor(IERC20 _asset) {
        asset = _asset;
    }

    function deposit(uint256 amount) external returns (uint256 s) {
        uint256 totalAssets = asset.balanceOf(address(this));
        if (totalShares == 0) {
            s = amount;
        } else {
            s = (amount * totalShares + totalAssets - 1) / totalAssets; // ceil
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
