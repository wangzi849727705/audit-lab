// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./AMM.sol";

// 借贷协议：抵押 TOK，借出 USD。抵押物估值用 AMM 现货价 —— 漏洞点。
contract Lender {
    uint256 public constant LTV = 50; // 50% 贷款价值比

    AMM public amm;
    IERC20 public tok;
    IERC20 public usd;

    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;

    constructor(AMM _amm, IERC20 _tok, IERC20 _usd) {
        amm = _amm;
        tok = _tok;
        usd = _usd;
    }

    function fund(uint256 usdAmt) external {
        usd.transferFrom(msg.sender, address(this), usdAmt);
    }

    function deposit(uint256 tokAmt) external {
        tok.transferFrom(msg.sender, address(this), tokAmt);
        collateral[msg.sender] += tokAmt;
    }

    // 用现货价估值（易被操纵）
    function collateralValue(address user) public view returns (uint256) {
        uint256 price = amm.priceOfTok();
        return (collateral[user] * price) / 1e18;
    }

    function maxBorrow(address user) public view returns (uint256) {
        return (collateralValue(user) * LTV) / 100;
    }

    function borrow(uint256 usdAmt) external {
        require(usdAmt <= maxBorrow(msg.sender), "over LTV");
        debt[msg.sender] += usdAmt;
        usd.transfer(msg.sender, usdAmt);
    }

    // 是否资不抵债
    function underwater(address user) public view returns (bool) {
        return debt[user] > collateralValue(user);
    }
}
