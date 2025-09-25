// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract TaskMarket {
    struct TaskOnChain {
        bytes32 taskHash;   // hash of full off-chain Task JSON
        uint256 fee;        // escrowed bounty (wei)
        uint64  deadline;   // unix seconds
        address owner;
        bool    paid;
    }

    mapping(bytes32 => TaskOnChain) public tasks; // key = task_id (uuid as bytes32)
    event TaskPosted(bytes32 indexed taskId, uint256 fee, uint64 deadline);

    function postTask(bytes32 taskId, bytes32 taskHash, uint256 deadline) external payable {
        require(tasks[taskId].owner == address(0), "exists");
        tasks[taskId] = TaskOnChain({
            taskHash: taskHash,
            fee: msg.value,
            deadline: uint64(deadline),
            owner: msg.sender,
            paid: false
        });
        emit TaskPosted(taskId, msg.value, uint64(deadline));
    }
}
