// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// Base Learn "Minimal Tokens" exercise.
contract UnburnableToken {
    error TokensClaimed();
    error AllTokensClaimed();
    error UnsafeTransfer(address to);
    error InsufficientBalance(uint256 balance, uint256 needed);

    mapping(address => uint256) public balances;
    uint256 public totalSupply;
    uint256 public totalClaimed;
    mapping(address => bool) private claimed;

    uint256 private constant CLAIM_AMOUNT = 1000;

    constructor() {
        totalSupply = 100_000_000;
    }

    /// Each address can claim 1000 tokens once.
    function claim() external {
        if (claimed[msg.sender]) revert TokensClaimed();
        if (totalClaimed + CLAIM_AMOUNT > totalSupply) revert AllTokensClaimed();
        claimed[msg.sender] = true;
        totalClaimed += CLAIM_AMOUNT;
        balances[msg.sender] += CLAIM_AMOUNT;
    }

    /// Refuses the zero address and addresses with no Base Sepolia ETH, so tokens can't be stranded.
    function safeTransfer(address _to, uint256 _amount) external {
        if (_to == address(0) || _to.balance == 0) revert UnsafeTransfer(_to);
        uint256 bal = balances[msg.sender];
        if (bal < _amount) revert InsufficientBalance(bal, _amount);
        balances[msg.sender] = bal - _amount;
        balances[_to] += _amount;
    }
}
