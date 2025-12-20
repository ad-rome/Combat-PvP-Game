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

interface IBotTemplate {
    struct Equipment {
        address token;
        uint256 id;
    }

    function templateId() external view returns (uint256);

    function getStatsDatas(
        uint256 id
    )
        external
        view
        returns (
            uint256 _maxHp,
            uint256 _hp,
            uint256 _strength,
            uint256 _defense,
            uint256 _agility
        );
    function getLevel(
        uint256 id
    )
        external
        view
        returns (
            uint256 xp,
            uint256 xpToNextLevel,
            uint256 level,
            uint256 pointsToUse
        );
    function getWeapon(
        uint256 id
    ) external view returns (Equipment memory weapon);
    function getGear(uint256 id) external view returns (Equipment memory gear);
}
