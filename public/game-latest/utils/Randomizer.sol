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

/**
 * @dev Randomness Notice
 *
 * This contract uses a deterministic and partially predictable source of
 * randomness derived from on-chain data.
 *
 * The use of this technique is intentionally tolerated for the features
 * relying on this randomization, as it does not affect any critical or
 * economically sensitive component of the game.
 *
 * Outcomes produced by this randomness have no impact on core progression,
 * irreversible state changes, or valuable assets, and are limited to
 * non-vital, gameplay-oriented mechanics.
 *
 * This design choice favors simplicity, gas efficiency, and transparency,
 * while avoiding the complexity and cost of external randomness oracles.
 */
contract Randomizer {
    function getRandomNumber(uint256 salt) public view returns (uint256) {
        return
            uint256(
                keccak256(
                    abi.encodePacked(
                        block.timestamp,
                        salt,
                        block.prevrandao,
                        address(this)
                    )
                )
            );
    }
}