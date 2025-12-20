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

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

interface IWarrior is IERC721 {
    struct WarriorProgress {
        uint256 xp;
        uint256 xpToNextLevel;
        uint256 level;
        uint256 pointsToUse;
    }

    struct Upgrades {
        uint256 hp;
        uint256 strength;
        uint256 defense;
    }

    struct Equipment {
        address token;
        uint256 id;
    }

    struct Stamina {
        uint256 maxStamina;
        uint256 currentStamina;
        uint256 timestamp;
    }

    struct WarriorStats {
        string name;
        WarriorProgress progress;
        uint256 maxHp;
        uint256 hp;
        uint256 strength;
        uint256 defense;
        Upgrades upgrades;
        Equipment weapon;
        Equipment gear;
        Stamina stamina;
    }

    function warriors(uint256 id) external view returns (WarriorStats memory);
    function loseHP(
        uint256 idToAttack,
        uint256 damages
    ) external returns (uint256);
    function burn(uint256 tokenId) external;
    function addXp(uint256 id, uint256 amount) external;
    function useStamina(uint256 id, uint256 stamina) external;
    function addXpToAllocate(address player, uint256 amount) external;
    function alternativeHeal(uint256 id, uint256 amountToHeal) external;

    function getStatsDatas(
        uint256 id
    )
        external
        view
        returns (
            uint256 _maxHp,
            uint256 _hp,
            uint256 _strength,
            uint256 _defense
        );

    function getXpDatas(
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

    function getActualStamina(uint256 id) external view returns (uint256);

    function ownerOf(uint256 id) external view returns (address);
}
