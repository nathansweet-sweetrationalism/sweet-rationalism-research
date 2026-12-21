"""Coding-agent harness upgrades for Mira, 2026-12-21.

Evidence basis (December 2026 research report, index-read, tiers kept):
SkillsBench arXiv:2602.12670 peer-reviewed NeurIPS 2026: curated skills
help, self-generated hurt, 2-3 skills best. ACE arXiv:2510.04618 ICLR
2026: delta playbook, monolithic rewrite collapses. Evaluating AGENTS.md
arXiv:2602.11988 preprint: generated context files no success gain,
cost up. Subtask memory arXiv:2602.21611 ICML 2026. Bad Memory
arXiv:2607.14611 preprint: persistent memory is stored injection surface.
Counter-evidence: most 2026 numbers preprint or vendor, directional
until replicated on Mira workload. Loss conditions in README.md.

Design rule: guarantee beats request. Must/never lives in code hooks
and gates here, not prose. Single lead writes; subagents read-only.
"""
from __future__ import annotations

import hashlib
import json
import re
import subprocess
import time
from dataclasses import dataclass, field
from pathlib import Path

# ---------- tool budget + staged elision ----------

@dataclass
class ToolBudget:
    """Cap tool calls and output size. Elide stale output before
    summarizing; summarization is the expensive lossy step."""
    max_calls: int = 40
    warn_at: float = 0.75
    max_output_chars: int = 8000
    calls: int = 0
    elided_chars: int = 0

    def record(self, output: str = "") -> dict:
        self.calls += 1
        kept = output
        if len(output) > self.max_output_chars:
            head = output[: self.max_output_chars // 2]
            tail = output[-self.max_output_chars // 4 :]
            kept = head + "\n[elided %d chars]\n" % (
                len(output) - len(head) - len(tail)) + tail
            self.elided_chars += len(output) - len(kept)
        if self.calls > self.max_calls:
            status = "exceeded"
        elif self.calls >= self.max_calls * self.warn_at:
            status = "warn"
        else:
            status = "ok"
        return {"status": status, "calls": self.calls,
                "remaining": max(0, self.max_calls - self.calls),
                "output": kept, "elided_chars": self.elided_chars}

# ---------- hash-chained trace log ----------

class TraceLog:
    """Append-only JSONL traces. Each row hashes the previous row, so
    silent trace edits break the chain. Failures become regression
    cases; traces are evidence, not memory authority."""
    def __init__(self, path):
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)

    def _last_hash(self) -> str:
        if not self.path.exists():
            return "genesis"
        lines = [l for l in self.path.read_text().splitlines() if l.strip()]
        if not lines:
            return "genesis"
        return json.loads(lines[-1])["row_hash"]

    def append(self, event: str, stage: str, outcome: str,
               detail: str = "", cost_units: float = 0.0) -> dict:
        row = {"ts": time.time(), "event": event, "stage": stage,
               "outcome": outcome, "detail": detail,
               "cost_units": cost_units, "prev_hash": self._last_hash()}
        row["row_hash"] = hashlib.sha256(
            json.dumps(row, sort_keys=True).encode()).hexdigest()
        with self.path.open("a") as f:
            f.write(json.dumps(row, sort_keys=True) + "\n")
        return row

    def verify_chain(self) -> bool:
        prev = "genesis"
        if not self.path.exists():
            return True
        for line in self.path.read_text().splitlines():
            if not line.strip():
                continue
            row = json.loads(line)
            if row["prev_hash"] != prev:
                return False
            check = dict(row)
            claimed = check.pop("row_hash")
            if hashlib.sha256(json.dumps(
                    check, sort_keys=True).encode()).hexdigest() != claimed:
                return False
            prev = claimed
        return True

    def failures(self) -> list:
        if not self.path.exists():
            return []
        return [json.loads(l) for l in self.path.read_text().splitlines()
                if l.strip() and json.loads(l)["outcome"] == "failure"]

# ---------- trace regression cases ----------

def load_regression_cases(path) -> list:
    return [json.loads(l) for l in Path(path).read_text().splitlines()
            if l.strip()]

def check_regressions(text: str, cases: list) -> list:
    """Return cases whose forbidden pattern appears in candidate text.
    A labelled failure must never silently recur."""
    hits = []
    for case in cases:
        if re.search(case["forbidden_pattern"], text, re.IGNORECASE):
            hits.append(case["id"])
    return hits

# ---------- ACE delta quarantine ----------

@dataclass
class AcePlaybook:
    """ACE-style itemized playbook with what ACE lacks: provenance,
    scope, expiry, quarantine. Deltas are ADD-only proposals; promotion
    requires an eval receipt. Monolithic rewrite is refused by design:
    there is no rewrite method."""
    path: Path = None
    items: list = field(default_factory=list)

    def __post_init__(self):
        if self.path and Path(self.path).exists():
            self.items = json.loads(Path(self.path).read_text())

    def _save(self):
        if self.path:
            Path(self.path).write_text(json.dumps(self.items, indent=2))

    def propose(self, content: str, provenance: str, scope: str,
                expires: str, origin: str = "mira") -> dict:
        if origin in ("web", "untrusted", "forum"):
            raise ValueError("untrusted origin cannot propose playbook deltas")
        if not provenance or not scope or not expires:
            raise ValueError("delta needs provenance, scope, expiry")
        item = {"id": "ace-%04d" % (len(self.items) + 1),
                "content": content, "provenance": provenance,
                "scope": scope, "expires": expires, "origin": origin,
                "helpful": 0, "harmful": 0, "status": "quarantine",
                "eval_receipt": None}
        self.items.append(item)
        self._save()
        return item

    def promote(self, item_id: str, eval_receipt: str,
                today: str = "2026-12-21") -> dict:
        for item in self.items:
            if item["id"] == item_id:
                if not eval_receipt:
                    raise ValueError("promotion requires eval receipt")
                if item["expires"] < today:
                    raise ValueError("expired delta cannot promote")
                item["status"] = "promoted"
                item["eval_receipt"] = eval_receipt
                self._save()
                return item
        raise KeyError(item_id)

    def record_outcome(self, item_id: str, helpful: bool) -> dict:
        for item in self.items:
            if item["id"] == item_id:
                item["helpful" if helpful else "harmful"] += 1
                if item["harmful"] > item["helpful"] and item["harmful"] >= 2:
                    item["status"] = "demoted"
                self._save()
                return item
        raise KeyError(item_id)

    def active(self, scope: str = None, today: str = "2026-12-21") -> list:
        return [i for i in self.items if i["status"] == "promoted"
                and i["expires"] >= today
                and (scope is None or i["scope"] == scope)]

# ---------- pre-tool deny hook (guarantee, not request) ----------

DENY_PATTERNS = [
    (r"\.env\b|\.ssh/|\.aws/|id_rsa|credentials", "secret path"),
    (r"rm\s+-rf\s+(/|~|\$HOME)", "destructive delete"),
    (r"curl[^|]*\|\s*(sh|bash)", "pipe-to-shell egress"),
    (r"169\.254\.169\.254", "cloud metadata endpoint"),
]

def pre_tool_decision(tool: str, args_text: str) -> dict:
    for pattern, reason in DENY_PATTERNS:
        if re.search(pattern, args_text):
            return {"decision": "deny", "reason": reason, "tool": tool}
    return {"decision": "allow", "reason": "", "tool": tool}

# ---------- build-verify checklist gate ----------

def build_verify(checks: list, cwd=None) -> dict:
    """checks: [{name, command}] command is argv list or None for a
    manual item that must carry evidence text. All must pass; a
    failing command blocks done. Forcing build-verify was the largest
    single harness win in the LangChain trace loop (vendor report)."""
    results = []
    for check in checks:
        if check.get("command"):
            proc = subprocess.run(check["command"], cwd=cwd,
                                  capture_output=True, text=True,
                                  timeout=check.get("timeout", 300))
            ok = proc.returncode == 0
            evidence = (proc.stdout + proc.stderr)[-500:]
        else:
            evidence = check.get("evidence", "")
            ok = bool(evidence.strip())
        results.append({"name": check["name"], "pass": ok,
                        "evidence_tail": evidence})
    return {"done_allowed": all(r["pass"] for r in results),
            "results": results}

# ---------- single-lead delegation policy ----------

def validate_delegation(plan: list) -> dict:
    """plan: [{agent, mode: lead|read_only|writer, files: [...]}].
    Exactly one writer (the lead). Parallel writes to shared state
    are the measured multi-agent failure mode; read-only subagents
    for search, log digestion, fresh-context review are allowed."""
    writers = [p for p in plan if p["mode"] in ("lead", "writer")]
    problems = []
    if len(writers) != 1:
        problems.append("exactly one writer required, got %d" % len(writers))
    seen = {}
    for p in plan:
        if p["mode"] == "read_only":
            continue
        for f in p.get("files", []):
            if f in seen:
                problems.append("shared write: %s by %s and %s"
                                % (f, seen[f], p["agent"]))
            seen[f] = p["agent"]
    return {"ok": not problems, "problems": problems}

# ---------- AGENTS router ablation ----------

ROUTER_FIXTURES = [
    ("dictation garble parse veto", ["dictation", "parse", "veto"]),
    ("evidence archive compressed models", ["evidence archive", "compressed"]),
    ("paper register reread revision", ["register", "re-read"]),
    ("sycophancy discount agreement", ["sycophancy", "discount"]),
    ("reversibility consequential approval", ["reversib", "approval"]),
    ("summary hypothesis reread source", ["summary", "hypothesis", "reread"]),
    ("build verify tests before done", ["build", "verify", "test"]),
    ("single lead read-only subagents", ["single lead", "read-only"]),
    ("tool budget elide output", ["tool budget", "elide"]),
    ("ace delta quarantine promotion", ["quarantine", "delta"]),
]

def router_ablation(router_text: str, warehouse_text: str) -> dict:
    def coverage(text):
        low = text.lower()
        return sum(1 for _, keys in ROUTER_FIXTURES
                   if all(k in low for k in keys))
    return {
        "fixtures": len(ROUTER_FIXTURES),
        "router_coverage": coverage(router_text),
        "warehouse_coverage": coverage(warehouse_text),
        "router_bytes": len(router_text.encode()),
        "warehouse_bytes": len(warehouse_text.encode()),
        "byte_ratio": round(len(router_text.encode())
                            / max(1, len(warehouse_text.encode())), 4),
    }
