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
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "../interfaces/ISestertius.sol";
import "../interfaces/IGameManager.sol";
import "../../interfaces/IManager.sol";

contract ArenaLeaderboard is ReentrancyGuard {
    IManager private Manager;
    IGameManager private GameManager;
    ISestertius public Sestertius;
    IERC20 public Token;

    uint256 public currentSeason = 1;
    bool public isPaused;

    struct WarriorLeaderboard {
        uint256 kills;
        uint256 survivals;
        uint256 damages;
    }

    struct Prizes {
        uint256 SESPrize;
        uint256 TokenPrize;
    }

    // season => warriorId => stats - get the warriorIds from Warrior contract
    mapping(uint256 => mapping(uint256 => WarriorLeaderboard))
        public warriorStatsPerSeason;
    mapping(address => mapping(uint256 => uint256))
        public winnersPrizesBySeason;
    mapping(uint256 => Prizes) public seasonPrizePool;
    mapping(address => Prizes) public userHasClaimed;

    constructor(address _manager, address gameManager) {
        Manager = IManager(_manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(
            GameManager.hasRoleByName(roleName, msg.sender),
            "Arena Leaderboard: no role"
        );
        _;
    }

    function setManager(address _manager) external onlyRole("MASTER_ADMIN") {
        Manager = IManager(_manager);
    }

    function setGameManager(
        address gameManager
    ) external onlyRole("MASTER_ADMIN") {
        GameManager = IGameManager(gameManager);
    }

    function setCurrentSeason(uint256 _season) external onlyRole("GAME_ADMIN") {
        currentSeason = _season;
    }

    function setIsPaused(bool _isPaused) external onlyRole("GAME_ADMIN") {
        isPaused = _isPaused;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        Token = IERC20(Manager.getContract("Token"));

        // Game
        Sestertius = ISestertius(GameManager.getContract("Sestertius"));
    }

    function setSeasonPrizePool(
        uint256 _season,
        uint256 _SESPrize,
        uint256 _TokenPrize
    ) external onlyRole("MASTER_ADMIN") {
        seasonPrizePool[_season] = Prizes(_SESPrize, _TokenPrize);
    }

    /**
     * @dev - set winners and prizes for each season
     * @param _prizes - array of % of the prize pool
     */
    function setSeasonWinners(
        uint256 _season,
        address[] memory _winners,
        uint256[] memory _prizes
    ) external onlyRole("MASTER_ADMIN") {
        for (uint256 i = 0; i < _winners.length; i++) {
            winnersPrizesBySeason[_winners[i]][_season] = _prizes[i];
        }
    }

    function addToLeaderboard(
        uint256 id,
        uint256 kills,
        uint256 survivals,
        uint256 damages
    ) external {
        require(
            GameManager.hasRoleByName("ARENA", msg.sender),
            "Arena Leaderboard: not an arena"
        );
        if (isPaused) return;
        WarriorLeaderboard storage _leaderboard = warriorStatsPerSeason[
            currentSeason
        ][id];
        _leaderboard.kills += kills;
        _leaderboard.survivals += survivals;
        _leaderboard.damages += damages;
    }

    function claimPrize(uint256 _season) external nonReentrant {
        (uint256 _SESREwards, uint256 _TokenRewards) = getRewards(
            _season,
            msg.sender
        );
        winnersPrizesBySeason[msg.sender][_season] = 0;
        if (_SESREwards > 0) {
            Sestertius.distribute(_SESREwards, msg.sender);
            userHasClaimed[msg.sender].SESPrize += _SESREwards;
        }
        if (_TokenRewards > 0) {
            Token.transfer(msg.sender, _TokenRewards);
            userHasClaimed[msg.sender].TokenPrize += _TokenRewards;
        }
    }

    function getRewards(
        uint256 _season,
        address player
    ) public view returns (uint256 _SESREwards, uint256 _TokenRewards) {
        uint256 share = winnersPrizesBySeason[player][_season];
        if (share == 0) return (0, 0);
        _SESREwards = (seasonPrizePool[_season].SESPrize * share) / 100;
        _TokenRewards = (seasonPrizePool[_season].TokenPrize * share) / 100;
        return (_SESREwards, _TokenRewards);
    }

    function withdrawERC20(
        address token,
        uint256 amount
    ) external onlyRole("MASTER_ADMIN") {
        IERC20(token).transfer(msg.sender, amount);
    }

    function withdrawNative(uint256 amount) external onlyRole("MASTER_ADMIN") {
        bool tmpSuccess;
        (tmpSuccess, ) = payable(msg.sender).call{value: amount, gas: 30000}(
            ""
        );
    }

    receive() external payable {}
}
