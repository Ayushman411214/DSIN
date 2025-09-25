import json, hashlib, os
from pathlib import Path

DATA = Path("./data")
DATA.mkdir(exist_ok=True)

def store_offchain_json(obj: dict) -> str:
    tid = obj["task_id"]
    p = DATA / f"{tid}.json"
    p.write_text(json.dumps(obj, indent=2))
    return str(p)

def load_task(tid: str) -> dict | None:
    p = DATA / f"{tid}.json"
    if p.exists():
        return json.loads(p.read_text())
    return None

def keccak_hex(data: bytes) -> str:
    # lightweight stand-in (NOT real keccak) — replace with web3 keccak
    return hashlib.sha256(data).hexdigest()
