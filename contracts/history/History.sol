// SPDX-License-Identifier: MIT
// Author: Andreas Timm
// Repository: https://github.com/andreas-timm/chains-legacy-contract-history

pragma solidity ^0.8.25;

import {AccessControlExt} from "@andreas-timm/contract-access-control-ext/contracts/AccessControlExt.sol";
import {TailUint256} from "@andreas-timm/contract-tail/contracts/TailUint256.sol";
import {TailAddress} from "@andreas-timm/contract-tail/contracts/TailAddress.sol";
import {IHistory, IIndexer} from "./IHistory.sol";

// errors messages:
// a - access denied
contract History is IHistory, AccessControlExt {
    uint32 public constant version = 9;  // 0.0.9
    bytes32 private constant HISTORY_WRITER = keccak256("HISTORY_WRITER");
    //      namespace  events
    mapping(bytes32 => Event[]) private events;
    //      namespace          eventType  eventIndexes
    mapping(bytes32 => mapping(bytes32 => uint256[])) private typeEventIndexes;
    //      namespace          address    eventIndexes
    mapping(bytes32 => mapping(address => uint256[])) private addressEvents;
    //      namespace          eventType          index              address       eventIndexes
    mapping(bytes32 => mapping(bytes32 => mapping(uint256 => mapping(address => uint256[])))) private addressTypeEvents;
    //      namespace  indexers
    mapping(bytes32 => address[]) private indexers;
    //      namespace          type       indexers
    mapping(bytes32 => mapping(bytes32 => address[])) private typeIndexers;

    constructor() {
        _grantRole(0x00, DEFAULT_ADMIN_ROLE, msg.sender);
    }

    function add(bytes32 namespace, bytes32 eventType,
        address[] memory valueAddress, bool indexAddresses,
        uint256[] memory valueUint,
        bool[] memory valueBool,
        bytes32[] memory valueBytes,
        string[] memory valueString)
        public returns (bool, uint256 index)
    {
        require(hasRole(namespace, HISTORY_WRITER, msg.sender), "a");

        Event memory addEvent =
                        Event(block.timestamp, valueAddress, valueUint, valueBool, valueBytes, valueString);

        index = events[namespace].length;
        events[namespace].push(addEvent);
        typeEventIndexes[namespace][eventType].push(index);

        uint256 i;

        if (indexAddresses) {
            for (i = 0; i < valueAddress.length; i++) {
                addressEvents[namespace][valueAddress[i]].push(index);
                addressTypeEvents[namespace][eventType][i][valueAddress[i]].push(index);
            }
        }

        for (i = 0; i < indexers[namespace].length; i++) {
            IIndexer(indexers[namespace][i]).add(namespace, eventType, msg.sender, addEvent);
        }

        for (i = 0; i < typeIndexers[namespace][eventType].length; i++) {
            IIndexer(typeIndexers[namespace][eventType][i]).add(namespace, eventType, msg.sender, addEvent);
        }

        return (true, index);
    }

    function getEventByIndexes(bytes32 namespace, uint256[] memory eventIndexes)
        public view returns (Event[] memory)
    {
        Event[] memory result = new Event[](eventIndexes.length);
        for (uint256 i = 0; i < eventIndexes.length; i++) {
            result[i] = events[namespace][eventIndexes[i]];
        }
        return result;
    }

    function addIndexers(bytes32 namespace, address[] memory newIndexers, bool reset)
        public onlyRole(0x0, DEFAULT_ADMIN_ROLE)
    {
        if (reset) {
            delete indexers[namespace];
        }

        for (uint256 i = 0; i < newIndexers.length; i++) {
            indexers[namespace].push(newIndexers[i]);
        }
    }

    function lengthIndexers(bytes32 namespace) public view returns (uint256) {
        return indexers[namespace].length;
    }

    function tailIndexers(bytes32 namespace, uint256 offset, uint256 limit)
        public view returns (address[] memory)
    {
        return TailAddress.get(indexers[namespace], offset, limit);
    }

    function addTypeIndexers(bytes32 namespace, bytes32 eventType, address[] memory newIndexers, bool reset)
        public onlyRole(0x0, DEFAULT_ADMIN_ROLE)
    {
        if (reset) {
            delete typeIndexers[namespace][eventType];
        }

        for (uint256 i = 0; i < newIndexers.length; i++) {
            typeIndexers[namespace][eventType].push(newIndexers[i]);
        }
    }

    function lengthTypeIndexers(bytes32 namespace, bytes32 eventType) public view returns (uint256) {
        return typeIndexers[namespace][eventType].length;
    }

    function tailTypeIndexers(bytes32 namespace, bytes32 eventType, uint256 offset, uint256 limit)
        public view returns (address[] memory)
    {
        return TailAddress.get(typeIndexers[namespace][eventType], offset, limit);
    }

    function count(bytes32 namespace, bytes32 eventType) public view returns (uint256) {
        return typeEventIndexes[namespace][eventType].length;
    }

    function tail(bytes32 namespace, bytes32 eventType, uint256 offset, uint256 limit)
        public view returns (Event[] memory)
    {
        return getEventByIndexes(
            namespace,
            TailUint256.get(typeEventIndexes[namespace][eventType], offset, limit)
        );
    }

    function lengthAddress(bytes32 namespace, address eventAddress) public view returns (uint256) {
        return addressEvents[namespace][eventAddress].length;
    }

    function tailAddress(bytes32 namespace, address eventAddress, uint256 offset, uint256 limit)
        public view returns (Event[] memory)
    {
        return getEventByIndexes(
            namespace,
            TailUint256.get(addressEvents[namespace][eventAddress], offset, limit)
        );
    }

    function lengthAddressType(bytes32 namespace, bytes32 eventType, uint256 index, address indexAddress)
        public view returns (uint256)
    {
        return addressTypeEvents[namespace][eventType][index][indexAddress].length;
    }

    function tailAddressType(bytes32 namespace, bytes32 eventType, uint256 index, address indexAddress,
        uint256 offset, uint256 limit) public view returns (Event[] memory)
    {
        return getEventByIndexes(
            namespace,
            TailUint256.get(addressTypeEvents[namespace][eventType][index][indexAddress], offset, limit)
        );
    }
}

