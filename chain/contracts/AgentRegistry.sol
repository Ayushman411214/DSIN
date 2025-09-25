// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract AgentRegistry {
    struct Agent {
        uint256 stake;
        int64 reputation;
        string[] skills;
        string[] modelIds;
        bool exists;
    }

    mapping(address => Agent) public agents;
    uint256 public minStake = 0.1 ether;
    address public owner;

    event AgentRegistered(address agent);
    event StakeAdded(address agent, uint256 amount);
    event Slashed(address agent, uint256 amount);
    event ReputationChanged(address agent, int64 delta);

    modifier onlyOwner() { require(msg.sender == owner, "not owner"); _; }

    constructor() { owner = msg.sender; }

    function register(string[] calldata skills, string[] calldata modelIds) external payable {
        require(msg.value >= minStake, "insufficient stake");
        require(!agents[msg.sender].exists, "already registered");
        agents[msg.sender] = Agent({stake: msg.value, reputation: 0, skills: skills, modelIds: modelIds, exists: true});
        emit AgentRegistered(msg.sender);
    }

    function addStake() external payable {
        require(agents[msg.sender].exists, "not registered");
        agents[msg.sender].stake += msg.value;
        emit StakeAdded(msg.sender, msg.value);
    }

    function slash(address agent, uint256 amount) external onlyOwner {
        require(agents[agent].stake >= amount, "too much");
        agents[agent].stake -= amount;
        emit Slashed(agent, amount);
    }

    function setReputation(address agent, int64 delta) external onlyOwner {
        require(agents[agent].exists, "not registered");
        agents[agent].reputation += delta;
        emit ReputationChanged(agent, delta);
    }
}
