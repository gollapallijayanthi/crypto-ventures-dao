// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./Roles.sol";

/**
 * @title Timelock
 * @author CryptoVentures DAO
 * @notice Enforces execution delays for approved governance proposals
 */
contract Timelock {
    Roles public roles;

    mapping(uint256 => uint256) public queuedAt;
    mapping(uint256 => uint256) public delay;
    mapping(uint256 => bool) public cancelled;
    mapping(uint256 => bool) public executed;

    event ProposalQueued(uint256 indexed proposalId, uint256 executeAfter);
    event ProposalCancelled(uint256 indexed proposalId);
    event ProposalExecuted(uint256 indexed proposalId);

    constructor(address _roles) {
        roles = Roles(_roles);
    }

    modifier onlyExecutor() {
        require(
            roles.hasRole(roles.EXECUTOR_ROLE(), msg.sender),
            "Not executor"
        );
        _;
    }

    modifier onlyGuardian() {
        require(
            roles.hasRole(roles.GUARDIAN_ROLE(), msg.sender),
            "Not guardian"
        );
        _;
    }

    /**
     * @notice Queue proposal after governance approval
     */
    function queue(
        uint256 proposalId,
        uint8 proposalType
    ) external onlyExecutor {
        require(queuedAt[proposalId] == 0, "Already queued");

        uint256 timelockDelay;

        if (proposalType == 0) timelockDelay = 3 days;
        else if (proposalType == 1) timelockDelay = 1 days;
        else timelockDelay = 6 hours;

        queuedAt[proposalId] = block.timestamp;
        delay[proposalId] = timelockDelay;

        emit ProposalQueued(
            proposalId,
            block.timestamp + timelockDelay
        );
    }

    /**
     * @notice Cancel malicious or dangerous proposal
     */
    function cancel(uint256 proposalId) external onlyGuardian {
        require(!executed[proposalId], "Already executed");
        cancelled[proposalId] = true;

        emit ProposalCancelled(proposalId);
    }

    /**
     * @notice Execute proposal after timelock delay
     */
    function markExecuted(uint256 proposalId)
        external
        onlyExecutor
    {
        require(!cancelled[proposalId], "Cancelled");
        require(!executed[proposalId], "Already executed");
        require(
            block.timestamp >=
                queuedAt[proposalId] + delay[proposalId],
            "Timelock not expired"
        );

        executed[proposalId] = true;

        emit ProposalExecuted(proposalId);
    }
}
