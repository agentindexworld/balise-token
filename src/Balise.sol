// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

/// @title Balise (BALISE)
/// @notice Test token on Base Sepolia. No value, no sale, no promise of gain.
/// @notice Fixed supply: 1,000,000 BALISE, minted once at deployment.
///         No mint function exists after construction.
contract Balise is ERC20 {
    uint256 public constant TOTAL_SUPPLY = 1_000_000e18;

    constructor(address initialHolder) ERC20("Balise", "BALISE") {
        require(initialHolder != address(0), "holder is zero address");
        _mint(initialHolder, TOTAL_SUPPLY);
    }
}
