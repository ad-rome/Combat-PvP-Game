/**
 * SPDX-License-Identifier: Apache-2.0
 *
 * Copyright (c) 2025 Adrien Bonis
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at:
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC1155/IERC1155.sol";

interface IWeapon is IERC1155 {
    struct WeaponStruct {
        uint256 maxSupply;
        uint256 sesPrice;
        uint256 underlyingPrice;
        uint256 strength;
        uint256 levelRequired;
        string name;
        uint256 dropChance; // out of 1000
        uint256 supply;
        address underlyingToken;
        uint256 bonusStat;
    }

    function weapons(uint256 id) external view returns (WeaponStruct memory);

    function dropWeapon(address player, uint256 id) external;

    function getStrength(uint256 id) external view returns (uint256);

    function getBonusStat(uint256 id) external view returns (uint256);

    function getLevelRequired(uint256 id) external view returns (uint256);

    function getDropChance(uint256 id) external view returns (uint256);

    function MAX_ID() external view returns (uint256);
}