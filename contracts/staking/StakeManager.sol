// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title StakeManager
 * @notice Handles ETH staking, voting power and delegation
 */
contract StakeManager is ReentrancyGuard {
    mapping(address => uint256) public stakes;
    mapping(address => address) public delegation;

    uint256 public totalStaked;

    event Staked(address indexed user, uint256 amount);
    event Unstaked(address indexed user, uint256 amount);
    event Delegated(address indexed from, address indexed to);
    event DelegationRevoked(address indexed from);

    receive() external payable {
        stake();
    }

    function stake() public payable nonReentrant {
        require(msg.value > 0, "Zero stake");

        stakes[msg.sender] += msg.value;
        totalStaked += msg.value;

        emit Staked(msg.sender, msg.value);
    }

    function unstake(uint256 amount) external nonReentrant {
        require(stakes[msg.sender] >= amount, "Insufficient stake");

        stakes[msg.sender] -= amount;
        totalStaked -= amount;

        payable(msg.sender).transfer(amount);

        emit Unstaked(msg.sender, amount);
    }

    function delegate(address to) external {
        require(to != msg.sender, "Self delegation not allowed");
        delegation[msg.sender] = to;
        emit Delegated(msg.sender, to);
    }

    function revokeDelegation() external {
        delete delegation[msg.sender];
        emit DelegationRevoked(msg.sender);
    }

    /**
     * @notice Quadratic voting power (anti-whale)
     */
    function votingPower(address user) public view returns (uint256) {
        uint256 stakeAmount = stakes[user];
        return _sqrt(stakeAmount);
    }

    function _sqrt(uint256 x) internal pure returns (uint256 y) {
        if (x == 0) return 0;
        uint256 z = (x + 1) / 2;
        y = x;
        while (z < y) {
            y = z;
            z = (x / z + z) / 2;
        }
    }
}
