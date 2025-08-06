// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title DusanovZlatnik Token
/// @notice Ograničen ERC20 token sa ukupnim supply-jem od 11 miliona
/// @dev Burnable, Pausable, Ownable za punu kontrolu i sigurnost
contract DusanovZlatnik is ERC20Burnable, ERC20Pausable, Ownable {
    constructor(address initialOwner)
        ERC20("DusanovZlatnik", "ZLATNIK")
        Ownable(initialOwner)
    {
        _mint(initialOwner, 11_000_000 * 10 ** decimals());
    }

    /// @notice Pauzira sve transfere
    function pause() external onlyOwner {
        _pause();
    }

    /// @notice Nastavlja transfere
    function unpause() external onlyOwner {
        _unpause();
    }

    /// @dev Hook koji blokira transfere kad je token pauziran
    function _update(address from, address to, uint256 amount)
        internal
        override(ERC20, ERC20Pausable)
    {
        super._update(from, to, amount);
    }
}
