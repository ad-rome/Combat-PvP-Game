// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.24;

interface IPointsAccumulator {
    function addPoints(address account, uint256 amount) external;
    function removePoints(address account, uint256 amount) external;
    function getPointsForUser(address account) external view returns (uint256);
}