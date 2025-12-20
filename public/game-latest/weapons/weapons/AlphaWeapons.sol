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

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "../lib/Weapon.sol";

contract AlphaWeapons is Weapon, ReentrancyGuard {
    constructor(
        address manager,
        address gameManager
    ) Weapon(manager, gameManager, "AlphaWeapons") {}

    function airdropWeapon(
        uint256 id,
        address[] memory accounts
    ) external validId(id) onlyRole("MASTER_ADMIN") {
        WeaponStruct storage weapon = weapons[id];
        uint256 length = accounts.length;
        for (uint256 i = 0; i < length; i++) {
            weapon.supply++;
            weapon.maxSupply++;
            _mint(accounts[i], id, 1, "");
        }
    }
}
