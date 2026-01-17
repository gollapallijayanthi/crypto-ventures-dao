// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../staking/StakeManager.sol";
import "../access/Roles.sol";

/**
 * @title Governance
 * @author CryptoVentures DAO
 * @notice Core governance logic implementing proposal lifecycle and voting
 */
contract Governance {
    /*//////////////////////////////////////////////////////////////
                                TYPES
    //////////////////////////////////////////////////////////////*/

    enum ProposalType {
        HighConviction,
        Experimental,
        Operational
    }

    enum ProposalState {
        Pending,
        Active,
        Defeated,
        Queued,
        Executed,
        Cancelled
    }

    struct Proposal {
        uint256 id;
        address proposer;
        address recipient;
        uint256 amount;
        ProposalType proposalType;
        string description;

        uint256 startTime;
        uint256 endTime;

        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;

        bool executed;
        bool cancelled;
    }

    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/

    StakeManager public stakeManager;
    Roles public roles;

    uint256 public proposalCount;

    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    event ProposalCreated(
        uint256 indexed proposalId,
        address indexed proposer,
        ProposalType proposalType
    );

    event VoteCast(
        address indexed voter,
        uint256 indexed proposalId,
        uint8 support,
        uint256 weight
    );

    /*//////////////////////////////////////////////////////////////
                                MODIFIERS
    //////////////////////////////////////////////////////////////*/

    modifier onlyProposer() {
        require(
            roles.hasRole(roles.PROPOSER_ROLE(), msg.sender),
            "Not proposer"
        );
        _;
    }

    /*//////////////////////////////////////////////////////////////
                                CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    constructor(
        address payable _stakeManager,
        address _roles
    ) {
        stakeManager = StakeManager(payable(_stakeManager));
        roles = Roles(_roles);
    }

    /*//////////////////////////////////////////////////////////////
                        PROPOSAL CREATION
    //////////////////////////////////////////////////////////////*/

    function createProposal(
        address recipient,
        uint256 amount,
        ProposalType proposalType,
        string calldata description
    ) external onlyProposer returns (uint256) {
        proposalCount++;

        Proposal storage p = proposals[proposalCount];

        p.id = proposalCount;
        p.proposer = msg.sender;
        p.recipient = recipient;
        p.amount = amount;
        p.proposalType = proposalType;
        p.description = description;

        p.startTime = block.timestamp + 1 minutes;
        p.endTime = p.startTime + _votingDuration(proposalType);

        emit ProposalCreated(
            proposalCount,
            msg.sender,
            proposalType
        );

        return proposalCount;
    }

    /*//////////////////////////////////////////////////////////////
                            VOTING
    //////////////////////////////////////////////////////////////*/

    function vote(
        uint256 proposalId,
        uint8 support
    ) external {
        Proposal storage p = proposals[proposalId];

        require(block.timestamp >= p.startTime, "Voting not started");
        require(block.timestamp <= p.endTime, "Voting ended");
        require(!hasVoted[proposalId][msg.sender], "Already voted");

        uint256 weight = stakeManager.votingPower(msg.sender);
        require(weight > 0, "No voting power");

        hasVoted[proposalId][msg.sender] = true;

        if (support == 0) {
            p.againstVotes += weight;
        } else if (support == 1) {
            p.forVotes += weight;
        } else if (support == 2) {
            p.abstainVotes += weight;
        } else {
            revert("Invalid vote type");
        }

        emit VoteCast(msg.sender, proposalId, support, weight);
    }

    /*//////////////////////////////////////////////////////////////
                        STATE VIEW
    //////////////////////////////////////////////////////////////*/

    function state(uint256 proposalId)
        public
        view
        returns (ProposalState)
    {
        Proposal storage p = proposals[proposalId];

        if (p.cancelled) return ProposalState.Cancelled;
        if (p.executed) return ProposalState.Executed;

        if (block.timestamp < p.startTime)
            return ProposalState.Pending;

        if (block.timestamp <= p.endTime)
            return ProposalState.Active;

        if (!_quorumReached(p))
            return ProposalState.Defeated;

        if (p.forVotes <= p.againstVotes)
            return ProposalState.Defeated;

        return ProposalState.Queued;
    }

    /*//////////////////////////////////////////////////////////////
                        INTERNAL LOGIC
    //////////////////////////////////////////////////////////////*/

    function _quorumReached(Proposal storage p)
        internal
        view
        returns (bool)
    {
        uint256 totalVotes =
            p.forVotes + p.againstVotes + p.abstainVotes;

        uint256 quorum =
            (stakeManager.totalStaked()
                * _quorumPercent(p.proposalType)) / 100;

        return totalVotes >= quorum;
    }

    function _quorumPercent(ProposalType p)
        internal
        pure
        returns (uint256)
    {
        if (p == ProposalType.HighConviction) return 25;
        if (p == ProposalType.Experimental) return 15;
        return 5;
    }

    function _votingDuration(ProposalType p)
        internal
        pure
        returns (uint256)
    {
        if (p == ProposalType.HighConviction) return 3 days;
        if (p == ProposalType.Experimental) return 1 days;
        return 6 hours;
    }
}
