// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Control Structures" exercise.
contract ControlStructures {
    error AfterHours(uint256 time);

    /// "Fizz" for multiples of 3, "Buzz" for multiples of 5, "FizzBuzz" for both, otherwise "Splat".
    function fizzBuzz(uint256 _number) external pure returns (string memory) {
        if (_number % 15 == 0) return "FizzBuzz";
        if (_number % 3 == 0) return "Fizz";
        if (_number % 5 == 0) return "Buzz";
        return "Splat";
    }

    /// _time is a 24-hour clock value such as 1430.
    /// >= 2400 panics; before 0800 or after 2200 reverts AfterHours; 1200-1259 reverts "At lunch!".
    function doNotDisturb(uint256 _time) external pure returns (string memory) {
        assert(_time < 2400);
        if (_time > 2200 || _time < 800) revert AfterHours(_time);
        if (_time >= 1200 && _time <= 1259) revert("At lunch!");
        if (_time < 1200) return "Morning!";
        if (_time < 1800) return "Afternoon!";
        return "Evening!";
    }
}
