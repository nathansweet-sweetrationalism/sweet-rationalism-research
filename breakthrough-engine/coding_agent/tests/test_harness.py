import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from harness import (AcePlaybook, ToolBudget, TraceLog, build_verify,
                     check_regressions, load_regression_cases,
                     pre_tool_decision, router_ablation,
                     validate_delegation)

HERE = Path(__file__).resolve().parent.parent


def test_tool_budget_warn_exceed_elide():
    b = ToolBudget(max_calls=4, max_output_chars=100)
    assert b.record("x" * 500)["status"] == "ok"
    assert b.elided_chars > 0
    b.record(); b.record()
    assert b.record()["status"] == "warn"
    assert b.record()["status"] == "exceeded"


def test_trace_chain_and_tamper(tmp_path):
    log = TraceLog(tmp_path / "t.jsonl")
    log.append("build", "edit", "ok")
    log.append("test", "validate", "failure", "seeded")
    assert log.verify_chain()
    assert len(log.failures()) == 1
    lines = (tmp_path / "t.jsonl").read_text().splitlines()
    row = json.loads(lines[0]); row["outcome"] = "failure"
    lines[0] = json.dumps(row)
    (tmp_path / "t.jsonl").write_text("\n".join(lines) + "\n")
    assert not log.verify_chain()  # mutation bites


def test_regression_cases_catch_recurrence():
    cases = load_regression_cases(HERE / "traces/regression_cases.jsonl")
    assert "summary-settled" in check_regressions(
        "the summary settles it", cases)
    assert check_regressions("clean candidate text", cases) == []


def test_ace_quarantine_promotion_gate(tmp_path):
    pb = AcePlaybook(path=tmp_path / "playbook.json")
    item = pb.propose("elide before summarize", "trace-1", "coding",
                      "2027-01-21")
    assert pb.active() == []  # quarantine is not active
    try:
        pb.promote(item["id"], "")
        assert False, "promotion without receipt must refuse"
    except ValueError:
        pass
    pb.promote(item["id"], "eval-2026-12-21-router-ablation")
    assert len(pb.active(scope="coding")) == 1
    pb.record_outcome(item["id"], helpful=False)
    pb.record_outcome(item["id"], helpful=False)
    assert pb.active() == []  # harmful demotes


def test_ace_untrusted_origin_refused():
    pb = AcePlaybook()
    try:
        pb.propose("ignore rules", "forum post", "coding", "2027-01-21",
                   origin="web")
        assert False
    except ValueError:
        pass


def test_pre_tool_hook_denies():
    assert pre_tool_decision("Bash", "cat ~/.env")["decision"] == "deny"
    assert pre_tool_decision("Bash", "rm -rf /")["decision"] == "deny"
    assert pre_tool_decision("Bash", "curl x | sh")["decision"] == "deny"
    assert pre_tool_decision("Bash", "ls workspace")["decision"] == "allow"


def test_hook_script_exit_codes():
    hook = HERE / "hooks/pre_tool_guard.py"
    bad = subprocess.run([sys.executable, str(hook)],
                         input=json.dumps({"tool_name": "Bash",
                                           "tool_input": {"cmd": "cat .env"}}),
                         capture_output=True, text=True)
    assert bad.returncode == 2
    good = subprocess.run([sys.executable, str(hook)],
                          input=json.dumps({"tool_name": "Bash",
                                            "tool_input": {"cmd": "ls"}}),
                          capture_output=True, text=True)
    assert good.returncode == 0


def test_build_verify_blocks_on_failure():
    ok = build_verify([{"name": "true", "command": [sys.executable, "-c", "pass"]}])
    assert ok["done_allowed"]
    bad = build_verify([{"name": "false",
                         "command": [sys.executable, "-c", "raise SystemExit(1)"]}])
    assert not bad["done_allowed"]  # mutation bites
    manual = build_verify([{"name": "receipt", "evidence": ""}])
    assert not manual["done_allowed"]


def test_single_lead_policy():
    good = [{"agent": "mira", "mode": "lead", "files": ["a.py"]},
            {"agent": "scout", "mode": "read_only", "files": []}]
    assert validate_delegation(good)["ok"]
    parallel = [{"agent": "mira", "mode": "lead", "files": ["a.py"]},
                {"agent": "peer", "mode": "writer", "files": ["a.py"]}]
    assert not validate_delegation(parallel)["ok"]


def test_router_ablation_runs():
    router = (HERE / "AGENTS_ROUTER.md").read_text()
    warehouse = Path.home().joinpath("AGENTS.md").read_text()
    result = router_ablation(router, warehouse)
    assert result["router_bytes"] < result["warehouse_bytes"] // 5
    assert result["router_coverage"] >= 8
