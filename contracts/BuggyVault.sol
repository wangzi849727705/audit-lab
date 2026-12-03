// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

// 忠实复刻 Faillapop FP_Vault 的漏洞版 enoughStaked 修饰符（逐字），用于证明 HIGH-1。
contract BuggyVault {
    mapping(address => uint256) public balance;
    mapping(address => uint256) public lockedFunds;

    modifier enoughStaked(address user, uint256 amount) {
        uint256 userStake = balance[user];
        uint256 userLocked = lockedFunds[user];
        assembly {
            if iszero(userStake) {
                mstore(0x00, "No staked funds!")
                revert(0x00, 0x20)
            }
            let res := sub(sub(userStake, userLocked), amount)
            if lt(res, 1) {
                mstore(0x00, "Not enough funds!")
                revert(0x00, 0x20)
            }
        }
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
