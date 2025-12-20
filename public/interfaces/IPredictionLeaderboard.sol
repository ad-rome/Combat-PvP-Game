// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

interface IPredictionLeaderboard {
    function addToLeaderboard(uint256 id, uint256 win) external;
}