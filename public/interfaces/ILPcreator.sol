// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

interface ILPCreator {
    function totalLPValueCreated() external view returns (uint256);
    function lpValue(address) external view returns (uint256);
}