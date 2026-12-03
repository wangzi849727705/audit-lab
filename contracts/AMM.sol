// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

// 恒定乘积 AMM（简化版 Uniswap V2 式）。
contract AMM {
    IERC20 public tok; // 抵押代币（价格易被操纵的一方）
    IERC20 public usd; // 计价代币

    uint256 public reserveTok;
    uint256 public reserveUsd;

    constructor(IERC20 _tok, IERC20 _usd) {
        tok = _tok;
        usd = _usd;
    }

    function seed(uint256 tokAmt, uint256 usdAmt) external {
        tok.transferFrom(msg.sender, address(this), tokAmt);
        usd.transferFrom(msg.sender, address(this), usdAmt);
        reserveTok += tokAmt;
        reserveUsd += usdAmt;
    }

    // 现货价：1 TOK 值多少 USD（1e18 精度）—— 这就是被操纵的定价源
    function priceOfTok() external view returns (uint256) {
        return (reserveUsd * 1e18) / reserveTok;
    }

    // 用 USD 买 TOK → 拉高 TOK 价格
    function swapUsdForTok(uint256 usdIn) external returns (uint256 tokOut) {
        usd.transferFrom(msg.sender, address(this), usdIn);
        uint256 k = reserveTok * reserveUsd;
        uint256 newReserveUsd = reserveUsd + usdIn;
        uint256 newReserveTok = k / newReserveUsd;
        tokOut = reserveTok - newReserveTok;
        reserveUsd = newReserveUsd;
        reserveTok = newReserveTok;
        tok.transfer(msg.sender, tokOut);
    }

    // 卖 TOK 换 USD → 砸低 TOK 价格
    function swapTokForUsd(uint256 tokIn) external returns (uint256 usdOut) {
        tok.transferFrom(msg.sender, address(this), tokIn);
        uint256 k = reserveTok * reserveUsd;
        uint256 newReserveTok = reserveTok + tokIn;
        uint256 newReserveUsd = k / newReserveTok;
        usdOut = reserveUsd - newReserveUsd;
        reserveTok = newReserveTok;
        reserveUsd = newReserveUsd;
        usd.transfer(msg.sender, usdOut);
    }
}
