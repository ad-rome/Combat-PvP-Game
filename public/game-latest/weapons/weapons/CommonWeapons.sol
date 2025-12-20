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
import "../lib/WeaponOld.sol";
import "../../interfaces/ISestertius.sol";
import "../../../interfaces/IManager.sol";

contract CommonWeapons is WeaponOld, ReentrancyGuard {
    constructor(address manager) WeaponOld(manager, "CommonWeapons") {}

    function buyWeapon(uint256 id) external payable nonReentrant validId(id) {
        WeaponStruct storage weapon = weapons[id];
        require(
            weapon.supply < weapon.maxSupply,
            "Common Weapons: Max supply reached"
        );
        require(
            msg.value == weapon.nativePrice,
            "Common Weapons: Wrong amount of native"
        );
        Sestertius.burnFrom(msg.sender, weapon.sesPrice);

        bool tmpSuccess;
        (tmpSuccess, ) = payable(Treasury).call{value: msg.value, gas: 30000}(
            ""
        );
        require(tmpSuccess, "Common Weapons: Transfer failed");

        weapon.supply++;
        _mint(msg.sender, id, 1, "");
    }
}
