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
import "../../interfaces/ISestertius.sol";
import "../../../interfaces/IManager.sol";

abstract contract WeaponOld is ERC1155 {
    IManager internal Manager;
    ISestertius public Sestertius;
    address internal Treasury;

    uint256 public MAX_ID;

    struct WeaponStruct {
        uint256 maxSupply;
        uint256 sesPrice;
        uint256 nativePrice;
        uint256 strength;
        uint256 levelRequired;
        string name;
        uint256 dropChance; // out of 1000
        uint256 supply;
    }

    mapping(uint256 => WeaponStruct) public weapons;

    constructor(address manager, string memory name) ERC1155(name) {
        Manager = IManager(manager);
    }

    modifier onlyOwner() {
        require(msg.sender == Manager.owner(), "Not authorized");
        _;
    }

    modifier validId(uint256 id) {
        require(id < MAX_ID, "Invalid id");
        _;
    }

    function setManager(address manager) external onlyOwner {
        Manager = IManager(manager);
    }

    function createWeapon(
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) public virtual onlyOwner {
        weapons[MAX_ID] = WeaponStruct(
            0,
            sesPrice,
            nativePrice,
            strength,
            levelRequired,
            name,
            dropChance,
            0
        );
        MAX_ID++;
    }

    function modifyWeapon(
        uint256 id,
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 strength,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) external virtual onlyOwner validId(id) {
        WeaponStruct storage weapon = weapons[id];
        weapon.sesPrice = sesPrice;
        weapon.nativePrice = nativePrice;
        weapon.strength = strength;
        weapon.levelRequired = levelRequired;
        weapon.name = name;
        weapon.dropChance = dropChance;
    }

    function addSupply(
        uint256 id,
        uint256 toAdd
    ) external onlyOwner validId(id) {
        weapons[id].maxSupply += toAdd;
    }

    function update() public virtual onlyOwner {
        Sestertius = ISestertius(_getContract("Sestertius"));
        Treasury = _getContract("Treasury");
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

    function _getContract(string memory name) internal view returns (address) {
        return Manager.getContract(name);
    }
}
