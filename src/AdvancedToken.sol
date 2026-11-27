// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title AdvancedToken
/// @notice ERC-20 token with owner-controlled minting and account freezing,
///         and holder-controlled burning.
/// @dev Built on OpenZeppelin v5. Overflow checks are native since Solidity 0.8,
///      so SafeMath is no longer needed (it was removed in OpenZeppelin v5).
contract AdvancedToken is ERC20, ERC20Burnable, Ownable {
    mapping(address => bool) private _frozen;

    event AccountFrozen(address indexed account);
    event AccountUnfrozen(address indexed account);

    error AccountAlreadyFrozen(address account);
    error AccountNotFrozen(address account);
    error FrozenAccount(address account);

    constructor(string memory name_, string memory symbol_, uint256 initialSupply)
        ERC20(name_, symbol_)
        Ownable(msg.sender)
    {
        _mint(msg.sender, initialSupply * 10 ** decimals());
    }

    function freezeAccount(address account) external onlyOwner {
        if (_frozen[account]) revert AccountAlreadyFrozen(account);
        _frozen[account] = true;
        emit AccountFrozen(account);
    }

    function unfreezeAccount(address account) external onlyOwner {
        if (!_frozen[account]) revert AccountNotFrozen(account);
        _frozen[account] = false;
        emit AccountUnfrozen(account);
    }

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function isFrozen(address account) external view returns (bool) {
        return _frozen[account];
    }

    /// @dev Single hook for transfers, mints and burns: frozen accounts can't send or receive.
    function _update(address from, address to, uint256 amount) internal override {
        if (_frozen[from]) revert FrozenAccount(from);
        if (_frozen[to]) revert FrozenAccount(to);
        super._update(from, to, amount);
    }
}
