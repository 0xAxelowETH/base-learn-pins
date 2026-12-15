// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Storage" exercise.
/// shares (uint16) and salary (uint24) share slot 0, idNumber is slot 1, name is slot 2, so slot 3 stays empty.
contract EmployeeStorage {
    error TooManyShares(uint16 newTotal);

    uint16 private shares;
    uint24 private salary;
    uint256 public idNumber;
    string public name;

    constructor() {
        shares = 1000;
        name = "Pat";
        salary = 50000;
        idNumber = 112358132134;
    }

    function viewSalary() external view returns (uint24) {
        return salary;
    }

    function viewShares() external view returns (uint16) {
        return shares;
    }

    function grantShares(uint16 _newShares) external {
        if (_newShares > 5000) revert("Too many shares");
        uint256 total = uint256(shares) + _newShares;
        if (total > 5000) revert TooManyShares(uint16(total));
        shares = uint16(total);
    }

    /// Reads a raw storage slot (used by the tester to check packing).
    function checkForPacking(uint256 _slot) external view returns (uint256 r) {
        assembly {
            r := sload(_slot)
        }
    }

    /// Puts shares back to 1000 so the tester can run again.
    function debugResetShares() external {
        shares = 1000;
    }
}
