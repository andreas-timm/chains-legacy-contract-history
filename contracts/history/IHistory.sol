// SPDX-License-Identifier: MIT
// Author: Andreas Timm
// Repository: https://github.com/andreas-timm/chains-legacy-contract-history

pragma solidity ^0.8.21;

import {IHistoryAdd} from "./IHistoryAdd.sol";

// A - address
// U - uint256
// L - bool
// S - string
// B - bytes32
interface IHistory {
    struct Event {
        uint256 timestamp;
        address[] valueAddress;
        uint256[] valueUint;
        bool[] valueBool;
        bytes32[] valueBytes;
        string[] valueString;
    }

    function add(bytes32 namespace, bytes32 eventType, address[] memory valueAddress, bool indexAddresses,
        uint256[] memory valueUint, bool[] memory valueBool, bytes32[] memory valueBytes,
        string[] memory valueString) external returns (bool, uint256 index);
    function getEventByIndexes(bytes32 namespace, uint256[] memory eventIndexes)
        external view returns (Event[] memory);
    function addIndexers(bytes32 namespace, address[] memory newIndexers, bool reset) external;
    function lengthIndexers(bytes32 namespace) external view returns (uint256);
    function tailIndexers(bytes32 namespace, uint256 offset, uint256 limit)
        external view returns (address[] memory);
    function addTypeIndexers(bytes32 namespace, bytes32 eventType, address[] memory newIndexers, bool reset)
        external;
    function lengthTypeIndexers(bytes32 namespace, bytes32 eventType) external view returns (uint256);
    function tailTypeIndexers(bytes32 namespace, bytes32 eventType, uint256 offset, uint256 limit)
        external view returns (address[] memory);
    function count(bytes32 namespace, bytes32 eventType) external view returns (uint256);
    function tail(bytes32 namespace, bytes32 eventType, uint256 offset, uint256 limit)
        external view returns (Event[] memory);
    function lengthAddress(bytes32 namespace, address eventAddress) external view returns (uint256);
    function tailAddress(bytes32 namespace, address eventAddress, uint256 offset, uint256 limit)
        external view returns (Event[] memory);
    function lengthAddressType(bytes32 namespace, bytes32 eventType, uint256 index, address eventAddress)
        external view returns (uint256);
    function tailAddressType(bytes32 namespace, bytes32 eventType, uint256 index, address eventAddress,
                             uint256 offset, uint256 limit) external view returns (Event[] memory);
}

interface IIndexer {
    function add(
        bytes32 namespace,
        bytes32 eventType,
        address writer,
        IHistory.Event memory addEvent
    ) external;
}
