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

abstract contract Gear is ERC1155 {
    IManager internal Manager;
    IGameManager internal GameManager;
    ISestertius public Sestertius;
    address internal Treasury;

    uint256 public MAX_ID;
    bool public freeTransfers;

    struct GearStruct {
        uint256 maxSupply;
        uint256 sesPrice;
        uint256 underlyingPrice;
        uint256 defense;
        uint256 levelRequired;
        string name;
        uint256 dropChance; // out of 1000
        uint256 supply;
        IERC20 underlyingToken;
        uint256 bonusStat;
    }

    mapping(uint256 => GearStruct) public gears;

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
            "Gear: no role"
        );
        _;
    }

    modifier validId(uint256 id) {
        require(id < MAX_ID, "Gear: invalid id");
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

    function setFreeTransfers(
        bool _freeTransfers
    ) external onlyRole("MASTER_ADMIN") {
        freeTransfers = _freeTransfers;
    }

    function setURI(
        string memory newBaseURI
    ) external onlyRole("MASTER_ADMIN") {
        _setURI(newBaseURI);
    }

    function createGear(
        uint256 sesPrice,
        uint256 underlyingPrice,
        uint256 defense,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance,
        address underlyingToken,
        uint256 bonusStat
    ) public virtual onlyRole("GAME_ADMIN") {
        gears[MAX_ID] = GearStruct(
            0,
            sesPrice,
            underlyingPrice,
            defense,
            levelRequired,
            name,
            dropChance,
            0,
            IERC20(underlyingToken),
            bonusStat
        );
        MAX_ID++;
    }

    function modifyGear(
        uint256 id,
        uint256 sesPrice,
        uint256 underlyingPrice,
        uint256 defense,
        uint256 levelRequired,
        string memory name,
        uint256 dropChance,
        address underlyingToken,
        uint256 bonusStat
    ) external virtual onlyRole("GAME_ADMIN") validId(id) {
        GearStruct storage gear = gears[id];
        gear.sesPrice = sesPrice;
        gear.underlyingPrice = underlyingPrice;
        gear.defense = defense;
        gear.levelRequired = levelRequired;
        gear.name = name;
        gear.dropChance = dropChance;
        gear.underlyingToken = IERC20(underlyingToken);
        gear.bonusStat = bonusStat;
    }

    function addSupply(
        uint256 id,
        uint256 toAdd
    ) external onlyRole("GAME_ADMIN") validId(id) {
        gears[id].maxSupply += toAdd;
    }

    function update() public virtual onlyRole("MASTER_ADMIN") {
        Sestertius = ISestertius(GameManager.getContract("Sestertius"));
        Treasury = Manager.getContract("Treasury");
    }

    function _update(
        address from,
        address to,
        uint256[] memory _tokenIds,
        uint256[] memory _amounts
    ) internal override(ERC1155) {
        require(
            freeTransfers ||
                GameManager.hasRoleByName("GEAR_TRADER", from) ||
                GameManager.hasRoleByName("GEAR_TRADER", to),
            "Gear: transfers are disabled"
        );
        super._update(from, to, _tokenIds, _amounts);
    }

    function getDefense(uint256 id) external view returns (uint256) {
        return gears[id].defense;
    }

    function getBonusStat(uint256 id) external view returns (uint256) {
        return gears[id].bonusStat;
    }

    function getLevelRequired(uint256 id) external view returns (uint256) {
        return gears[id].levelRequired;
    }

    function getDropChance(uint256 id) external view returns (uint256) {
        return gears[id].dropChance;
    }
}
