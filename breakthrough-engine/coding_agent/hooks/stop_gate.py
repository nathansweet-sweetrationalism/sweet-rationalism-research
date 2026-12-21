#!/usr/bin/env python3
"""Stop gate: done is blocked unless a build-verify receipt file exists
and says done_allowed true. Receipt written by harness.build_verify."""
import json, sys
from pathlib import Path
receipt = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(".build_verify_receipt.json")
if not receipt.exists():
    print(json.dumps({"decision": "block", "reason": "no build-verify receipt"}))
    sys.exit(2)
data = json.loads(receipt.read_text())
if not data.get("done_allowed"):
    print(json.dumps({"decision": "block", "reason": "build-verify failed"}))
    sys.exit(2)
print(json.dumps({"decision": "allow"}))
