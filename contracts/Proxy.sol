// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// 最小可升级代理：delegatecall 到实现合约，implementation 存到固定 slot 避免存储冲突。
contract Proxy {
    bytes32 private constant IMPL_SLOT = keccak256("proxy.implementation");

    constructor(address _impl) {
        bytes32 slot = IMPL_SLOT;
        assembly {
            sstore(slot, _impl)
        }
    }

    function implementation() external view returns (address impl) {
        bytes32 slot = IMPL_SLOT;
        assembly {
            impl := sload(slot)
        }
    }

    fallback() external payable {
        bytes32 slot = IMPL_SLOT;
        address impl;
        assembly {
            impl := sload(slot)
        }
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    receive() external payable {}
}
