// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Inheritance" exercise.

abstract contract Employee {
    uint256 public idNumber;
    uint256 public managerId;

    constructor(uint256 _idNumber, uint256 _managerId) {
        idNumber = _idNumber;
        managerId = _managerId;
    }

    function getAnnualCost() public view virtual returns (uint256);
}

contract Salaried is Employee {
    uint256 public annualSalary;

    constructor(uint256 _idNumber, uint256 _managerId, uint256 _annualSalary) Employee(_idNumber, _managerId) {
        annualSalary = _annualSalary;
    }

    function getAnnualCost() public view override returns (uint256) {
        return annualSalary;
    }
}

contract Hourly is Employee {
    uint256 public hourlyRate;

    constructor(uint256 _idNumber, uint256 _managerId, uint256 _hourlyRate) Employee(_idNumber, _managerId) {
        hourlyRate = _hourlyRate;
    }

    function getAnnualCost() public view override returns (uint256) {
        return hourlyRate * 2080;
    }
}

contract Manager {
    uint256[] public employeeIds;

    function addReport(uint256 _reportId) external {
        employeeIds.push(_reportId);
    }

    function resetReports() external {
        delete employeeIds;
    }
}

contract SalesPerson is Hourly {
    constructor(uint256 _idNumber, uint256 _managerId, uint256 _hourlyRate)
        Hourly(_idNumber, _managerId, _hourlyRate)
    {}
}

contract EngineeringManager is Salaried, Manager {
    constructor(uint256 _idNumber, uint256 _managerId, uint256 _annualSalary)
        Salaried(_idNumber, _managerId, _annualSalary)
    {}
}

/// The contract that is submitted: it creates the two employees the tester checks.
contract InheritanceSubmission {
    address public salesPerson;
    address public engineeringManager;

    constructor() {
        salesPerson = address(new SalesPerson(55555, 12345, 20));
        engineeringManager = address(new EngineeringManager(54321, 11111, 200_000));
    }
}
