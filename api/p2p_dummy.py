# Minimal gossipsub stand-in (just logs). Replace with libp2p later.
def emit(topic: str, payload: dict):
    print(f"[P2P:{topic}] {payload}")
