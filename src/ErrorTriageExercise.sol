// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Error Triage" exercise (the starter code's bugs fixed).
contract ErrorTriageExercise {
    uint256[] arr;

    /// Absolute differences between each neighbouring pair: |a-b|, |b-c|, |c-d|.
    function diffWithNeighbor(uint256 _a, uint256 _b, uint256 _c, uint256 _d)
        public
        pure
        returns (uint256[] memory)
    {
        uint256[] memory results = new uint256[](3);
        results[0] = _absDiff(_a, _b);
        results[1] = _absDiff(_b, _c);
        results[2] = _absDiff(_c, _d);
        return results;
    }

    /// _base is always over 1000; _modifier is between -100 and 100.
    function applyModifier(uint256 _base, int256 _modifier) public pure returns (uint256) {
        if (_modifier < 0) return _base - uint256(-_modifier);
        return _base + uint256(_modifier);
    }

    /// Removes the last element and returns it.
    function popWithReturn() public returns (uint256) {
        uint256 value = arr[arr.length - 1];
        arr.pop();
        return value;
    }

    function addToArr(uint256 _num) public {
        arr.push(_num);
    }

    function getArr() public view returns (uint256[] memory) {
        return arr;
    }

    function resetArr() public {
        delete arr;
    }

    function _absDiff(uint256 x, uint256 y) private pure returns (uint256) {
        return x > y ? x - y : y - x;
    }
}
