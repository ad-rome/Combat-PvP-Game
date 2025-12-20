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

import "./lib/Quest.sol";

contract DailyQuest is Quest {
    constructor(address manager) Quest(manager, "DailyQuest", 1 days) {}

    function updateQuestProgress(
        address player,
        uint256 questIdSent,
        uint256 _progress
    ) external override onlyRole("ARENA") {
        uint256 currentQuestId = getQuest()[0];
        if (currentQuestId != questIdSent) {
            return;
        }
        bytes32 key = getCompositeKey(player, questIdSent);
        userQuestProgress[key].progress += _progress;
    }

    function claimQuestRewards() external override {
        (uint256 sumSES, uint256 sumXp) = getUnclaimedRewards(msg.sender);
        bytes32 key = getCompositeKey(msg.sender, getQuest()[0]);
        userQuestProgress[key].claimed = true;
        Sestertius.distribute(sumSES, msg.sender);
        Warrior.addXpToAllocate(msg.sender, sumXp);
    }

    function getQuestStatus(
        address player
    ) public view override returns (bool[] memory) {
        bool[] memory _questStatus = new bool[](1);
        uint256 currentQuestId = getQuest()[0];
        bytes32 key = getCompositeKey(player, currentQuestId);
        bool completed = userQuestProgress[key].progress >=
            quests[currentQuestId].objective;
        _questStatus[0] = completed;
        return _questStatus;
    }

    function getQuest() public view override returns (uint256[] memory) {
        uint256[] memory _questIds = new uint256[](1);
        uint256 dayIndex = block.timestamp / duration;
        _questIds[0] = dayIndex % questId;
        return _questIds;
    }

    function getUnclaimedRewards(
        address player
    ) public view override returns (uint256 sumSES, uint256 sumXp) {
        uint256 currentQuestId = getQuest()[0];
        bytes32 key = getCompositeKey(player, currentQuestId);
        if (getQuestStatus(player)[0] && !userQuestProgress[key].claimed) {
            sumSES += quests[currentQuestId].SESRewards;
            sumXp += quests[currentQuestId].xpReward;
        }
        return (sumSES, sumXp);
    }
}
