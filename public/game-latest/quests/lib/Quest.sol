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

import "../../interfaces/ISestertius.sol";
import "../../interfaces/IWarrior.sol";
import "../../interfaces/IGameManager.sol";

abstract contract Quest {
    IGameManager internal GameManager;
    ISestertius public Sestertius;
    IWarrior public Warrior;

    string public name;
    uint256 public duration;

    uint256 public questId;

    struct QuestDescription {
        string name;
        string description;
        uint256 objective;
        uint256 xpReward;
        uint256 SESRewards;
    }

    mapping(uint256 => QuestDescription) public quests;

    struct UserProgress {
        uint256 progress;
        bool claimed;
    }

    mapping(bytes32 => UserProgress) public userQuestProgress;

    constructor(address gameManager, string memory _name, uint256 _duration) {
        GameManager = IGameManager(gameManager);
        name = _name;
        duration = _duration;
    }

    modifier onlyRole(string memory roleName) {
        require(GameManager.hasRoleByName(roleName, msg.sender), "Quest: no role");
        _;
    }

    function setGameManager(
        address gameManager
    ) external onlyRole("MASTER_ADMIN") {
        GameManager = IGameManager(gameManager);
    }

    function setDuration(uint256 _duration) external onlyRole("MASTER_ADMIN") {
        duration = _duration;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        Sestertius = ISestertius(GameManager.getContract("Sestertius"));
        Warrior = IWarrior(GameManager.getContract("Warrior"));
    }

    function createQuest(
        string memory _name,
        string memory description,
        uint256 condition,
        uint256 xpReward,
        uint256 SESRewards
    ) public onlyRole("GAME_ADMIN") {
        quests[questId] = QuestDescription(
            _name,
            description,
            condition,
            xpReward,
            SESRewards
        );
        questId++;
    }

    function modifyQuest(
        uint256 id,
        string memory _name,
        string memory description,
        uint256 condition,
        uint256 xpReward,
        uint256 SESRewards
    ) external virtual onlyRole("GAME_ADMIN") {
        quests[id] = QuestDescription(
            _name,
            description,
            condition,
            xpReward,
            SESRewards
        );
    }

    function updateQuestProgress(
        address player,
        uint256 questIdSent,
        uint256 _progress
    ) external virtual {}

    function getQuestStatus(
        address player
    ) external view virtual returns (bool[] memory) {}

    function getQuest()
        public
        view
        virtual
        returns (uint256[] memory _questIds)
    {}

    function claimQuestRewards() external virtual {}

    function getUnclaimedRewards(
        address player
    ) public view virtual returns (uint256 sumSES, uint256 sumXp) {}

    function getCompositeKey(
        address player,
        uint256 _questId
    ) public view returns (bytes32) {
        uint256 periodIndex = block.timestamp / duration;
        return keccak256(abi.encodePacked(player, _questId, periodIndex));
    }
}
