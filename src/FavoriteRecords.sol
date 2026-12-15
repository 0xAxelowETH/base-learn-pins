// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Mappings" exercise.
contract FavoriteRecords {
    error NotApproved(string albumName);

    mapping(string => bool) public approvedRecords;
    mapping(address => mapping(string => bool)) public userFavorites;

    string[] private approvedList;
    mapping(address => string[]) private favoritesList;

    constructor() {
        string[9] memory albums = [
            "Thriller",
            "Back in Black",
            "The Bodyguard",
            "The Dark Side of the Moon",
            "Their Greatest Hits (1971-1975)",
            "Hotel California",
            "Come On Over",
            "Rumours",
            "Saturday Night Fever"
        ];
        for (uint256 i = 0; i < albums.length; i++) {
            approvedRecords[albums[i]] = true;
            approvedList.push(albums[i]);
        }
    }

    function getApprovedRecords() external view returns (string[] memory) {
        return approvedList;
    }

    function addRecord(string memory _albumName) external {
        if (!approvedRecords[_albumName]) revert NotApproved(_albumName);
        if (userFavorites[msg.sender][_albumName]) return;
        userFavorites[msg.sender][_albumName] = true;
        favoritesList[msg.sender].push(_albumName);
    }

    function getUserFavorites(address _address) external view returns (string[] memory) {
        return favoritesList[_address];
    }

    function resetUserFavorites() external {
        string[] storage list = favoritesList[msg.sender];
        for (uint256 i = 0; i < list.length; i++) {
            userFavorites[msg.sender][list[i]] = false;
        }
        delete favoritesList[msg.sender];
    }
}
