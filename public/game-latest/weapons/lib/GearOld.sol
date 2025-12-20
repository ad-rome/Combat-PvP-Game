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

abstract contract GearOld is ERC1155 {
    IManager internal Manager;
    ISestertius public Sestertius;
    address internal Treasury;

    uint256 public MAX_ID;

    struct GearStruct {
        uint256 maxSupply;
        uint256 sesPrice;
        uint256 nativePrice;
        uint256 defense;
        uint256 levelRequired;
        string name;
        uint256 dropChance; // out of 1000
        uint256 supply;
    }

    mapping(uint256 => GearStruct) public gears;

    constructor(address manager, string memory name) ERC1155(name) {
        Manager = IManager(manager);
    }

    modifier onlyOwner() {
        require(msg.sender == Manager.owner(), "Gear: Not authorized");
        _;
    }

    modifier validId(uint256 id) {
        require(id < MAX_ID, "Gear: Invalid id");
        _;
    }

    function setManager(address manager) external onlyOwner {
        Manager = IManager(manager);
    }

    function createGear(
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 defense,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) public virtual onlyOwner {
        gears[MAX_ID] = GearStruct(
            0,
            sesPrice,
            nativePrice,
            defense,
            levelRequired,
            name,
            dropChance,
            0
        );
        MAX_ID++;
    }

    function modifyGear(
        uint256 id,
        uint256 sesPrice,
        uint256 nativePrice,
        uint256 defense,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance
    ) external virtual onlyOwner validId(id) {
        GearStruct storage gear = gears[id];
        gear.sesPrice = sesPrice;
        gear.nativePrice = nativePrice;
        gear.defense = defense;
        gear.levelRequired = levelRequired;
        gear.name = name;
        gear.dropChance = dropChance;
    }

    function addSupply(
        uint256 id,
        uint256 toAdd
    ) external onlyOwner validId(id) {
        gears[id].maxSupply += toAdd;
    }

    function update() public virtual onlyOwner {
        Sestertius = ISestertius(_getContract("Sestertius"));
        Treasury = _getContract("Treasury");
    }

    function getDefense(uint256 id) external view returns (uint256) {
        return gears[id].defense;
    }

    function getLevelRequired(uint256 id) external view returns (uint256) {
        return gears[id].levelRequired;
    }

    function getDropChance(uint256 id) external view returns (uint256) {
        return gears[id].dropChance;
    }

    function _getContract(string memory name) internal view returns (address) {
        return Manager.getContract(name);
    }
}
