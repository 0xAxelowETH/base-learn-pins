// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Arrays" exercise.
contract ArraysExercise {
    uint256[] public numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    address[] public senders;
    uint256[] public timestamps;

    uint256 private constant Y2K = 946702800; // 2000-01-01 00:00:00 UTC

    function getNumbers() external view returns (uint256[] memory) {
        return numbers;
    }

    function resetNumbers() public {
        numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    }

    function appendToNumbers(uint256[] calldata _toAppend) external {
        for (uint256 i = 0; i < _toAppend.length; i++) {
            numbers.push(_toAppend[i]);
        }
    }

    function saveTimestamp(uint256 _unixTimestamp) external {
        timestamps.push(_unixTimestamp);
        senders.push(msg.sender);
    }

    /// Timestamps after 2000-01-01 and who saved them, in the order they were saved.
    function afterY2K() external view returns (uint256[] memory, address[] memory) {
        uint256 count;
        for (uint256 i = 0; i < timestamps.length; i++) {
            if (timestamps[i] > Y2K) count++;
        }
        uint256[] memory ts = new uint256[](count);
        address[] memory who = new address[](count);
        uint256 j;
        for (uint256 i = 0; i < timestamps.length; i++) {
            if (timestamps[i] > Y2K) {
                ts[j] = timestamps[i];
                who[j] = senders[i];
                j++;
            }
        }
        return (ts, who);
    }

    function resetSenders() external {
        delete senders;
    }

    function resetTimestamps() external {
        delete timestamps;
    }
}
