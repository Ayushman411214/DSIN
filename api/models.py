from pydantic import BaseModel, Field
from typing import Any, Dict, Literal, Optional
import uuid

class TaskIn(BaseModel):
    owner: str
    intent: str
    input_cid: str
    constraints: Dict[str, Any] = {}
    max_fee_wei: int
    deadline_s: int

class Task(TaskIn):
    task_id: str
    signature: str

class ChallengeIn(BaseModel):
    task_id: str
    evidence_cid: str

class TaskState(BaseModel):
    task: Task
    onchain: dict
    submissions: list = []

ProofType = Literal["ATTESTATION", "ZKVM", "ZKML"]
