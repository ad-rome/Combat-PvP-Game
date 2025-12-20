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

import "@openzeppelin/contracts/access/AccessControl.sol";

contract GameManager is AccessControl {
    bytes32 public constant MASTER_ADMIN = keccak256("MASTER_ADMIN");
    bytes32 public constant GAME_ADMIN = keccak256("GAME_ADMIN");

    mapping(bytes32 => address) private contracts;

    constructor(address initialAdmin) {
        _grantRole(DEFAULT_ADMIN_ROLE, initialAdmin);
        _grantRole(MASTER_ADMIN, initialAdmin);
        _grantRole(GAME_ADMIN, initialAdmin);
    }

    function setContract(
        string calldata name,
        address contractAddress
    ) external onlyRole(MASTER_ADMIN) {
        bytes32 id = _getId(name);
        contracts[id] = contractAddress;
    }

    function getContract(string calldata name) external view returns (address) {
        return contracts[_getId(name)];
    }

    function hasRoleByName(
        string calldata roleName,
        address account
    ) external view returns (bool) {
        return hasRole(_getId(roleName), account);
    }

    function grantRoleByName(
        string calldata roleName,
        address account
    ) external onlyRole(MASTER_ADMIN) {
        _grantRole(_getId(roleName), account);
    }

    function grantRoleByNameBatch(
        string calldata roleName,
        address[] memory accounts
    ) external onlyRole(MASTER_ADMIN) {
        for (uint256 i = 0; i < accounts.length; i++) {
            _grantRole(_getId(roleName), accounts[i]);
        }
    }

    function revokeRoleByName(
        string calldata roleName,
        address account
    ) external onlyRole(MASTER_ADMIN) {
        _revokeRole(_getId(roleName), account);
    }

    function _getId(string memory s) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(s));
    }
}
