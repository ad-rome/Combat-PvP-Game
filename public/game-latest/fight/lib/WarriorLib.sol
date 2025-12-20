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

import "../../interfaces/IWarrior.sol";

library WarriorLib {
    function maxHp(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (uint256) {
        (uint256 _maxHp, , ,) = r.getStatsDatas(tokenId);
        return _maxHp;
    }
    function hp(IWarrior r, uint256 tokenId) internal view returns (uint256) {
        (, uint256 _hp, ,) = r.getStatsDatas(tokenId);
        return _hp;
    }
    function strength(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (uint256) {
        (, , uint256 _strength,) = r.getStatsDatas(tokenId);
        return _strength;
    }
    function defense(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (uint256) {
        (, , , uint256 _defense) = r.getStatsDatas(tokenId);
        return _defense;
    }
    function level(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (uint256) {
        (, , uint256 _level, ) = r.getXpDatas(tokenId);
        return _level;
    }
    function weapon(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (IWarrior.Equipment memory) {
        return r.getWeapon(tokenId);
    }
    function gear(
        IWarrior r,
        uint256 tokenId
    ) internal view returns (IWarrior.Equipment memory) {
        return r.getGear(tokenId);
    }
}
