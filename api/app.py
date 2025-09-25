from fastapi import FastAPI, HTTPException
from eth_account import Account
from eth_account.messages import encode_defunct
from models import TaskIn, Task, TaskState, ChallengeIn
from storage import store_offchain_json, load_task, keccak_hex
from p2p_dummy import emit
import uuid, os, json

app = FastAPI(title="DSIN Gateway")

OWNER_PK = os.getenv("OWNER_PK") or Account.create().key.hex()  # demo only

def sign_bytes(pk_hex: str, b: bytes) -> str:
    msg = encode_defunct(b)
    return Account.sign_message(msg, private_key=pk_hex).signature.hex()

# ---- API ----

@app.post("/tasks")
def post_task(body: TaskIn):
    t = body.dict()
    t["task_id"] = str(uuid.uuid4())
    # sign hash(task without signature)
    blob = json.dumps({k: t[k] for k in t if k != "signature"}, sort_keys=True).encode()
    sig = sign_bytes(OWNER_PK, blob)
    t["signature"] = sig

    store_offchain_json(t)
    emit("dsin.tasks", {"event": "TASK_PUBLISHED", "task": t})

    # mimic on-chain post: compute "hash(t)" and return it
    task_hash = keccak_hex(blob)

    # In real app: call chain.TaskMarket.postTask(task_id, task_hash, fee, deadline)
    tx_hash = "0x" + keccak_hex((t["task_id"] + task_hash).encode())[:64]
    return {"task_id": t["task_id"], "task_hash": task_hash, "tx_hash": tx_hash}

@app.get("/tasks/{task_id}", response_model=TaskState)
def get_task(task_id: str):
    t = load_task(task_id)
    if not t:
        raise HTTPException(404, "task not found")
    # on-chain read mocked
    onchain = {"fee": t["max_fee_wei"], "deadline": t["deadline_s"], "owner": t["owner"]}
    return TaskState(task=t, onchain=onchain, submissions=[])

@app.post("/challenges")
def post_challenge(c: ChallengeIn):
    # In real app, call chain.SubmissionVerifier.challenge(task_id, evidence_cid)
    emit("dsin.challenges", {"task_id": c.task_id, "evidence_cid": c.evidence_cid})
    tx_hash = "0x" + keccak_hex((c.task_id + c.evidence_cid).encode())[:64]
    return {"tx_hash": tx_hash}
