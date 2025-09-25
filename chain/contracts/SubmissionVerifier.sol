// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IAgentRegistry {
    function setReputation(address agent, int64 delta) external;
    function slash(address agent, uint256 amount) external;
}
interface ITaskMarket {
    function tasks(bytes32) external view returns (
        bytes32 taskHash, uint256 fee, uint64 deadline, address owner, bool paid
    );
}

contract SubmissionVerifier {
    IAgentRegistry public reg;
    ITaskMarket public market;

    uint256 public slashAmt = 0.02 ether;
    uint256 public challengeBond = 0.01 ether;

    struct Best {
        address agent;
        bytes32 outputHash; // keccak256(output_cid)
        uint256 score;
        bool finalized;
    }
    mapping(bytes32 => Best) public bestForTask;
    mapping(bytes32 => bool) public challenged;

    event SubmissionAccepted(bytes32 indexed taskId, address agent);
    event Finalized(bytes32 indexed taskId, address winner);
    event Challenged(bytes32 indexed taskId, string evidenceCid);

    constructor(address _reg, address _market) {
        reg = IAgentRegistry(_reg);
        market = ITaskMarket(_market);
    }

    // Minimal wire struct: pack what we need
    struct SubmissionWire {
        bytes32 task_id;
        address agent;
        string  output_cid;
        string  runtime_log_cid;
        uint8   proof_type;    // 0=ATTESTATION,1=ZKVM,2=ZKML (not enforced here)
        bytes   proof_ref;     // opaque
        uint256 claimed_cost_wei;
        bytes   signature;     // not verified on-chain in MVP
    }

    function _score(address agent, uint256 claimed) internal pure returns (uint256) {
        // Simple: lower claimed cost wins; replace with rep/stake weighting later
        return type(uint256).max - claimed;
    }

    function submit(SubmissionWire calldata sub, bytes32 taskHash) external {
        // lightweight integrity check: taskHash recomputed off-chain and passed here
        (bytes32 storedHash, uint256 fee, uint64 deadline,,) = market.tasks(sub.task_id);
        require(deadline >= block.timestamp, "deadline passed");
        require(storedHash == taskHash, "task hash mismatch");
        uint256 s = _score(sub.agent, sub.claimed_cost_wei);
        if (s > bestForTask[sub.task_id].score) {
            bestForTask[sub.task_id] = Best({
                agent: sub.agent,
                outputHash: keccak256(bytes(sub.output_cid)),
                score: s,
                finalized: false
            });
            emit SubmissionAccepted(sub.task_id, sub.agent);
        }
    }

    function challenge(bytes32 taskId, string calldata evidenceCid) external payable {
        require(msg.value >= challengeBond, "bond");
        challenged[taskId] = true;
        emit Challenged(taskId, evidenceCid);
        // bond handling omitted in MVP
    }

    function finalize(bytes32 taskId) external {
        require(!challenged[taskId], "challenged");
        Best storage b = bestForTask[taskId];
        require(!b.finalized, "finalized");
        // Payout handled off-chain in MVP; hook in TaskMarket for transfer in next rev
        reg.setReputation(b.agent, int64(1));
        b.finalized = true;
        emit Finalized(taskId, b.agent);
    }
}
