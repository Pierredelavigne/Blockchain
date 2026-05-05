// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract VotingToken is ERC20 {
    struct Proposal {
        string description;
        uint256 voteCount;
        bool exists;
        // Bonus : deadline (0 = pas de deadline)
        uint256 deadline;
    }

    Proposal[] public proposals;

    // voted[proposalId][voter] = true si a déjà voté
    mapping(uint256 => mapping(address => bool)) public voted;

    event ProposalCreated(uint256 indexed id, address indexed creator, string description);
    event Voted(uint256 indexed proposalId, address indexed voter, uint256 weight);

    error InsufficientBalance();
    error ProposalDoesNotExist(uint256 id);
    error AlreadyVoted(uint256 proposalId, address voter);
    error ProposalExpired(uint256 proposalId);

    constructor() ERC20("Voting Token", "VOTE") {
        _mint(msg.sender, 1_000_000 * 10 ** decimals());
    }

    function createProposal(string calldata description) external returns (uint256 id) {
        if (balanceOf(msg.sender) < 1) revert InsufficientBalance();
        id = proposals.length;
        proposals.push(Proposal({
            description: description,
            voteCount: 0,
            exists: true,
            deadline: 0
        }));
        emit ProposalCreated(id, msg.sender, description);
    }

    // Bonus : créer une proposition avec deadline
    function createProposalWithDeadline(string calldata description, uint256 deadline) external returns (uint256 id) {
        if (balanceOf(msg.sender) < 1) revert InsufficientBalance();
        require(deadline > block.timestamp, "VotingToken: deadline in the past");
        id = proposals.length;
        proposals.push(Proposal({
            description: description,
            voteCount: 0,
            exists: true,
            deadline: deadline
        }));
        emit ProposalCreated(id, msg.sender, description);
    }

    function vote(uint256 proposalId) external {
        if (proposalId >= proposals.length || !proposals[proposalId].exists)
            revert ProposalDoesNotExist(proposalId);
        if (voted[proposalId][msg.sender])
            revert AlreadyVoted(proposalId, msg.sender);

        // Bonus : vérification deadline
        uint256 dl = proposals[proposalId].deadline;
        if (dl != 0 && block.timestamp > dl)
            revert ProposalExpired(proposalId);

        voted[proposalId][msg.sender] = true;

        uint256 weight = balanceOf(msg.sender);
        proposals[proposalId].voteCount += weight;

        emit Voted(proposalId, msg.sender, weight);
    }

    function topProposal() external view returns (uint256 id, uint256 voteCount) {
        uint256 len = proposals.length;
        require(len > 0, "VotingToken: no proposals");
        for (uint256 i; i < len; ) {
            if (proposals[i].voteCount > voteCount) {
                voteCount = proposals[i].voteCount;
                id = i;
            }
            unchecked { ++i; }
        }
    }

    function proposalCount() external view returns (uint256) {
        return proposals.length;
    }
}
