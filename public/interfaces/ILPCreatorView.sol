// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

interface ILPCreatorView {
    struct UserInfos {
        uint256 lpQty;
        uint256 tokenDebt;
        uint256 SDebt;
        uint256 pendingTokenReward;
        uint256 pendingSReward;
    }

    function userInfos(address account) external view returns (UserInfos memory);
    function totalLPCreated() external view returns (uint256);
}