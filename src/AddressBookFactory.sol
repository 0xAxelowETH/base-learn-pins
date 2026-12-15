// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "New Keyword" exercise. The tester expects OpenZeppelin v4's Ownable revert string,
/// so a small Ownable with that message is included here instead of the OpenZeppelin dependency.
abstract contract Ownable {
    address public owner;

    constructor(address _owner) {
        owner = _owner;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Ownable: caller is not the owner");
        _;
    }
}

contract AddressBook is Ownable {
    error ContactNotFound(uint256 id);

    struct Contact {
        uint256 id;
        string firstName;
        string lastName;
        uint256[] phoneNumbers;
    }

    Contact[] private contacts;
    mapping(uint256 => uint256) private indexOfId; // id => position + 1 (0 = none)
    uint256 private nextId;

    constructor(address _owner) Ownable(_owner) {}

    function addContact(string memory _firstName, string memory _lastName, uint256[] memory _phoneNumbers)
        external
        onlyOwner
    {
        uint256 id = nextId++;
        contacts.push(Contact(id, _firstName, _lastName, _phoneNumbers));
        indexOfId[id] = contacts.length;
    }

    function deleteContact(uint256 _id) external onlyOwner {
        uint256 pos = indexOfId[_id];
        if (pos == 0) revert ContactNotFound(_id);
        // Shift the rest left so getAllContacts keeps insertion order.
        for (uint256 i = pos - 1; i + 1 < contacts.length; i++) {
            contacts[i] = contacts[i + 1];
            indexOfId[contacts[i].id] = i + 1;
        }
        contacts.pop();
        delete indexOfId[_id];
    }

    function getContact(uint256 _id) external view returns (Contact memory) {
        uint256 pos = indexOfId[_id];
        if (pos == 0) revert ContactNotFound(_id);
        return contacts[pos - 1];
    }

    function getAllContacts() external view returns (Contact[] memory) {
        return contacts;
    }
}

/// The contract that is submitted: deploy() creates an AddressBook owned by the caller.
contract AddressBookFactory {
    function deploy() external returns (address) {
        return address(new AddressBook(msg.sender));
    }
}
