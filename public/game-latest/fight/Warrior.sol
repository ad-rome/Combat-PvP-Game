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

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC1155/IERC1155Receiver.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "../interfaces/IWeapon.sol";
import "../interfaces/IGear.sol";
import "../interfaces/IBaker.sol";
import "../interfaces/ISestertius.sol";
import "../interfaces/IGameManager.sol";
import "../../interfaces/IManager.sol";

contract Warrior is ERC721Enumerable, ReentrancyGuard {
    IManager private Manager;
    IGameManager private GameManager;
    IERC20 public Token;
    ISestertius public Sestertius;
    IBaker public Baker;
    address private Treasury;

    string public customBaseURI;

    bool public freeze = true;
    bool public freeTransfers = true;

    uint256 public tokenId = 1;

    uint256 public enrollementFee = 50 ether;
    uint256 private _healFactor = 3;
    uint256 public costPerHPInSES = 0.3 ether;

    uint256 public BASE_XP = 100;
    uint256 private _increaseFactor = 13; // 1.3

    uint256 public BASE_MAX_HP = 100;
    uint256 private _hpBaseUpgrade = 100; // 10

    uint256 public BASE_STRENGTH = 22;
    uint256 private _strengthBaseUpgrade = 40; // 4

    uint256 public BASE_DEFENSE = 14;
    uint256 private _defenseBaseUpgrade = 40; // 4

    uint256 private UPGRADE_PRECISION = 10;

    uint256 public BASE_STAMINA = 120;
    uint256 public timeForOneStamina = 1 minutes;

    uint256 public MAX_LVL = 10;
    uint256 private _pointsPerLevel = 2;

    struct WarriorProgress {
        uint256 xp;
        uint256 xpToNextLevel;
        uint256 level;
        uint256 pointsToUse;
    }

    struct Upgrades {
        uint256 hp;
        uint256 strength;
        uint256 defense;
    }

    struct Equipment {
        address token;
        uint256 id;
    }

    struct Stamina {
        uint256 maxStamina;
        uint256 currentStamina;
        uint256 timestamp;
    }

    struct WarriorStats {
        string name;
        WarriorProgress progress;
        uint256 maxHp;
        uint256 hp;
        uint256 strength;
        uint256 defense;
        Upgrades upgrades;
        Equipment weapon;
        Equipment gear;
        Stamina stamina;
    }

    mapping(uint256 => WarriorStats) public warriors;
    mapping(address => uint256) public xpToAllocate;

    uint256 private PRECISION = 1e18;

    constructor(address manager, address gameManager) ERC721("Warrior", "WRM") {
        Manager = IManager(manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyOwnerOf(uint256 id) {
        require(ownerOf(id) == msg.sender, "Warrior: not the owner of this id");
        _;
    }

    modifier onlyRole(string memory roleName) {
        require(_hasRoleByName(roleName, msg.sender), "Warrior: no role");
        _;
    }

    modifier hasPoints(uint256 id) {
        require(
            warriors[id].progress.pointsToUse > 0,
            "Warrior: no upgrade available"
        );
        _;
    }

    function setBaseURI(string memory newBaseURI) external onlyRole("MASTER_ADMIN") {
        customBaseURI = newBaseURI;
    }

    function _baseURI() internal view override returns (string memory) {
        return customBaseURI;
    }

    function setManager(address manager) external onlyRole("MASTER_ADMIN") {
        Manager = IManager(manager);
    }

    function setGameManager(
        address gameManager
    ) external onlyRole("MASTER_ADMIN") {
        GameManager = IGameManager(gameManager);
    }

    function setFreeze(bool _freeze) external onlyRole("MASTER_ADMIN") {
        freeze = _freeze;
    }

    function setFreeTransfers(
        bool _freeTransfers
    ) external onlyRole("MASTER_ADMIN") {
        freeTransfers = _freeTransfers;
    }

    function setEnrollmentFee(uint256 _fee) external onlyRole("MASTER_ADMIN") {
        enrollementFee = _fee;
    }

    function setHealFactor(uint256 _factor) external onlyRole("GAME_ADMIN") {
        _healFactor = _factor;
    }

    function setCostPerHPInSES(uint256 _cost) external onlyRole("GAME_ADMIN") {
        costPerHPInSES = _cost;
    }

    function setBaseStrength(
        uint256 _strength
    ) external onlyRole("GAME_ADMIN") {
        BASE_STRENGTH = _strength;
    }

    function setBaseDefense(uint256 _defense) external onlyRole("GAME_ADMIN") {
        BASE_DEFENSE = _defense;
    }

    function setBaseStamina(uint256 _stamina) external onlyRole("GAME_ADMIN") {
        BASE_STAMINA = _stamina;
    }

    function setIncreaseFactor(
        uint256 __increaseFactor
    ) external onlyRole("GAME_ADMIN") {
        _increaseFactor = __increaseFactor;
    }

    function setUpgradePrecision(
        uint256 __upgradePrecision
    ) external onlyRole("GAME_ADMIN") {
        UPGRADE_PRECISION = __upgradePrecision;
    }

    function setHpBaseUpgrade(
        uint256 __hpBaseUpgrade
    ) external onlyRole("GAME_ADMIN") {
        _hpBaseUpgrade = __hpBaseUpgrade;
    }

    function setStrengthBaseUpgrade(
        uint256 __strengthBaseUpgrade
    ) external onlyRole("GAME_ADMIN") {
        _strengthBaseUpgrade = __strengthBaseUpgrade;
    }

    function setDefenseBaseUpgrade(
        uint256 __defenseBaseUpgrade
    ) external onlyRole("GAME_ADMIN") {
        _defenseBaseUpgrade = __defenseBaseUpgrade;
    }

    function setTimeForOneStamina(
        uint256 __timeForOneStamina
    ) external onlyRole("GAME_ADMIN") {
        timeForOneStamina = __timeForOneStamina;
    }

    function setMaxLvl(uint256 __maxLvl) external onlyRole("GAME_ADMIN") {
        MAX_LVL = __maxLvl;
    }

    function setPointsPerLevel(
        uint256 __pointsPerLevel
    ) external onlyRole("GAME_ADMIN") {
        _pointsPerLevel = __pointsPerLevel;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        Token = IERC20(_getContract("Token"));
        Treasury = _getContract("Treasury");

        // Game
        Sestertius = ISestertius(_getGameContract("Sestertius"));
        Baker = IBaker(_getGameContract("Baker"));
    }

    function mintWarrior(string memory name) external payable nonReentrant {
        require(!freeze, "Warrior: mint frozen");
        uint256 price = enrollementFee;
        require(msg.value == price, "Warrior: wrong amount of S");
        bool tmpSuccess;
        (tmpSuccess, ) = payable(Treasury).call{value: price, gas: 30000}("");
        require(tmpSuccess, "Warrior: transfer failed");

        _mint(msg.sender, tokenId);
        warriors[tokenId] = WarriorStats(
            name,
            WarriorProgress(0, BASE_XP, 1, 0),
            BASE_MAX_HP,
            BASE_MAX_HP,
            BASE_STRENGTH,
            BASE_DEFENSE,
            Upgrades(0, 0, 0),
            Equipment(address(0), 0),
            Equipment(address(0), 0),
            Stamina(BASE_STAMINA, BASE_STAMINA, block.timestamp)
        );
        tokenId++;
    }

    function attachWeapon(
        address token,
        uint256 weaponId,
        uint256 warriorId
    ) external onlyOwnerOf(warriorId) nonReentrant {
        require(_hasRoleByName("WEAPON", token), "Warrior: not a weapon");
        require(
            warriors[warriorId].weapon.token == address(0),
            "Warrior: already a weapon attached"
        );
        IWeapon weapon = IWeapon(token);
        require(
            warriors[warriorId].progress.level >=
                weapon.getLevelRequired(weaponId),
            "Warrior: your warrior is not strong enough"
        );

        weapon.safeTransferFrom(msg.sender, address(this), weaponId, 1, "");
        warriors[warriorId].weapon = Equipment(token, weaponId);
    }

    function detachWeapon(
        uint256 warriorId
    ) external onlyOwnerOf(warriorId) nonReentrant {
        Equipment storage _weapon = warriors[warriorId].weapon;
        address token = _weapon.token;
        uint256 weaponId = _weapon.id;
        require(token != address(0), "Warrior: no weapon attached");

        warriors[warriorId].weapon = Equipment(address(0), 0);
        IWeapon(token).safeTransferFrom(
            address(this),
            msg.sender,
            weaponId,
            1,
            ""
        );
    }

    function attachGear(
        address token,
        uint256 gearId,
        uint256 warriorId
    ) external onlyOwnerOf(warriorId) nonReentrant {
        require(_hasRoleByName("GEAR", token), "Warrior: not a gear");
        require(
            warriors[warriorId].gear.token == address(0),
            "Warrior: already a gear attached"
        );
        IGear gear = IGear(token);
        require(
            warriors[warriorId].progress.level >= gear.getLevelRequired(gearId),
            "Warrior: your warrior is not strong enough"
        );

        gear.safeTransferFrom(msg.sender, address(this), gearId, 1, "");
        warriors[warriorId].gear = Equipment(token, gearId);
    }

    function detachGear(
        uint256 warriorId
    ) external onlyOwnerOf(warriorId) nonReentrant {
        Equipment storage _gear = warriors[warriorId].gear;
        address token = _gear.token;
        uint256 gearId = _gear.id;
        require(token != address(0), "Warrior: no gear attached");

        warriors[warriorId].gear = Equipment(address(0), 0);
        IGear(token).safeTransferFrom(address(this), msg.sender, gearId, 1, "");
    }

    function heal(
        uint256 id,
        uint256 amountToHeal,
        bool inSES
    ) external payable nonReentrant onlyOwnerOf(id) {
        (
            uint256 costInS,
            uint256 costInSES,
            uint256 actualToHeal
        ) = _healingCalculator(id, amountToHeal);

        uint256 cost;

        if (inSES) {
            cost = costInSES;
            Sestertius.burnFrom(msg.sender, costInSES);
        } else {
            cost = costInS;
            require(msg.value == cost, "Warrior: wrong amount of S");
            bool tmpSuccess;
            (tmpSuccess, ) = payable(Treasury).call{value: cost, gas: 30000}(
                ""
            );
            require(tmpSuccess, "Warrior: transfer failed");
        }

        warriors[id].hp += actualToHeal;
    }

    function upgradeHp(
        uint256 id
    ) external nonReentrant onlyOwnerOf(id) hasPoints(id) {
        WarriorStats storage warrior = warriors[id];
        warrior.progress.pointsToUse--;
        warrior.upgrades.hp++;
        warrior.maxHp += _hpBaseUpgrade / UPGRADE_PRECISION;
        warrior.hp = warrior.maxHp;
    }

    function upgradeStrength(
        uint256 id
    ) external nonReentrant onlyOwnerOf(id) hasPoints(id) {
        WarriorStats storage warrior = warriors[id];
        warrior.progress.pointsToUse--;
        warrior.upgrades.strength++;
        warrior.strength += _strengthBaseUpgrade / UPGRADE_PRECISION;
    }

    function upgradeDefense(
        uint256 id
    ) external nonReentrant onlyOwnerOf(id) hasPoints(id) {
        WarriorStats storage warrior = warriors[id];
        warrior.progress.pointsToUse--;
        warrior.upgrades.defense++;
        warrior.defense += _defenseBaseUpgrade / UPGRADE_PRECISION;
    }

    function loseHP(
        uint256 idToAttack,
        uint256 damages
    ) external onlyRole("ARENA") returns (uint256) {
        WarriorStats storage warriortoAttack = warriors[idToAttack];
        if (damages >= warriortoAttack.hp) {
            warriortoAttack.hp = 0;
        } else {
            warriortoAttack.hp -= damages;
        }

        return damages;
    }

    function useStamina(
        uint256 id,
        uint256 stamina
    ) external onlyRole("XP_DISTRIBUTOR") {
        WarriorStats storage warrior = warriors[id];
        Stamina storage _stamina = warrior.stamina;

        uint256 realStamina = getActualStamina(id);
        require(realStamina >= stamina, "Warrior: not enough stamina");

        _stamina.currentStamina = realStamina;
        _stamina.currentStamina -= stamina;
        _stamina.timestamp = block.timestamp;
    }

    function addXp(uint256 id, uint256 amount) external {
        require(
            GameManager.hasRoleByName("XP_DISTRIBUTOR", msg.sender) ||
                xpToAllocate[msg.sender] > 0,
            "Warrior: not an xp distributor"
        );
        WarriorStats storage warrior = warriors[id];
        if (warrior.progress.level == MAX_LVL) {
            return;
        }

        if (xpToAllocate[msg.sender] > 0) {
            amount = xpToAllocate[msg.sender];
            xpToAllocate[msg.sender] = 0;
        }

        if (warrior.progress.xp + amount >= warrior.progress.xpToNextLevel) {
            do {
                warrior.progress.level++;
                uint256 rest = warrior.progress.xp +
                    amount -
                    warrior.progress.xpToNextLevel;
                warrior.progress.xpToNextLevel = getXPToNextLevel(id);
                warrior.progress.xp = rest;
                warrior.progress.pointsToUse += _pointsPerLevel;
            } while (
                warrior.progress.xp >= warrior.progress.xpToNextLevel &&
                    warrior.progress.level < MAX_LVL
            );
        } else {
            warrior.progress.xp += amount;
        }
    }

    function addXpToAllocate(
        address player,
        uint256 amount
    ) external onlyRole("XP_DISTRIBUTOR") {
        xpToAllocate[player] += amount;
    }

    function alternativeHeal(
        uint256 id,
        uint256 amountToHeal
    ) external onlyRole("HEALER") {
        (, , uint256 actualToHeal) = _healingCalculator(id, amountToHeal);

        warriors[id].hp += actualToHeal;
    }

    function useBread(
        uint256 warriorId,
        uint256 breadId
    ) external onlyOwnerOf(warriorId) {
        WarriorStats storage warrior = warriors[warriorId];

        Baker.burn(msg.sender, breadId, 1);
        (, , uint256 toHeal) = _healingCalculator(
            warriorId,
            Baker.recipes(breadId).healingPower
        );
        warrior.hp += toHeal;
    }

    function burn(uint256 _tokenId) public {
        _update(address(0), _tokenId, msg.sender);
    }

    function _healingCalculator(
        uint256 id,
        uint256 desiredToHeal
    )
        private
        view
        returns (uint256 costInS, uint256 costInSES, uint256 actualToHeal)
    {
        WarriorStats memory warrior = warriors[id];
        uint256 hp = warrior.hp;
        uint256 maxToHeal = warrior.maxHp - hp;
        uint256 costPerHPInS = (enrollementFee / warrior.maxHp) / _healFactor;
        uint256 _costPerHPInSES = costPerHPInSES;

        if (desiredToHeal >= maxToHeal) {
            return (
                maxToHeal * costPerHPInS,
                maxToHeal * _costPerHPInSES,
                maxToHeal
            );
        } else {
            return (
                desiredToHeal * costPerHPInS,
                desiredToHeal * costPerHPInSES,
                desiredToHeal
            );
        }
    }

    function getActualStamina(uint256 id) public view returns (uint256) {
        WarriorStats memory warrior = warriors[id];
        Stamina memory _stamina = warrior.stamina;
        uint256 timeElapsed = block.timestamp - _stamina.timestamp;
        uint256 regen = timeElapsed / timeForOneStamina;
        uint256 realStamina = _stamina.currentStamina + regen >
            _stamina.maxStamina
            ? _stamina.maxStamina
            : _stamina.currentStamina + regen;

        return realStamina;
    }

    function getHealingCost(
        uint256 id,
        uint256 amountToHeal
    ) external view returns (uint256 inS, uint256 inSES) {
        (uint256 costInS, uint256 costInSES, ) = _healingCalculator(
            id,
            amountToHeal
        );
        return (costInS, costInSES);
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
            uint256 _defense
        )
    {
        WarriorStats memory warrior = warriors[id];
        return (warrior.maxHp, warrior.hp, warrior.strength, warrior.defense);
    }

    function getXpDatas(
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
        return (
            warriors[id].progress.xp,
            warriors[id].progress.xpToNextLevel,
            warriors[id].progress.level,
            warriors[id].progress.pointsToUse
        );
    }

    function getWeapon(
        uint256 id
    ) external view returns (Equipment memory weapon) {
        return warriors[id].weapon;
    }

    function getGear(uint256 id) external view returns (Equipment memory gear) {
        return warriors[id].gear;
    }

    function getXPToNextLevel(uint256 id) public view returns (uint256) {
        return
            BASE_XP * (warriors[id].progress.level ** (_increaseFactor / 10));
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

    function transferFrom(
        address from,
        address to,
        uint256 _tokenId
    ) public override(ERC721, IERC721) {
        require(
            freeTransfers ||
                _hasRoleByName("WARRIOR_TRADER", from) ||
                _hasRoleByName("WARRIOR_TRADER", to),
            "Warrior: transfers are disabled"
        );
        super.transferFrom(from, to, _tokenId);
    }

    function onERC1155Received(
        address,
        address,
        uint256,
        uint256,
        bytes calldata
    ) external pure returns (bytes4) {
        return IERC1155Receiver.onERC1155Received.selector;
    }

    receive() external payable {}
}
