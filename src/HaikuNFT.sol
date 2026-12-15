// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

/// Base Learn "ERC721" exercise: every haiku is an NFT and no line may be reused.
contract HaikuNFT is ERC721 {
    error HaikuNotUnique();
    error NotYourHaiku(uint256 id);
    error NoHaikusShared();

    struct Haiku {
        address author;
        string line1;
        string line2;
        string line3;
    }

    Haiku[] public haikus;
    mapping(address => uint256[]) public sharedHaikus;
    mapping(bytes32 => bool) private usedLines;
    uint256 public counter = 1; // next token id; id 0 is never minted

    constructor() ERC721("HaikuNFT", "HAIKU") {
        haikus.push(); // keep haikus[id] lined up with token ids
    }

    function mintHaiku(string calldata _line1, string calldata _line2, string calldata _line3) external {
        bytes32 h1 = keccak256(bytes(_line1));
        bytes32 h2 = keccak256(bytes(_line2));
        bytes32 h3 = keccak256(bytes(_line3));
        if (usedLines[h1] || usedLines[h2] || usedLines[h3] || h1 == h2 || h1 == h3 || h2 == h3) {
            revert HaikuNotUnique();
        }
        usedLines[h1] = true;
        usedLines[h2] = true;
        usedLines[h3] = true;

        haikus.push(Haiku(msg.sender, _line1, _line2, _line3));
        _mint(msg.sender, counter);
        counter++;
    }

    function shareHaiku(uint256 _id, address _to) public {
        if (ownerOf(_id) != msg.sender) revert NotYourHaiku(_id);
        sharedHaikus[_to].push(_id);
    }

    function getMySharedHaikus() public view returns (Haiku[] memory) {
        uint256[] storage ids = sharedHaikus[msg.sender];
        if (ids.length == 0) revert NoHaikusShared();
        Haiku[] memory result = new Haiku[](ids.length);
        for (uint256 i = 0; i < ids.length; i++) {
            result[i] = haikus[ids[i]];
        }
        return result;
    }
}
