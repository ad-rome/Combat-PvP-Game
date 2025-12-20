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

import "../lib/WeaponOld.sol";
import "../../interfaces/ISestertius.sol";
import "../../../interfaces/IManager.sol";

contract ArenaWeapons is WeaponOld {
    mapping(address => bool) public canDrop;

    constructor(address manager) WeaponOld(manager, "ArenaWeapons") {}

    function setCanDrop(address account, bool status) external onlyOwner {
        canDrop[account] = status;
    }

    function createWeapon(
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) public override onlyOwner {
        sesPrice = 0;
        nativePrice = 0;
        super.createWeapon(
            sesPrice,
            nativePrice,
            strength,
            levelRequired,
            name,
            dropChance
        );
    }

    function modifyWeapon(
        uint256 id,
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) external override onlyOwner validId(id) {
        WeaponStruct storage weapon = weapons[id];
        sesPrice = 0;
        nativePrice = 0;
        weapon.strength = strength;
        weapon.levelRequired = levelRequired;
        weapon.name = name;
        weapon.dropChance = dropChance;
    }

    function dropWeapon(address player, uint256 id) external validId(id) {
        require(canDrop[msg.sender], "Arena Weapons:Not authorized");
        WeaponStruct storage weapon = weapons[id];
        if (weapon.supply >= weapon.maxSupply) {
            return;
        }
        weapon.supply++;
        _mint(player, id, 1, "");
    }
}
