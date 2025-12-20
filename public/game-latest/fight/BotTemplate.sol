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

import "../interfaces/IWeapon.sol";
import "../interfaces/IGear.sol";
import "../interfaces/IGameManager.sol";
import "../../interfaces/IManager.sol";

contract BotTemplate {
    IManager private Manager;
    IGameManager private GameManager;

    uint256 public templateId;

    struct Equipment {
        address token;
        uint256 id;
    }

    struct BotStats {
        string name;
        uint256 level;
        uint256 maxHp;
        uint256 hp;
        uint256 strength;
        uint256 defense;
        uint256 agility;
        Equipment weapon;
        Equipment gear;
    }

    mapping(uint256 => BotStats) public templates;

    constructor(address manager, address gameManager) {
        Manager = IManager(manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(_hasRoleByName(roleName, msg.sender), "BotTemplate: no role");
        _;
    }

    function setManager(address manager) external onlyRole("MASTER_ADMIN") {
        Manager = IManager(manager);
    }

    function setGameManager(
        address gameManager
    ) external onlyRole("MASTER_ADMIN") {
        GameManager = IGameManager(gameManager);
    }

    function update() external onlyRole("MASTER_ADMIN") {}

    function createTemplate(
        string memory name,
        uint256 level,
        uint256 maxHp,
        uint256 strength,
        uint256 defense,
        uint256 agility,
        address weapon,
        uint256 weaponId,
        address gear,
        uint256 gearId
    ) external onlyRole("GAME_ADMIN") {
        templates[templateId] = BotStats(
            name,
            level,
            maxHp,
            maxHp,
            strength,
            defense,
            agility,
            Equipment(weapon, weaponId),
            Equipment(gear, gearId)
        );
        templateId++;
    }

    function modifyTemplateStats(
        uint256 id,
        uint256 maxHp,
        uint256 strength,
        uint256 defense,
        uint256 agility
    ) external onlyRole("GAME_ADMIN") {
        BotStats storage _template = templates[id];
        _template.maxHp = maxHp;
        _template.strength = strength;
        _template.defense = defense;
        _template.agility = agility;
    }

    function modifyTemplateWeapon(
        uint256 id,
        address weapon,
        uint256 weaponId
    ) external onlyRole("GAME_ADMIN") {
        BotStats storage _template = templates[id];
        _template.weapon = Equipment(weapon, weaponId);
    }

    function modifyTemplateGear(
        uint256 id,
        address gear,
        uint256 gearId
    ) external onlyRole("GAME_ADMIN") {
        BotStats storage _template = templates[id];
        _template.gear = Equipment(gear, gearId);
    }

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
        )
    {
        BotStats memory template = templates[id];
        return (
            template.maxHp,
            template.hp,
            template.strength,
            template.defense,
            template.agility
        );
    }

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
        )
    {
        return (0, 0, templates[id].level, 0);
    }

    function getWeapon(
        uint256 id
    ) external view returns (Equipment memory weapon) {
        return templates[id].weapon;
    }

    function getGear(uint256 id) external view returns (Equipment memory gear) {
        return templates[id].gear;
    }

    function _getContract(string memory name) internal view returns (address) {
        return Manager.getContract(name);
    }

    function _getGameContract(
        string memory name
    ) internal view returns (address) {
        return GameManager.getContract(name);
    }

    function _hasRoleByName(
        string memory roleName,
        address account
    ) internal view returns (bool) {
        return GameManager.hasRoleByName(roleName, account);
    }

    receive() external payable {}
}
