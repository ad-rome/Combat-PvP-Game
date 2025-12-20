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

import "@openzeppelin/contracts/token/ERC1155/IERC1155.sol";

interface IBaker is IERC1155 {
    struct Recipe {
        bool active;
        uint256 wheatPrice;
        uint256 sesPrice;
        uint256 nativePrice;
        uint256 weight;
        uint256 healingPower;
    }

    function recipes(uint256 id) external view returns (Recipe memory);
    function burn(address account, uint256 id, uint256 value) external;
}