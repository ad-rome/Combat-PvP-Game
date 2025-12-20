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

import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "../../interfaces/ISestertius.sol";
import "../../interfaces/IGameManager.sol";
import "../../../interfaces/IManager.sol";

abstract contract WeaponOld1 is ERC1155 {
    IManager internal Manager;
    IGameManager internal GameManager;
    ISestertius public Sestertius;
    address internal Treasury;

    uint256 public MAX_ID;

    struct WeaponStruct {
        uint256 maxSupply;
        uint256 sesPrice;
        uint256 underlyingPrice;
        uint256 strength;
        uint256 levelRequired;
        string name;
        uint256 dropChance; // out of 1000
        uint256 supply;
        IERC20 underlyingToken;
    }

    mapping(uint256 => WeaponStruct) public weapons;

    constructor(
        address manager,
        address gameManager,
        string memory name
    ) ERC1155(name) {
        Manager = IManager(manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(
            GameManager.hasRoleByName(roleName, msg.sender),
            "Weapon: no role"
        );
        _;
    }

    modifier validId(uint256 id) {
        require(id < MAX_ID, "Weapon: invalid id");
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

    function setURI(
        string memory newBaseURI
    ) external onlyRole("MASTER_ADMIN") {
        _setURI(newBaseURI);
    }

    function createWeapon(
        uint256 sesPrice,
        uint256 underlyingPrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance,
        address underlyingToken
    ) public virtual onlyRole("GAME_ADMIN") {
        weapons[MAX_ID] = WeaponStruct(
            0,
            sesPrice,
            underlyingPrice,
            strength,
            levelRequired,
            name,
            dropChance,
            0,
            IERC20(underlyingToken)
        );
        MAX_ID++;
    }

    function modifyWeapon(
        uint256 id,
        uint256 sesPrice,
        uint256 underlyingPrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance,
        address underlyingToken
    ) external virtual onlyRole("GAME_ADMIN") validId(id) {
        WeaponStruct storage weapon = weapons[id];
        weapon.sesPrice = sesPrice;
        weapon.underlyingPrice = underlyingPrice;
        weapon.strength = strength;
        weapon.levelRequired = levelRequired;
        weapon.name = name;
        weapon.dropChance = dropChance;
        weapon.underlyingToken = IERC20(underlyingToken);
    }

    function addSupply(
        uint256 id,
        uint256 toAdd
    ) external onlyRole("GAME_ADMIN") validId(id) {
        weapons[id].maxSupply += toAdd;
    }

    function update() public virtual onlyRole("MASTER_ADMIN") {
        Sestertius = ISestertius(GameManager.getContract("Sestertius"));
        Treasury = Manager.getContract("Treasury");
    }

    function getStrength(uint256 id) external view returns (uint256) {
        return weapons[id].strength;
    }

    function getLevelRequired(uint256 id) external view returns (uint256) {
        return weapons[id].levelRequired;
    }

    function getDropChance(uint256 id) external view returns (uint256) {
        return weapons[id].dropChance;
    }
}