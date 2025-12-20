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
import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import "./interfaces/IWarrior.sol";
import "./interfaces/IGameManager.sol";

contract PublicBath is ReentrancyGuard {
    IGameManager private GameManager;
    IWarrior public Warrior;

    uint256 private _timeForOneHP = 3 minutes;

    struct Bath {
        uint256 startTime;
        uint256 endTime;
    }

    mapping(address => mapping(uint256 => Bath)) public bathByIdByUser;
    mapping(address => uint256[]) public onGoingBaths;
    mapping(uint256 => address) public ownerOf;

    constructor(address gameManager) {
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(
            GameManager.hasRoleByName(roleName, msg.sender),
            "Public Baths: no role"
        );
        _;
    }

    function setGameManager(
        address gameManager
    ) external onlyRole("MASTER_ADMIN") {
        GameManager = IGameManager(gameManager);
    }

    function setTimeForOneHP(
        uint256 __timeForOneHP
    ) external onlyRole("GAME_ADMIN") {
        _timeForOneHP = __timeForOneHP;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        Warrior = IWarrior(GameManager.getContract("Warrior"));
    }

    function startBath(uint256 id) external nonReentrant {
        uint256 timeNeeded = getBathDuration(id);
        require(timeNeeded > 0, "Public Baths: healing not needed");

        Warrior.safeTransferFrom(msg.sender, address(this), id);
        ownerOf[id] = msg.sender;
        bathByIdByUser[msg.sender][id] = Bath(
            block.timestamp,
            block.timestamp + timeNeeded
        );
        onGoingBaths[msg.sender].push(id);
    }

    function endBath(uint256 id) external nonReentrant {
        require(ownerOf[id] == msg.sender, "Public Baths: not owner");
        Bath storage deposit = bathByIdByUser[msg.sender][id];
        require(
            block.timestamp > deposit.endTime,
            "Public Baths: not finished"
        );

        ownerOf[id] = address(0);
        deposit.startTime = 0;
        deposit.endTime = 0;
        _removeFromList(onGoingBaths[msg.sender], id);

        (uint256 maxHp, , , ) = Warrior.getStatsDatas(id);
        Warrior.alternativeHeal(id, maxHp);
        Warrior.safeTransferFrom(address(this), msg.sender, id);
    }

    function getBathDuration(uint256 id) public view returns (uint256) {
        (uint256 warriorMaxHP, uint256 warriorHP, , ) = Warrior.getStatsDatas(
            id
        );
        return _timeForOneHP * (warriorMaxHP - warriorHP);
    }

    function getOnGoingLength(address user) external view returns (uint256) {
        return onGoingBaths[user].length;
    }

    function _removeFromList(uint256[] storage list, uint256 id) private {
        uint256 _length = list.length;
        for (uint256 i = 0; i < _length; i++) {
            if (list[i] == id) {
                list[i] = list[_length - 1];
                list.pop();
            }
        }
    }

    function onERC721Received(
        address,
        address,
        uint256,
        bytes calldata
    ) external pure returns (bytes4) {
        return IERC721Receiver.onERC721Received.selector;
    }
}
