// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

interface IPoolView {
    struct UserInfos {
        uint256 amountStaked;
        uint256 tokenDebt;
        uint256 SDebt;
        uint256 pendingTokenReward;
        uint256 pendingSReward;
    }

    function userInfos(address account) external view returns (UserInfos memory);
}