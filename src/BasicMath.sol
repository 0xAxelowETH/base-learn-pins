// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Basic Contracts" exercise.
/// adder/subtractor return (0, true) on overflow/underflow instead of reverting.
contract BasicMath {
    function adder(uint256 _a, uint256 _b) external pure returns (uint256 sum, bool error) {
        unchecked {
            uint256 c = _a + _b;
            if (c < _a) return (0, true);
            return (c, false);
        }
    }

    function subtractor(uint256 _a, uint256 _b) external pure returns (uint256 difference, bool error) {
        if (_b > _a) return (0, true);
        return (_a - _b, false);
    }
}
