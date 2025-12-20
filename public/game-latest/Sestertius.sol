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

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "../interfaces/IPointsAccumulator.sol";
import "./interfaces/IGameManager.sol";
import "../interfaces/IManager.sol";

contract Sestertius is ERC20Burnable, ReentrancyGuard {
    IManager private Manager;
    IGameManager private GameManager;
    IPointsAccumulator private PointsAccumulator;

    bool public freeTransfers;

    uint256 public pointsRatio = 50;

    constructor(
        address manager,
        address gameManager
    ) ERC20("Sestertius", "SES") {
        Manager = IManager(manager);
        GameManager = IGameManager(gameManager);
    }

    modifier onlyRole(string memory roleName) {
        require(_hasRoleByName(roleName, msg.sender), "Sestertius: no role");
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

    function setPointsRatio(uint256 _ratio) external onlyRole("MASTER_ADMIN") {
        pointsRatio = _ratio;
    }

    function update() external onlyRole("MASTER_ADMIN") {
        PointsAccumulator = IPointsAccumulator(
            Manager.getContract("PointsAccumulator")
        );
    }

    function convertPoints() external nonReentrant {
        uint256 userPoints = PointsAccumulator.getPointsForUser(msg.sender);
        require(userPoints > 0, "Sestertius: no points");

        PointsAccumulator.removePoints(msg.sender, userPoints);
        uint256 sestertiusAmount = userPoints / pointsRatio;
        _mint(msg.sender, sestertiusAmount);
    }

    function distribute(uint256 amount, address to) external {
        require(
            _hasRoleByName("SES_DISTRIBUTOR", msg.sender),
            "Sestertius: not authorized"
        );
        _mint(to, amount);
    }

    function _update(
        address from,
        address to,
        uint256 value
    ) internal override(ERC20) {
        require(
            freeTransfers ||
                _hasRoleByName("SES_TRADER", from) ||
                _hasRoleByName("SES_TRADER", to),
            "Sestertius: transfers are disabled"
        );
        super._update(from, to, value);
    }

    function _hasRoleByName(
        string memory roleName,
        address account
    ) internal view returns (bool) {
        return GameManager.hasRoleByName(roleName, account);
    }
}
