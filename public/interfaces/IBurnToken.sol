// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IBurnToken is IERC20 {
    function mint(address account, uint256 amount) external;
    function manageLPPower(address sender, uint256 amount) external;
    function getLpPower(address account) external view returns (uint256);
}