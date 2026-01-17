// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../access/Roles.sol";
import "../access/Timelock.sol";

/**
 * @title Treasury
 * @author CryptoVentures DAO
 * @notice DAO treasury with multi-fund allocation and controlled withdrawals
 */
contract Treasury {
    Roles public roles;
    Timelock public timelock;

    uint256 public highConvictionBalance;
    uint256 public experimentalBalance;
    uint256 public operationalBalance;

    event FundsDeposited(
        address indexed from,
        uint256 amount
    );

    event FundsTransferred(
        address indexed to,
        uint256 amount,
        uint8 fundType
    );

    constructor(address _roles, address _timelock) {
        roles = Roles(_roles);
        timelock = Timelock(_timelock);
    }

    receive() external payable {
        operationalBalance += msg.value;
        emit FundsDeposited(msg.sender, msg.value);
    }

    /*//////////////////////////////////////////////////////////////
                        FUND ALLOCATION
    //////////////////////////////////////////////////////////////*/

    function allocateFunds(
        uint8 fundType,
        uint256 amount
    ) external {
        require(
            roles.hasRole(
                roles.DEFAULT_ADMIN_ROLE(),
                msg.sender
            ),
            "Admin only"
        );

        if (fundType == 0) {
            highConvictionBalance += amount;
        } else if (fundType == 1) {
            experimentalBalance += amount;
        } else if (fundType == 2) {
            operationalBalance += amount;
        } else {
            revert("Invalid fund");
        }
    }

    /*//////////////////////////////////////////////////////////////
                        EXECUTION
    //////////////////////////////////////////////////////////////*/

    function executeTransfer(
        uint256 proposalId,
        address payable to,
        uint256 amount,
        uint8 fundType
    ) external {
        require(
            roles.hasRole(
                roles.EXECUTOR_ROLE(),
                msg.sender
            ),
            "Not executor"
        );

        require(
            timelock.executed(proposalId),
            "Proposal not executed"
        );

        if (fundType == 0) {
            require(
                highConvictionBalance >= amount,
                "Insufficient high fund"
            );
            highConvictionBalance -= amount;
        } else if (fundType == 1) {
            require(
                experimentalBalance >= amount,
                "Insufficient experimental fund"
            );
            experimentalBalance -= amount;
        } else if (fundType == 2) {
            require(
                operationalBalance >= amount,
                "Insufficient operational fund"
            );
            operationalBalance -= amount;
        } else {
            revert("Invalid fund type");
        }

        (bool success, ) = to.call{value: amount}("");
        require(success, "ETH transfer failed");

        emit FundsTransferred(to, amount, fundType);
    }
}
