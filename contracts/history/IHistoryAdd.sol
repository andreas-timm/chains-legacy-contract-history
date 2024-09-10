// SPDX-License-Identifier: MIT
// Author: Andreas Timm
// Repository: https://github.com/andreas-timm/chains-legacy-contract-history

pragma solidity ^0.8.21;

interface IHistoryAdd {
    function add(bytes32 namespace, bytes32 eventType, address[] memory valueAddress, bool indexAddresses,
                 uint256[] memory valueUint, bool[] memory valueBool, bytes32[] memory valueBytes,
                 string[] memory valueString) external returns (bool, uint256 index);
}
