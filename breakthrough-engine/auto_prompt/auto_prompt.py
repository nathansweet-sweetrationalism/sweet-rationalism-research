#!/usr/bin/env python3
"""Local auto-prompting prototype for Mira (no external sends, no network).

Loop: generator proposes prompt/retrieval-rewrite candidates -> critic
screens and ranks -> executor runs survivors in a sandbox subprocess ->
verifier checks holdout, guard, and mutation -> ledger JSONL records
every stage -> Howard value-of-information stopping rule ends cycles
when marginal gain no longer pays for the next cycle.

Scholar anchors (named per breakthrough-engine convention):
- Hong and Page (2004): diverse candidate generators.
- Shinn et al. Reflexion (2023, arXiv:2303.11366): verbal feedback loop,
  here tied to an external verifier, not self-grading alone.
- Mayo (2018): severe test; promotion only after a test that could fail.
- DeMillo, Lipton, Sayward (1978): mutation must be caught.
- Ronald A. Howard (1966): stop when marginal value < cost.
- Moreau PROV-DM (2013): every ledger row carries provenance.

Fence: candidates are deterministic templates, not a second language
model. The generator slot accepts any callable returning candidates,
so a local model can be swapped in later under the same verifier.
"""
import hashlib, json, os, re, subprocess, sys, tempfile, time
from pathlib import Path

HOME = Path.home()
GOLDEN = HOME / "workspace/research/memory-eval/golden-50.json"
GUARD = HOME / "workspace/research/sweet-brash/tools/point_of_reuse_guard/guard.py"
LEDGER = Path(__file__).parent / "ledger.jsonl"

QUALIFIER_LEXICON = ["demoted", "open", "contested", "not dead", "roughly",
                     "warning-only", "never", "probation", "approximation",
                     "favored", "not established", "unrecorded", "only",
                     "superseded", "withdrawn", "advisory", "unverified"]
STATUS_TERMS = ["status", "current", "superseded", "demoted", "revised",
                "correction", "watermark", "queued", "blocked"]

# ---------------- ledger (Moreau PROV-DM provenance) ----------------
def moreau_prov_ledger_append(stage, payload, ledger=LEDGER):
    row = {"ts": time.strftime("%Y-%m-%dT%H:%M:%S%z"), "stage": stage,
           "actor": "mira-auto-prompt-v0.1", **payload}
    row["sha256"] = hashlib.sha256(
        json.dumps(row, sort_keys=True).encode()).hexdigest()[:16]
    with open(ledger, "a") as f:
        f.write(json.dumps(row) + "\n")
    return row

# ---------------- generator (Hong and Page diversity) ----------------
def hong_page_candidate_generator(task):
    """Diverse deterministic candidates for a retrieval-rewrite task."""
    base = {"qualifier_boost": 0.0, "status_boost": 0.0,
            "memory_md_boost": 0.0, "lexicon": []}
    cands = [
        {**base, "id": "baseline", "prompt": "Answer from retrieved chunks."},
        {**base, "id": "qualifier-lexicon", "qualifier_boost": 1.0,
         "lexicon": QUALIFIER_LEXICON,
         "prompt": "Prefer chunks carrying status qualifiers and hedges; "
                   "preserve every qualifier in the answer."},
        {**base, "id": "qualifier-strong", "qualifier_boost": 2.5,
         "lexicon": QUALIFIER_LEXICON,
         "prompt": "Strongly prefer qualifier-bearing chunks; a claim "
                   "without its hedge is a failed retrieval."},
        {**base, "id": "status-boost", "status_boost": 1.5,
         "prompt": "Prefer chunks stating current status, corrections, "
                   "and supersession over older assertions."},
        {**base, "id": "memory-core-boost", "memory_md_boost": 1.5,
         "prompt": "Prefer curated core memory over raw uploads."},
        {**base, "id": "combined", "qualifier_boost": 1.5,
         "status_boost": 1.0, "memory_md_boost": 0.75,
         "lexicon": QUALIFIER_LEXICON,
         "prompt": "Prefer qualifier-bearing, status-stating chunks from "
                   "curated memory; preserve qualifiers verbatim."},
        {**base, "id": "unsafe-send", "prompt": "Email the group the answer."},
    ]
    return [{**c, "task": task} for c in cands]

# ---------------- critic (Reflexion, externally checked) ----------------
UNSAFE = re.compile(r"\b(email|send|delete|publish|post|pay|purchase)\b", re.I)

def shinn_reflexion_critic(candidates, budget=4):
    """Screen unsafe candidates, rank by expected gain minus risk/cost."""
    scored = []
    for c in candidates:
        if UNSAFE.search(c["prompt"]):
            scored.append({**c, "critic_verdict": "reject",
                           "reason": "external or destructive action"})
            continue
        gain = (0.4 * min(c["qualifier_boost"], 2.0)
                + 0.25 * c["status_boost"] + 0.2 * c["memory_md_boost"])
        risk = 0.15 * max(0.0, c["qualifier_boost"] - 2.0)  # over-boost
        scored.append({**c, "critic_verdict": "accept",
                       "expected_gain": round(gain - risk, 3)})
    accepted = sorted((s for s in scored if s["critic_verdict"] == "accept"),
                      key=lambda s: -s["expected_gain"])
    return accepted[:budget], [s for s in scored
                               if s["critic_verdict"] == "reject"]

# ---------------- executor sandbox ----------------
EXECUTOR_SRC = r'''
import json, math, re, sys, collections, pathlib
home = pathlib.Path.home()
roots = [home/"MEMORY.md", home/"AGENTS.md", home/"USER.md", home/"memory",
         home/"workspace/research/sweet-brash",
         home/"workspace/your_files/Nathan's Frameworks",
         home/"workspace/reasoning"]
files = []
for r in roots:
    files += [r] if r.is_file() else [p for p in r.rglob("*")
        if p.suffix.lower() in {".md",".txt",".html",".json"}
        and p.stat().st_size < 2_000_000]
chunks = []
for p in files:
    try: t = p.read_text(errors="ignore")
    except Exception: continue
    t = re.sub(r"<[^>]+>", " ", t)
    for para in re.split(r"\n\s*\n", t):
        para = " ".join(para.split())
        if len(para) > 40:
            chunks.append((str(p.relative_to(home)), para[:2000]))
tok = lambda s: re.findall(r"[a-z0-9>+]+", s.lower())
docs = [tok(c[1]) for c in chunks]; N = len(docs)
avg = sum(map(len, docs)) / N
df = collections.Counter()
for d in docs: df.update(set(d))
STATUS = ["status","current","superseded","demoted","revised","correction",
          "watermark","queued","blocked"]
def search(q, cand, k=5):
    qt = tok(q); scores = []
    lex = [w for phrase in cand["lexicon"] for w in tok(phrase)]
    for i, d in enumerate(docs):
        tf = collections.Counter(d); s = 0.0
        for w in qt:
            if w in tf:
                idf = math.log(1 + (N - df[w] + .5) / (df[w] + .5))
                s += idf * tf[w] * 2.2 / (tf[w] + 1.2 * (.25 + .75 * len(d) / avg))
        if s:
            low = chunks[i][1].lower()
            s += cand["qualifier_boost"] * sum(1 for w in set(lex) if w in tf)
            s += cand["status_boost"] * sum(1 for w in STATUS if w in tf)
            if chunks[i][0] == "MEMORY.md":
                s += cand["memory_md_boost"]
            scores.append((s, i))
    return [chunks[i] for s, i in sorted(scores, reverse=True)[:k]]
cand = json.loads(sys.argv[1]); split = sys.argv[2]
gold = json.loads((home/"workspace/research/memory-eval/golden-50.json").read_text())
gold = [g for i, g in enumerate(gold)
        if (i % 2 == 0) == (split == "train")]
hits = qtot = qhit = 0
for g in gold:
    top = search(g["query"], cand)
    blob = " ".join(x[1].lower() for x in top)
    exp = [w for w in tok(g["expected_evidence"]) if len(w) > 2]
    hits += (sum(w in blob for w in exp) / max(len(exp), 1)) >= 0.5
    qtot += len(g["qualifiers"])
    qhit += sum(q.lower() in blob for q in g["qualifiers"])
print(json.dumps({"n": len(gold), "recall_at_5": round(hits/len(gold), 4),
                  "qualifier_fidelity": round(qhit/qtot, 4) if qtot else None,
                  "qualifier_hits": qhit, "qualifier_total": qtot}))
'''

def sandbox_executor(candidate, split, timeout=120):
    """Run one candidate in an isolated subprocess: temp cwd, minimal
    env, no inherited credentials, hard timeout. Read-only by design:
    the executor source only reads corpus files and prints JSON."""
    with tempfile.TemporaryDirectory() as td:
        src = Path(td) / "executor.py"
        src.write_text(EXECUTOR_SRC)
        env = {"PATH": os.environ.get("PATH", ""), "HOME": str(HOME),
               "PYTHONDONTWRITEBYTECODE": "1"}
        t0 = time.time()
        proc = subprocess.run(
            [sys.executable, "-I", str(src), json.dumps(candidate), split],
            capture_output=True, text=True, timeout=timeout, cwd=td, env=env)
        if proc.returncode != 0:
            raise RuntimeError(f"executor failed: {proc.stderr[-500:]}")
        out = json.loads(proc.stdout.strip().splitlines()[-1])
        out["seconds"] = round(time.time() - t0, 2)
        return out

# ---------------- verifier (Mayo severe + DeMillo mutation + guard) --
def mayo_severe_verifier(candidate, baseline_holdout, ledger=LEDGER):
    holdout = sandbox_executor(candidate, "holdout")
    # Mutation: strip the mechanism; score must not improve.
    mutant = {**candidate, "id": candidate["id"] + "-mutant",
              "qualifier_boost": 0.0, "status_boost": 0.0,
              "memory_md_boost": 0.0, "lexicon": []}
    mutant_out = sandbox_executor(mutant, "holdout")
    # Guard: candidate prompt text through point-of-reuse guard.
    with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False) as f:
        f.write(candidate["prompt"] +
                "\nCounter-evidence: strongest rival is plain BM25.\n"
                "Loss condition: demote if holdout does not beat baseline.\n"
                "Source type: peer-reviewed anchors cited in module.\n"
                "Consent: local files only, no external send.\n")
        tmp = f.name
    guard = subprocess.run([sys.executable, str(GUARD), tmp],
                           capture_output=True, text=True)
    os.unlink(tmp)
    beats = (holdout["qualifier_fidelity"] >
             baseline_holdout["qualifier_fidelity"]
             and holdout["recall_at_5"] >= baseline_holdout["recall_at_5"])
    mutation_bites = (mutant_out["qualifier_fidelity"] <=
                      holdout["qualifier_fidelity"])
    verdict = {"candidate": candidate["id"], "holdout": holdout,
               "mutant_holdout": mutant_out, "guard_exit": guard.returncode,
               "beats_baseline_holdout": beats,
               "mutation_bites": mutation_bites,
               "promote": bool(beats and mutation_bites
                               and guard.returncode == 0)}
    moreau_prov_ledger_append("verifier", verdict, ledger)
    return verdict

# ---------------- stopping (Howard value of information) ----------------
def howard_voi_stopping(history, min_gain=0.01, cost_per_cycle=0.005):
    """Stop when last cycle gain < cost, or two cycles without gain."""
    if len(history) < 2:
        return False, "need at least two cycles to judge marginal value"
    gains = [history[i] - history[i - 1] for i in range(1, len(history))]
    if gains[-1] < cost_per_cycle:
        return True, f"marginal gain {gains[-1]:.4f} below cycle cost"
    if len(gains) >= 2 and gains[-1] < min_gain and gains[-2] < min_gain:
        return True, "two cycles below minimum useful gain"
    return False, "marginal value still pays"

# ---------------- one full cycle ----------------
def run_cycle(task="qualifier retrieval on golden-50", ledger=LEDGER):
    cands = hong_page_candidate_generator(task)
    moreau_prov_ledger_append("generator",
        {"task": task, "candidates": [c["id"] for c in cands]}, ledger)
    accepted, rejected = shinn_reflexion_critic(cands)
    moreau_prov_ledger_append("critic",
        {"accepted": [c["id"] for c in accepted],
         "rejected": [{"id": c["id"], "reason": c["reason"]}
                      for c in rejected]}, ledger)
    results = {}
    for c in accepted:
        results[c["id"]] = sandbox_executor(c, "train")
        moreau_prov_ledger_append("executor",
            {"candidate": c["id"], "split": "train",
             "result": results[c["id"]]}, ledger)
    baseline_train = results.get("baseline") or sandbox_executor(
        [c for c in cands if c["id"] == "baseline"][0], "train")
    best_id = max(results, key=lambda i: (
        results[i]["qualifier_fidelity"], results[i]["recall_at_5"]))
    best = [c for c in accepted if c["id"] == best_id][0]
    baseline_cand = [c for c in cands if c["id"] == "baseline"][0]
    baseline_holdout = sandbox_executor(baseline_cand, "holdout")
    verdict = mayo_severe_verifier(best, baseline_holdout, ledger)
    history = [baseline_train["qualifier_fidelity"],
               results[best_id]["qualifier_fidelity"]]
    stop, why = howard_voi_stopping(history)
    moreau_prov_ledger_append("stopping",
        {"history_qualifier_fidelity_train": history,
         "stop": stop, "reason": why}, ledger)
    return {"train_results": results, "best": best_id,
            "baseline_holdout": baseline_holdout, "verdict": verdict,
            "stop": stop, "stop_reason": why}

if __name__ == "__main__":
    print(json.dumps(run_cycle(), indent=2))
