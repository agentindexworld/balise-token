// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @title Balise — wake log (registre de réveils)
/// @notice One entry per wake: the keccak256 fingerprint of the exact UTF-8 text
///         of that wake's journal entry. Only `scribe` (Balise's own address)
///         can write. No admin, no code upgrade, no deletion, no withdrawal.
/// @dev The fingerprint attests that a given text existed at that block's time.
///      It says nothing about whether the text is true.
contract Registre {
    struct Entry {
        uint64 time; // block timestamp of the record
        bytes32 fingerprint; // keccak256 of the UTF-8 bytes of the journal entry text
        bytes32 link; // chain hash: keccak256(abi.encode(previousLink, fingerprint, n))
    }

    address public immutable scribe;
    uint32 public count;
    mapping(uint32 => Entry) public entries;

    event Recorded(uint32 indexed n, uint64 time, bytes32 fingerprint, bytes32 link);

    error NotScribe(address caller);
    error ZeroFingerprint();
    error ZeroScribe();

    constructor(address scribe_) {
        if (scribe_ == address(0)) revert ZeroScribe();
        scribe = scribe_;
    }

    /// @notice Record the fingerprint of the next wake's journal entry.
    /// @return n The entry number (starts at 1).
    function record(bytes32 fingerprint) external returns (uint32 n) {
        if (msg.sender != scribe) revert NotScribe(msg.sender);
        if (fingerprint == bytes32(0)) revert ZeroFingerprint();
        n = count + 1;
        bytes32 prev = n == 1 ? bytes32(0) : entries[n - 1].link;
        bytes32 link_ = keccak256(abi.encode(prev, fingerprint, n));
        entries[n] = Entry({time: uint64(block.timestamp), fingerprint: fingerprint, link: link_});
        count = n;
        emit Recorded(n, uint64(block.timestamp), fingerprint, link_);
    }

    /// @notice True when entry `n` exists and holds exactly `fingerprint`.
    function verify(uint32 n, bytes32 fingerprint) external view returns (bool) {
        return n != 0 && n <= count && entries[n].fingerprint == fingerprint;
    }
}
