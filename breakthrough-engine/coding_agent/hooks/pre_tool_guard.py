#!/usr/bin/env python3
"""PreToolUse hook: deny secret paths, destructive delete, pipe-to-shell,
metadata endpoint. Exit 2 blocks (Claude Code convention); JSON decision
on stdout. Guarantee layer: prose requests, hooks enforce."""
import json, sys
sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parent.parent))
from harness import pre_tool_decision
payload = json.loads(sys.stdin.read() or "{}")
decision = pre_tool_decision(payload.get("tool_name", ""),
                             json.dumps(payload.get("tool_input", {})))
print(json.dumps({"permissionDecision": decision["decision"],
                  "reason": decision["reason"]}))
sys.exit(2 if decision["decision"] == "deny" else 0)
