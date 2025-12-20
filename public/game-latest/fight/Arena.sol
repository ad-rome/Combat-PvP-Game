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

import "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./lib/WarriorLib.sol";
import "./lib/BotLib.sol";
import "../interfaces/IWeapon.sol";
import "../interfaces/IGear.sol";
import "../interfaces/ISestertius.sol";
import "../interfaces/IQuest.sol";
import "../interfaces/ILeaderboard.sol";
import "../interfaces/IRandomizer.sol";
import "../interfaces/IGameManager.sol";
import "../../interfaces/IManager.sol";

contract Arena is ReentrancyGuard {
    using WarriorLib for IWarrior;
    using BotLib for IBotTemplate;

    IManager private Manager;
    IGameManager private GameManager;
    IRandomizer private Randomizer;
    IWarrior public Warrior;
    IBotTemplate public BotTemplate;
    ISestertius public Sestertius;
    IERC20 public Token;
    IQuest private DailyQuest;
    ILeaderboard private Leaderboard;
    IWeapon private ArenaWeapons;
    IGear private ArenaGears;
    address private Treasury;

    uint256 public baseRegistrationPrice = 0.5 ether;
    uint256 private _lvlMultiplier = 0;
    uint256 private _maxLvl = 5;
    uint256 private _toTreasury = 0;

    uint256 public registrationDuration = 1 hours;
    uint256 public roundDuration = 3 minutes;
    uint256 public gameStopsAt = 2;
    uint256 public minWarriors = 3;
    uint256 public maxWarriors = 15;
    uint256 public minLevel = 1;
    uint256 public maxLevel = 10;

    uint256 public gameId = 1;

    uint256 public sestertiusPizePool = 100 ether;
    uint256 private _sestertiusRatio = 20; // 20% of damages sent in SES

    uint256 public xpDamagesRatio = 40; // 40%
    uint256 public xpDamagesReceivedRatio = 10; // 10%
    uint256 public xpBonusKill = 20;
    uint256 public levelKillBonus = 1; // 1 level
    uint256 public xpBonusKillHigherLevel = 10;
    uint256 public xpRegistration = 10;
    uint256 public xpBonusWin = 40;
    uint256 public sestertiusBonusKill = 20 ether;

    uint256 public botIdStart = 10000;
    uint256 public botId = botIdStart;
    uint256 private _botDivider = 2; // 2
    uint256 private _additionalBots = 1;

    uint256 public agilityBonus = 6;
    uint256 private _maxAgility = 30;

    struct UserInfos {
        uint256 warriorRegistered;
        mapping(uint256 => bool) hasAttacked;
        uint256 kills;
    }

    struct WarriorInfos {
        uint256 agility;
    }

    struct Bot {
        uint256 templateId;
        uint256 hp;
    }

    struct Game {
        uint256 startTime; // deprecated
        uint256 endTime;
        uint256 firstRoundStartTime;
        uint256 totalWarriors;
        uint256 totalWarriorsLeft;
        uint256[] warriorsIds;
        uint256[] winners;
        uint256 prizePool;
    }

    struct Equipment {
        address token;
        uint256 id;
    }

    mapping(uint256 id => Game) public games;
    mapping(address => mapping(uint256 => UserInfos)) public userInfosOnGame;
    mapping(address => uint256) public userLastGameClaimed;
    mapping(address => uint256) public userWarriorId;
    mapping(uint256 => address) public warriorsOwners;
    mapping(uint256 => mapping(uint256 => WarriorInfos))
        public warriorInfoOnGame;
    mapping(uint256 => Bot) public bots;

    uint256 private PRECISION = 1e18;
    uint256 private _defenseMultiplier = 3;

    event RegistrationOpened(
        uint256 gameId,
        uint256 firstRoundStartTime,
        uint256 timestamp
    );
    event BotCreated(uint256 botId, uint256 templateId, uint256 hp);
    event Attack(
        uint256 attackerId,
        uint256 victimId,
        uint256 damages,
        uint256 hpLeft,
        uint256 timestamp
    );
    event AttackAvoided(
        uint256 attackerId,
        uint256 victimId,
        uint256 timestamp
    );
    event Kill(uint256 killerId, uint256 victimId, uint256 totalAttackerKills);
    event GameEnded(
        uint256 gameId,
        uint256 totalWarriorsLeft,
        uint256[] winners,
        uint256 timestamp
    );

    constructor(address manager, address gameManager) {
        Manager = IManager(manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(
            GameManager.hasRoleByName(roleName, msg.sender),
            "Arena: no role"
        );
        _;
    }

    modifier validMove() {
        (
            UserInfos storage _userInfos,
            ,
            Game storage currentGame,
            uint256 roundId
        ) = _getContext(msg.sender);

        require(
            _userInfos.warriorRegistered != 0,
            "Arena: no warrior registered"
        );

        if (roundId == 0) {
            require(
                block.timestamp > currentGame.firstRoundStartTime &&
                    currentGame.firstRoundStartTime != 0,
                "Arena: not started"
            );
        }

        require(
            !_userInfos.hasAttacked[roundId],
            "Arena: already made a move this round"
        );

        require(
            userWarriorId[msg.sender] != 0,
            "Arena: warrior is dead or not registered"
        );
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

    function setBaseRegistrationPrices(
        uint256 _basePrice
    ) external onlyRole("MASTER_ADMIN") {
        baseRegistrationPrice = _basePrice;
    }

    function setLvlMultiplier(
        uint256 __lvlMultiplier
    ) external onlyRole("MASTER_ADMIN") {
        _lvlMultiplier = __lvlMultiplier;
    }

    function setMaxLvl(uint256 __maxLvl) external onlyRole("MASTER_ADMIN") {
        _maxLvl = __maxLvl;
    }

    function setSestertiusPizePool(
        uint256 _sestertiusPizePool
    ) external onlyRole("MASTER_ADMIN") {
        sestertiusPizePool = _sestertiusPizePool;
    }

    function setSestertiusRatio(
        uint256 __sestertiusRatio
    ) external onlyRole("MASTER_ADMIN") {
        _sestertiusRatio = __sestertiusRatio;
    }

    function setRegistrationDuration(
        uint256 duration
    ) external onlyRole("GAME_ADMIN") {
        registrationDuration = duration;
    }

    function setRoundDuration(
        uint256 duration
    ) external onlyRole("GAME_ADMIN") {
        roundDuration = duration;
    }

    function setGameStopsAt(
        uint256 _gameStopsAt
    ) external onlyRole("GAME_ADMIN") {
        gameStopsAt = _gameStopsAt;
    }

    function setMinWarriors(
        uint256 _minWarriors
    ) external onlyRole("GAME_ADMIN") {
        minWarriors = _minWarriors;
    }

    function setMaxWarriors(
        uint256 _maxWarriors
    ) external onlyRole("GAME_ADMIN") {
        maxWarriors = _maxWarriors;
    }

    function setMinMaxLevel(
        uint256 _minLevel,
        uint256 _maxLevel
    ) external onlyRole("GAME_ADMIN") {
        minLevel = _minLevel;
        maxLevel = _maxLevel;
    }

    function setSestertiusBonusKill(
        uint256 _sestertiusBonusKill
    ) external onlyRole("GAME_ADMIN") {
        sestertiusBonusKill = _sestertiusBonusKill;
    }

    function setXpDamagesRatio(
        uint256 _xpDamagesRatio
    ) external onlyRole("GAME_ADMIN") {
        xpDamagesRatio = _xpDamagesRatio;
    }

    function setXpDamagesReceivedRatio(
        uint256 _xpDamagesReceivedRatio
    ) external onlyRole("GAME_ADMIN") {
        xpDamagesReceivedRatio = _xpDamagesReceivedRatio;
    }

    function setXpBonusKill(
        uint256 _xpBonusKill
    ) external onlyRole("GAME_ADMIN") {
        xpBonusKill = _xpBonusKill;
    }

    function setLevelKillBonus(
        uint256 _levelKillBonus
    ) external onlyRole("GAME_ADMIN") {
        levelKillBonus = _levelKillBonus;
    }

    function setXpBonusKillHigherLevel(
        uint256 _xpBonusKillHigherLevel
    ) external onlyRole("GAME_ADMIN") {
        xpBonusKillHigherLevel = _xpBonusKillHigherLevel;
    }

    function setXpRegistration(
        uint256 _xpRegistration
    ) external onlyRole("GAME_ADMIN") {
        xpRegistration = _xpRegistration;
    }

    function setBotIdStart(
        uint256 _botIdStart
    ) external onlyRole("GAME_ADMIN") {
        botIdStart = _botIdStart;
    }

    function resetBotId() external onlyRole("GAME_ADMIN") {
        botId = botIdStart;
    }

    function setBotDivider(
        uint256 __botDivider
    ) external onlyRole("GAME_ADMIN") {
        _botDivider = __botDivider;
    }

    function setAdditionalBots(
        uint256 __additionalBots
    ) external onlyRole("GAME_ADMIN") {
        _additionalBots = __additionalBots;
    }

    function setAgility(
        uint256 _agilityBonus,
        uint256 __maxAgility
    ) external onlyRole("GAME_ADMIN") {
        agilityBonus = _agilityBonus;
        _maxAgility = __maxAgility;
    }

    function setDefenseMultiplier(
        uint256 __defenseMultiplier
    ) external onlyRole("GAME_ADMIN") {
        _defenseMultiplier = __defenseMultiplier;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        Token = IERC20(_getContract("WS"));
        Treasury = _getContract("Treasury");

        // Game
        Warrior = IWarrior(_getGameContract("Warrior"));
        BotTemplate = IBotTemplate(_getGameContract("BotTemplate"));
        Sestertius = ISestertius(_getGameContract("Sestertius"));
        DailyQuest = IQuest(_getGameContract("DailyQuest"));
        Leaderboard = ILeaderboard(_getGameContract("ArenaLeaderboard"));
        ArenaWeapons = IWeapon(_getGameContract("ArenaWeapons"));
        ArenaGears = IGear(_getGameContract("ArenaGears"));
        Randomizer = IRandomizer(_getGameContract("Randomizer"));
    }

    function openRegistrations() external onlyRole("GAME_ADMIN") {
        Game storage currentGame = games[gameId];
        require(
            currentGame.firstRoundStartTime == 0,
            "Arena: game already started"
        );
        if (gameId > 1) {
            require(games[gameId - 1].endTime != 0, "Arena: game not ended");
        }

        currentGame.firstRoundStartTime =
            block.timestamp +
            registrationDuration;

        emit RegistrationOpened(
            gameId,
            currentGame.firstRoundStartTime,
            block.timestamp
        );
    }

    function endGame() external onlyRole("GAME_ADMIN") {
        Game storage currentGame = games[gameId];
        uint256 roundId = getCurrentRound();
        require(
            currentGame.totalWarriors < minWarriors,
            "Arena: game is valid"
        );

        if (roundId == 0) {
            require(
                block.timestamp > currentGame.firstRoundStartTime,
                "Arena: not started"
            );
        }

        botId = botIdStart;

        currentGame.endTime = block.timestamp;
        emit GameEnded(
            gameId,
            currentGame.totalWarriorsLeft,
            currentGame.winners,
            block.timestamp
        );

        gameId++;
    }

    function depositWarrior(uint256 tokenId) external nonReentrant {
        (
            UserInfos storage _userInfos,
            ,
            Game storage currentGame,

        ) = _getContext(msg.sender);
        require(
            currentGame.firstRoundStartTime != 0,
            "Arena: game not started"
        );
        require(
            currentGame.totalWarriors <= maxWarriors,
            "Arena: max warriors reached"
        );
        require(
            block.timestamp < currentGame.firstRoundStartTime,
            "Arena: registration period over"
        );
        require(userWarriorId[msg.sender] == 0, "Arena: already registered");
        require(_userInfos.warriorRegistered == 0, "Arena: already registered");

        uint256 warriorHps = Warrior.hp(tokenId);
        require(warriorHps > 0, "Arena: warrior is dead");

        uint256 warriorLvl = Warrior.level(tokenId);
        require(
            warriorLvl >= minLevel && warriorLvl <= maxLevel,
            "Arena: not valid level"
        );

        uint256 registrationPrice = getRegistrationPrice(tokenId);
        uint256 feeToTreasury = (registrationPrice * _toTreasury) / 100;
        Token.transferFrom(msg.sender, address(this), registrationPrice);
        Token.transfer(Treasury, feeToTreasury);
        currentGame.prizePool += registrationPrice - feeToTreasury;

        Warrior.safeTransferFrom(msg.sender, address(this), tokenId);
        userWarriorId[msg.sender] = tokenId;
        warriorsOwners[tokenId] = msg.sender;

        _userInfos.warriorRegistered = tokenId;
        (, WarriorInfos storage warriorInfo, , ) = _getContext(msg.sender);
        userLastGameClaimed[msg.sender] = gameId - 1;
        warriorInfo.agility = 0;

        Equipment memory weapon;
        Equipment memory gear;
        weapon.token = Warrior.weapon(tokenId).token;
        gear.token = Warrior.gear(tokenId).token;
        weapon.id = Warrior.weapon(tokenId).id;
        gear.id = Warrior.gear(tokenId).id;
        if (weapon.token != address(0)) {
            warriorInfo.agility += _safeGetBonus(weapon.token, weapon.id);
        }
        if (gear.token != address(0)) {
            warriorInfo.agility += _safeGetBonus(gear.token, gear.id);
        }

        currentGame.warriorsIds.push(userWarriorId[msg.sender]);
        currentGame.totalWarriors++;
        currentGame.totalWarriorsLeft++;

        if (currentGame.totalWarriors == maxWarriors) {
            currentGame.firstRoundStartTime = block.timestamp;
        }
    }

    function withdrawWarrior() external nonReentrant {
        uint256 warriorId = userWarriorId[msg.sender];
        require(warriorId != 0, "Arena: no warrior to withdraw");

        UserInfos storage _userInfos = userInfosOnGame[msg.sender][gameId];
        Game storage currentGame = games[gameId];
        uint256 firstRoundStart = currentGame.firstRoundStartTime;
        uint256 registered = _userInfos.warriorRegistered;

        // Fight already started ?
        require(
            !(firstRoundStart > 0 &&
                block.timestamp > firstRoundStart &&
                registered != 0),
            "Arena: warrior is already registered"
        );

        delete userWarriorId[msg.sender];
        warriorsOwners[warriorId] = address(0);
        _userInfos.warriorRegistered = 0;

        Warrior.safeTransferFrom(address(this), msg.sender, warriorId);

        /* When a player wishes to un register, he gets back his registration fee
        Allowed only during the registration period */
        if (registered != 0) {
            currentGame.totalWarriors--;
            currentGame.totalWarriorsLeft--;

            _removeWarriorFromList(warriorId);

            _refund(warriorId);
        }

        (uint256 token, uint256 sestertius) = _getPendingPrizes(msg.sender);
        if (token != 0 || sestertius != 0) {
            _claimPrize(msg.sender);
            _distributeWinBonus(warriorId);
            DailyQuest.updateQuestProgress(msg.sender, 0, 1);
        }
    }

    function attack() external validMove nonReentrant {
        (UserInfos storage _userInfos, , , uint256 roundId) = _getContext(
            msg.sender
        );

        _handleBots();

        _userInfos.hasAttacked[roundId] = true;

        uint256 attackerId = userWarriorId[msg.sender];
        (
            uint256 warriorToAttack,
            uint256 damages,
            uint256 hpAfterAttack
        ) = _findAndAttack(attackerId);

        Leaderboard.addToLeaderboard(attackerId, 0, 0, damages);
        Warrior.addXp(attackerId, (damages * xpDamagesRatio) / 100);
        Sestertius.distribute(
            (damages * _sestertiusRatio * 1e18) / 100,
            msg.sender
        );

        Warrior.addXp(
            warriorToAttack,
            (damages * xpDamagesReceivedRatio) / 100
        );

        DailyQuest.updateQuestProgress(msg.sender, 2, damages);

        if (hpAfterAttack == 0) {
            _killAndEndGame(msg.sender, attackerId, warriorToAttack);
        } else if (warriorToAttack >= botIdStart) {
            (
                uint256 warriorToAttackByBot,
                ,
                uint256 hpAfterAttackByBot
            ) = _findAndAttack(warriorToAttack);

            if (hpAfterAttackByBot == 0) {
                _killAndEndGame(
                    address(this),
                    warriorToAttack,
                    warriorToAttackByBot
                );
            }
        }
    }

    function upAgility() external validMove nonReentrant {
        (
            UserInfos storage _userInfos,
            WarriorInfos storage warriorInfo,
            ,
            uint256 roundId
        ) = _getContext(msg.sender);

        uint256 toAdd = warriorInfo.agility + agilityBonus > _maxAgility
            ? _maxAgility - warriorInfo.agility
            : agilityBonus;

        if (toAdd == 0) return;

        _handleBots();

        _userInfos.hasAttacked[roundId] = true;
        warriorInfo.agility += toAdd;

        uint256 botAttacker = _findAndPickBotInList(warriorInfo.agility);
        (
            uint256 warriorToAttackByBot,
            ,
            uint256 hpAfterAttackByBot
        ) = _findAndAttack(botAttacker);

        if (hpAfterAttackByBot == 0) {
            _killAndEndGame(address(this), botAttacker, warriorToAttackByBot);
        }
    }

    function claimPrize() external nonReentrant {
        (uint256 prize, ) = _getPendingPrizes(msg.sender);
        if (prize == 0) return;
        uint256 warriorId = userWarriorId[msg.sender];
        _claimPrize(msg.sender);
        _distributeWinBonus(warriorId);
    }

    function getPending(
        address user
    ) external view returns (uint256 prize, uint256 sestertiusPrize) {
        return _getPendingPrizes(user);
    }

    function getCurrentRound() public view returns (uint256) {
        uint256 firstRoundStats = games[gameId].firstRoundStartTime;
        if (firstRoundStats == 0 || block.timestamp < firstRoundStats) return 0;
        return (block.timestamp - firstRoundStats) / roundDuration;
    }

    function getHasAttacked(address user) external view returns (bool) {
        return userInfosOnGame[user][gameId].hasAttacked[getCurrentRound()];
    }

    function getWinners(
        uint256 _gameId
    ) external view returns (uint256[] memory) {
        return games[_gameId].winners;
    }

    function getWarriorsInGame(
        uint256 _gameId
    ) external view returns (uint256[] memory) {
        return games[_gameId].warriorsIds;
    }

    function getRegistrationPrice(
        uint256 _warriorId
    ) public view returns (uint256) {
        uint256 warriorLvl = Warrior.level(_warriorId);
        uint256 m = warriorLvl > _maxLvl
            ? (_maxLvl - 1) * _lvlMultiplier
            : (warriorLvl - 1) * _lvlMultiplier;
        return (baseRegistrationPrice * (100 + m)) / 100;
    }

    function _findAndAttack(
        uint256 attackerId
    )
        private
        returns (
            uint256 warriorToAttack,
            uint256 damages,
            uint256 hpAfterAttack
        )
    {
        uint256 salt = attackerId;
        do {
            (warriorToAttack, salt) = _getRandomWarriorInList(salt);
        } while (warriorToAttack == attackerId); // infinite loop should be avoided with checks just above

        uint256 victimHp;
        if (warriorToAttack < botIdStart) {
            victimHp = Warrior.hp(warriorToAttack);
        } else {
            uint256 tId = bots[warriorToAttack].templateId;
            victimHp = BotTemplate.hp(tId);
        }

        uint256 rand = (Randomizer.getRandomNumber(victimHp)) % 100;
        uint256 victimAgility = warriorInfoOnGame[warriorToAttack][gameId]
            .agility;
        if (rand < victimAgility) {
            emit AttackAvoided(attackerId, warriorToAttack, block.timestamp);
            return (warriorToAttack, 0, victimHp);
        }

        uint256 strength;
        Equipment memory weapon;
        if (attackerId < botIdStart) {
            strength = Warrior.strength(attackerId);
            weapon.token = Warrior.weapon(attackerId).token;
            weapon.id = Warrior.weapon(attackerId).id;
        } else {
            uint256 tId = bots[attackerId].templateId;
            strength = BotTemplate.strength(tId);
            weapon.token = BotTemplate.weapon(tId).token;
            weapon.id = BotTemplate.weapon(tId).id;
        }

        if (weapon.token != address(0)) {
            strength += IWeapon(weapon.token).getStrength(weapon.id);
        }

        damages = _damageCalculator(warriorToAttack, strength);

        if (warriorToAttack < botIdStart) {
            Warrior.loseHP(warriorToAttack, damages);
            hpAfterAttack = Warrior.hp(warriorToAttack);
            emit Attack(
                attackerId,
                warriorToAttack,
                damages,
                hpAfterAttack,
                block.timestamp
            );
        } else {
            _loseBotHP(warriorToAttack, damages);
            hpAfterAttack = bots[warriorToAttack].hp;
            emit Attack(
                attackerId,
                warriorToAttack,
                damages,
                hpAfterAttack,
                block.timestamp
            );
            damages = ((damages * PRECISION) / _botDivider) / PRECISION;
        }

        return (warriorToAttack, damages, hpAfterAttack);
    }

    function _killAndEndGame(
        address attacker,
        uint256 attackerId,
        uint256 warriorToAttack
    ) private {
        (
            UserInfos storage _userInfos,
            ,
            Game storage currentGame,

        ) = _getContext(attacker);

        if (warriorToAttack < botIdStart) {
            address ownerOfAttacked = warriorsOwners[warriorToAttack];
            Warrior.transferFrom(
                address(this),
                ownerOfAttacked,
                warriorToAttack
            );

            Warrior.addXp(warriorToAttack, xpRegistration);
            userWarriorId[ownerOfAttacked] = 0;
            warriorsOwners[warriorToAttack] = address(0);

            DailyQuest.updateQuestProgress(ownerOfAttacked, 0, 1);
        }

        currentGame.totalWarriorsLeft--;
        _removeWarriorFromList(warriorToAttack);

        _userInfos.kills++;
        Leaderboard.addToLeaderboard(attackerId, 1, 0, 0);

        /* Bots levels are never read here, if a bot kills, we don't care about kill xp
        if a bot is killed, player doesn't get bonus xp from level gap from this kill (for now)
        This could cause trouble if more than 10k warriors are minted */
        uint256 bonusXp = xpBonusKill;
        uint256 attackedLvl = Warrior.level(warriorToAttack);
        uint256 attackerLvl = Warrior.level(attackerId);
        if (attackedLvl > attackerLvl + levelKillBonus) {
            bonusXp += xpBonusKillHigherLevel;
        }

        Warrior.addXp(attackerId, bonusXp);
        Sestertius.distribute(sestertiusBonusKill, msg.sender);

        DailyQuest.updateQuestProgress(msg.sender, 1, 1);

        emit Kill(attackerId, warriorToAttack, _userInfos.kills);

        if (currentGame.totalWarriorsLeft <= gameStopsAt) {
            currentGame.winners = currentGame.warriorsIds;
            currentGame.endTime = block.timestamp;
            botId = botIdStart;
            emit GameEnded(
                gameId,
                currentGame.totalWarriorsLeft,
                currentGame.winners,
                block.timestamp
            );

            gameId++;
        }
    }

    function _handleBots() private {
        (, , Game storage currentGame, ) = _getContext(address(0));

        if (currentGame.totalWarriors < minWarriors) {
            uint256 difference = minWarriors - currentGame.totalWarriors;
            for (uint256 i = 0; i < difference; i++) {
                _spawnBot(botId);
                botId++;
            }
        }

        if (botId < botIdStart + _additionalBots) {
            uint256 difference = botIdStart + _additionalBots - botId;
            for (uint256 i = 0; i < difference; i++) {
                _spawnBot(botId);
                botId++;
            }
        }
    }

    function _spawnBot(uint256 id) private {
        Game storage currentGame = games[gameId];
        uint256 templateId = id % BotTemplate.templateId();
        bots[id] = Bot(templateId, BotTemplate.maxHp(templateId));
        currentGame.warriorsIds.push(id);
        currentGame.totalWarriors++;
        currentGame.totalWarriorsLeft++;
        warriorInfoOnGame[id][gameId].agility = BotTemplate.agility(templateId);

        emit BotCreated(id, templateId, BotTemplate.maxHp(templateId));
    }

    function _loseBotHP(
        uint256 idToAttack,
        uint256 damages
    ) private returns (uint256) {
        Bot storage bot = bots[idToAttack];
        if (damages >= bot.hp) {
            bot.hp = 0;
        } else {
            bot.hp -= damages;
        }

        return damages;
    }

    function _claimPrize(address user) private {
        (uint256 prize, uint256 sestertiusPrize) = _getPendingPrizes(user);
        if (prize == 0 && sestertiusPrize == 0) return; // fixed in v1.1.2
        userLastGameClaimed[user] = gameId;
        Token.transfer(user, prize);
        Sestertius.distribute(sestertiusPrize, user);

        uint256 randomNumber = _getRandom1to1000();
        uint256 cumulativeChance = 0;
        uint256 length = ArenaWeapons.MAX_ID();
        for (uint256 i = 0; i < length; i++) {
            cumulativeChance += ArenaWeapons.getDropChance(i);
            if (randomNumber < cumulativeChance) {
                ArenaWeapons.dropWeapon(user, i);
                return;
            }
        }
    }

    function _distributeWinBonus(uint256 warriorId) private {
        Warrior.addXp(warriorId, xpBonusWin);
        Leaderboard.addToLeaderboard(warriorId, 0, 1, 0);
    }

    function _getPendingPrizes(
        address user
    ) private view returns (uint256 token, uint256 sestertius) {
        uint256 prize = 0;
        uint256 sestertiusPrize = 0;
        uint256 start = userLastGameClaimed[user] == 0
            ? 1
            : userLastGameClaimed[user];
        uint256 length = gameId;
        for (uint256 i = start; i <= length; i++) {
            Game memory game = games[i];
            uint256[] memory winners = game.winners;
            if (
                _getWarriorIdIsInList(
                    userInfosOnGame[user][i].warriorRegistered,
                    winners
                )
            ) {
                prize += game.prizePool / winners.length;
                sestertiusPrize += sestertiusPizePool / winners.length;
            }
        }
        return (prize, sestertiusPrize);
    }

    function _getWarriorIdIsInList(
        uint256 warriorId,
        uint256[] memory list
    ) private pure returns (bool) {
        for (uint256 i = 0; i < list.length; i++) {
            if (list[i] == warriorId) {
                return true;
            }
        }
        return false;
    }

    function _damageCalculator(
        uint256 id,
        uint256 desiredToDamage
    ) private view returns (uint256 realDamage) {
        uint256 defense;
        Equipment memory gear;
        if (id < botIdStart) {
            defense = Warrior.defense(id);
            gear.token = Warrior.gear(id).token;
            gear.id = Warrior.gear(id).id;
        } else {
            uint256 tId = bots[id].templateId;
            defense = BotTemplate.defense(tId);
            gear.token = BotTemplate.gear(tId).token;
            gear.id = BotTemplate.gear(tId).id;
        }

        if (gear.token != address(0)) {
            defense += IGear(gear.token).getDefense(gear.id);
        }

        if (defense == 0) {
            return desiredToDamage;
        }

        uint256 _realDamage = desiredToDamage *
            ((100 * PRECISION) / (100 + (defense * _defenseMultiplier)));

        return _realDamage / PRECISION;
    }

    function _getRandomWarriorInList(
        uint256 salt
    ) private view returns (uint256, uint256) {
        uint256 random = Randomizer.getRandomNumber(salt);
        uint256 randomSalt = random % 100;
        uint256 randomIndex = random % games[gameId].warriorsIds.length;

        return (games[gameId].warriorsIds[randomIndex], randomSalt);
    }

    function _getRandom1to1000() private view returns (uint256) {
        uint256 random = Randomizer.getRandomNumber(gameId);
        return random % 1000;
    }

    function _findAndPickBotInList(
        uint256 salt
    ) private view returns (uint256) {
        (, , Game storage currentGame, ) = _getContext(address(0));

        uint256 length = currentGame.warriorsIds.length;
        uint256 count = 0;
        for (uint256 i = 0; i < length; ++i) {
            if (currentGame.warriorsIds[i] >= botIdStart) {
                unchecked {
                    count++;
                }
            }
        }
        if (count == 0) {
            return 0;
        }

        uint256[] memory listOfBots = new uint256[](count);
        uint256 index;
        for (uint256 i = 0; i < length; i++) {
            if (currentGame.warriorsIds[i] >= botIdStart) {
                listOfBots[index] = currentGame.warriorsIds[i];
                unchecked {
                    index++;
                }
            }
        }

        uint256 random = Randomizer.getRandomNumber(salt);
        uint256 randomIndex = random % count;

        return listOfBots[randomIndex];
    }

    function _safeGetBonus(
        address token,
        uint256 id
    ) internal view returns (uint256) {
        (bool success, bytes memory data) = token.staticcall(
            abi.encodeWithSelector(IWeapon.getBonusStat.selector, id)
        );
        if (success) {
            return abi.decode(data, (uint256));
        }
        return 0;
    }

    function _getContext(
        address player
    )
        internal
        view
        returns (
            UserInfos storage userInfos,
            WarriorInfos storage warriorInfo,
            Game storage currentGame,
            uint256 roundId
        )
    {
        userInfos = userInfosOnGame[player][gameId];
        warriorInfo = warriorInfoOnGame[userInfos.warriorRegistered][gameId];
        currentGame = games[gameId];
        roundId = getCurrentRound();
    }

    function _removeWarriorFromList(uint256 warriorId) private {
        Game storage currentGame = games[gameId];
        uint256 _length = currentGame.warriorsIds.length;
        for (uint256 i = 0; i < _length; i++) {
            if (currentGame.warriorsIds[i] == warriorId) {
                currentGame.warriorsIds[i] = currentGame.warriorsIds[
                    _length - 1
                ];
                currentGame.warriorsIds.pop();
                break;
            }
        }
    }

    function _refund(uint256 warriorId) private {
        uint256 registrationPrice = getRegistrationPrice(warriorId);

        unchecked {
            uint256 refund = registrationPrice -
                (registrationPrice * _toTreasury) /
                100;
            if (refund != 0) Token.transfer(msg.sender, refund);
        }
    }

    function _getContract(string memory name) internal view returns (address) {
        return Manager.getContract(name);
    }

    function _getGameContract(
        string memory name
    ) internal view returns (address) {
        return GameManager.getContract(name);
    }

    function onERC721Received(
        address,
        address,
        uint256,
        bytes calldata
    ) external pure returns (bytes4) {
        return IERC721Receiver.onERC721Received.selector;
    }

    /**
     * @dev emergency function to stop the game
     */
    function stopGame() external onlyRole("GAME_ADMIN") {
        Game storage currentGame = games[gameId];
        currentGame.endTime = block.timestamp;
        botId = botIdStart;

        emit GameEnded(
            gameId,
            currentGame.totalWarriorsLeft,
            currentGame.winners,
            block.timestamp
        );

        gameId++;
    }

    /**
     * @dev emergency function to extract warriors from the game
     */
    function extractWarriors() external onlyRole("MASTER_ADMIN") {
        uint256 length = games[gameId].warriorsIds.length;
        for (uint256 i = 0; i < length; i++) {
            uint256 warriorId = games[gameId].warriorsIds[i];
            Warrior.transferFrom(address(this), msg.sender, warriorId);
        }
    }

    /**
     * @dev emergency function to withdraw ERC20 tokens
     */
    function withdrawERC20(
        address token,
        uint256 amount
    ) external onlyRole("MASTER_ADMIN") {
        IERC20(token).transfer(msg.sender, amount);
    }

    /**
     * @dev emergency function to withdraw S tokens
     */
    function withdrawS(uint256 amount) external onlyRole("MASTER_ADMIN") {
        bool tmpSuccess;
        (tmpSuccess, ) = payable(msg.sender).call{value: amount, gas: 30000}(
            ""
        );
    }
}