// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Structs" exercise.
contract GarageManager {
    error BadCarIndex(uint256 index);

    struct Car {
        string make;
        string model;
        string color;
        uint256 numberOfDoors;
    }

    mapping(address => Car[]) public garage;

    function addCar(string calldata _make, string calldata _model, string calldata _color, uint256 _numberOfDoors)
        external
    {
        garage[msg.sender].push(Car(_make, _model, _color, _numberOfDoors));
    }

    function getMyCars() external view returns (Car[] memory) {
        return garage[msg.sender];
    }

    function getUserCars(address _user) external view returns (Car[] memory) {
        return garage[_user];
    }

    function updateCar(
        uint256 _index,
        string calldata _make,
        string calldata _model,
        string calldata _color,
        uint256 _numberOfDoors
    ) external {
        if (_index >= garage[msg.sender].length) revert BadCarIndex(_index);
        garage[msg.sender][_index] = Car(_make, _model, _color, _numberOfDoors);
    }

    function resetMyGarage() external {
        delete garage[msg.sender];
    }
}
