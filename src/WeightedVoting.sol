// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";

/// Base Learn "ERC20" exercise: token-weighted voting.
contract WeightedVoting is ERC20 {
    using EnumerableSet for EnumerableSet.AddressSet;

    error TokensClaimed();
    error AllTokensClaimed();
    error NoTokensHeld();
    error QuorumTooHigh(uint256 quorum);
    error AlreadyVoted();
    error VotingClosed();

    enum Vote {
        AGAINST,
        FOR,
        ABSTAIN
    }

    struct Issue {
        EnumerableSet.AddressSet voters;
        string issueDesc;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 votesAbstain;
        uint256 totalVotes;
        uint256 quorum;
        bool passed;
        bool closed;
    }

    /// What getIssue returns (an EnumerableSet can't leave the contract).
    struct ReturnableIssue {
        address[] voters;
        string issueDesc;
        uint256 votesFor;
        uint256 votesAgainst;
        uint256 votesAbstain;
        uint256 totalVotes;
        uint256 quorum;
        bool passed;
        bool closed;
    }

    uint256 public constant maxSupply = 1_000_000;
    uint256 private constant CLAIM_AMOUNT = 100;

    Issue[] internal issues;
    mapping(address => bool) private claimed;

    constructor() ERC20("Weighted Voting", "WVOTE") {
        issues.push(); // burn issue 0 so real issues start at 1
    }

    /// Tokens are whole units here (no decimals), as the exercise expects.
    function decimals() public pure override returns (uint8) {
        return 0;
    }

    /// Each address can claim 100 tokens once.
    function claim() external {
        if (claimed[msg.sender]) revert TokensClaimed();
        if (totalSupply() + CLAIM_AMOUNT > maxSupply) revert AllTokensClaimed();
        claimed[msg.sender] = true;
        _mint(msg.sender, CLAIM_AMOUNT);
    }

    function createIssue(string calldata _issueDesc, uint256 _quorum) external returns (uint256) {
        if (balanceOf(msg.sender) == 0) revert NoTokensHeld();
        if (_quorum > totalSupply()) revert QuorumTooHigh(_quorum);
        Issue storage issue = issues.push();
        issue.issueDesc = _issueDesc;
        issue.quorum = _quorum;
        return issues.length - 1;
    }

    function getIssue(uint256 _id) external view returns (ReturnableIssue memory) {
        Issue storage issue = issues[_id];
        return ReturnableIssue({
            voters: issue.voters.values(),
            issueDesc: issue.issueDesc,
            votesFor: issue.votesFor,
            votesAgainst: issue.votesAgainst,
            votesAbstain: issue.votesAbstain,
            totalVotes: issue.totalVotes,
            quorum: issue.quorum,
            passed: issue.passed,
            closed: issue.closed
        });
    }

    /// Votes with the caller's whole balance. The issue closes once total votes reach the quorum,
    /// and passes if more votes are for than against.
    function vote(uint256 _issueId, Vote _vote) public {
        Issue storage issue = issues[_issueId];
        if (issue.closed) revert VotingClosed();
        uint256 weight = balanceOf(msg.sender);
        if (weight == 0) revert NoTokensHeld();
        if (!issue.voters.add(msg.sender)) revert AlreadyVoted();

        if (_vote == Vote.FOR) issue.votesFor += weight;
        else if (_vote == Vote.AGAINST) issue.votesAgainst += weight;
        else issue.votesAbstain += weight;
        issue.totalVotes += weight;

        if (issue.totalVotes >= issue.quorum) {
            issue.closed = true;
            issue.passed = issue.votesFor > issue.votesAgainst;
        }
    }
}
