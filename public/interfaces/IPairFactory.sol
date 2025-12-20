// SPDX-License-Identifier: MIT

pragma solidity >=0.5.0;

interface IPairFactory {
    function createPair(
        address tokenA,
        address tokenB,
        bool stable
    ) external returns (address pair);
}
