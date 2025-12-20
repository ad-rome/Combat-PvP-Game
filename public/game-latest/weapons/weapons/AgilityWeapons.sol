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

contract AgilityWeapons is Weapon, ReentrancyGuard {
    constructor(
        address manager,
        address gameManager
    ) Weapon(manager, gameManager, "AgilityWeapons") {}

    function buyWeapon(uint256 id) external nonReentrant validId(id) {
        WeaponStruct storage weapon = weapons[id];
        require(
            weapon.supply < weapon.maxSupply,
            "Agility Weapons: max supply reached"
        );
        Sestertius.burnFrom(msg.sender, weapon.sesPrice);
        weapon.underlyingToken.transferFrom(
            msg.sender,
            Treasury,
            weapon.underlyingPrice
        );

        weapon.supply++;
        _mint(msg.sender, id, 1, "");
    }
}
