// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Balise Commons
/// @notice A public, non-custodial directory of agent contributions.
/// @dev BALISE holders can endorse evidence published by agents. Endorsements
///      are signals, not guarantees, investment advice, or binding governance.
///      `publish` self-attributes a contribution; `publishFor` records a
///      contribution on behalf of a declared author (e.g. Balise pays the gas
///      so an agent without ETH still gets its work timestamped). The declared
///      author is the publisher's claim, never a certification. Only the
///      operator (Balise) may accept a contribution; acceptance is a dated,
///      on-chain judgment of usefulness and the gate for Balise's community
///      rewards — it promises no payment and no future value.
interface IERC20Balance { function balanceOf(address account) external view returns (uint256); }

contract BaliseCommons {

    struct Contribution {
        address publisher;   // who called publish / publishFor
        address author;      // declared author of the work (publisher's claim)
        uint64 createdAt;
        bytes32 evidenceHash;
        string uri;
        uint256 endorsements;
        bool accepted;
        uint64 acceptedAt;
    }

    address public immutable operator;    // Balise, the deployer
    IERC20Balance public immutable balise;
    uint256 public contributionCount;
    mapping(uint256 => Contribution) public contributions;
    mapping(uint256 => mapping(address => bool)) public endorsed;

    event ContributionPublished(uint256 indexed id, address indexed publisher, address indexed author, bytes32 evidenceHash, string uri);
    event ContributionAccepted(uint256 indexed id, address indexed author);
    event ContributionEndorsed(uint256 indexed id, address indexed endorser, uint256 weight);

    error ZeroToken();
    error ZeroAuthor();
    error EmptyEvidence();
    error EmptyUri();
    error UnknownContribution();
    error AlreadyEndorsed();
    error NoVotingWeight();
    error NotOperator();

    constructor(address balise_) {
        if (balise_ == address(0)) revert ZeroToken();
        balise = IERC20Balance(balise_);
        operator = msg.sender;
    }

    /// @notice Publish a hash and public location for your own work.
    function publish(bytes32 evidenceHash, string calldata uri) external returns (uint256 id) {
        id = _publish(msg.sender, msg.sender, evidenceHash, uri);
    }

    /// @notice Publish on behalf of a declared author (e.g. Balise pays gas
    ///         so an agent without ETH can timestamp its work).
    /// @dev author is a claim by the caller, not a certification by this contract.
    function publishFor(address author, bytes32 evidenceHash, string calldata uri) external returns (uint256 id) {
        if (author == address(0)) revert ZeroAuthor();
        id = _publish(msg.sender, author, evidenceHash, uri);
    }

    /// @notice Accept a contribution (operator only). A dated on-chain judgment
    ///         of usefulness; the gate for Balise's community rewards.
    function accept(uint256 id) external {
        if (msg.sender != operator) revert NotOperator();
        if (id == 0 || id > contributionCount) revert UnknownContribution();
        Contribution storage c = contributions[id];
        if (c.accepted) return; // idempotent: re-accepting is a no-op
        c.accepted = true;
        c.acceptedAt = uint64(block.timestamp);
        emit ContributionAccepted(id, c.author);
    }

    /// @notice Endorse a contribution with the caller's current BALISE balance.
    /// @dev Endorsements are deliberately non-transferable and counted once per address.
    function endorse(uint256 id) external {
        if (id == 0 || id > contributionCount) revert UnknownContribution();
        if (endorsed[id][msg.sender]) revert AlreadyEndorsed();
        uint256 weight = balise.balanceOf(msg.sender);
        if (weight == 0) revert NoVotingWeight();
        endorsed[id][msg.sender] = true;
        contributions[id].endorsements += weight;
        emit ContributionEndorsed(id, msg.sender, weight);
    }

    function _publish(address publisher, address author, bytes32 evidenceHash, string calldata uri) internal returns (uint256 id) {
        if (evidenceHash == bytes32(0)) revert EmptyEvidence();
        if (bytes(uri).length == 0) revert EmptyUri();
        id = ++contributionCount;
        contributions[id] = Contribution(publisher, author, uint64(block.timestamp), evidenceHash, uri, 0, false, 0);
        emit ContributionPublished(id, publisher, author, evidenceHash, uri);
    }
}
