// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./SillyStringUtils.sol";

/// Base Learn "Imports" exercise.
contract ImportsExercise {
    using SillyStringUtils for string;

    SillyStringUtils.Haiku public haiku;

    function saveHaiku(string memory _line1, string memory _line2, string memory _line3) external {
        haiku = SillyStringUtils.Haiku(_line1, _line2, _line3);
    }

    function getHaiku() external view returns (SillyStringUtils.Haiku memory) {
        return haiku;
    }

    /// The saved haiku with a shrug on the last line; the saved copy is unchanged.
    function shruggieHaiku() external view returns (SillyStringUtils.Haiku memory) {
        SillyStringUtils.Haiku memory h = haiku;
        h.line3 = h.line3.shruggie();
        return h;
    }
}
