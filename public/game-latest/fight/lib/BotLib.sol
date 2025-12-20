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

import "../../interfaces/IBotTemplate.sol";

library BotLib {
    function maxHp(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (uint256) {
        (uint256 _maxHp, , , ,) = r.getStatsDatas(tid);
        return _maxHp;
    }
    function hp(IBotTemplate r, uint256 tid) internal view returns (uint256) {
        (, uint256 _hp, , ,) = r.getStatsDatas(tid);
        return _hp;
    }
    function strength(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (uint256) {
        (, , uint256 _strength, ,) = r.getStatsDatas(tid);
        return _strength;
    }
    function defense(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (uint256) {
        (, , , uint256 _defense,) = r.getStatsDatas(tid);
        return _defense;
    }
    function agility(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (uint256) {
        (, , ,, uint256 _agility) = r.getStatsDatas(tid);
        return _agility;
    }
    function level(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (uint256) {
        (, , uint256 _level, ) = r.getLevel(tid);
        return _level;
    }
    function weapon(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (IBotTemplate.Equipment memory) {
        return r.getWeapon(tid);
    }
    function gear(
        IBotTemplate r,
        uint256 tid
    ) internal view returns (IBotTemplate.Equipment memory) {
        return r.getGear(tid);
    }
}
