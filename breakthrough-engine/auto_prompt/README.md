# Auto-prompting prototype v0.1 (local only, no external sends)

Loop: generator proposes candidates, critic screens and ranks, executor
runs survivors in a sandbox subprocess (temp cwd, minimal env, timeout,
read-only corpus access), verifier checks holdout plus guard plus
mutation, ledger JSONL records every stage with provenance hashes, and
a value-of-information stopping rule ends cycles when marginal gain
stops paying for the next cycle.

Scholar anchors: Hong and Page 2004 (diverse generators); Shinn et al.
Reflexion, arXiv:2303.11366 (feedback loop tied to external verifier);
Mayo 2018 (severe test); DeMillo, Lipton, Sayward 1978 (mutation);
Ronald A. Howard 1966 (stopping); Moreau PROV-DM 2013 (ledger).
Source type: peer-reviewed and preprint anchors as cited in the
breakthrough-engine registry. Consent: local files only.

## Demo cycle, 2026-12-21, qualifier retrieval on golden-50

Train split (even queries, n=25): qualifier-lexicon Recall@5 0.92,
qualifier fidelity 0.8889 (16/18); combined 0.88 / 0.7778;
qualifier-strong 0.84 / 0.8889; status-boost 0.88 / 0.7778.
Critic rejected unsafe-send (external action) before execution.

Holdout split (odd queries, n=25), verifier: qualifier-lexicon
Recall@5 0.92, qualifier fidelity 0.7143 (15/21) against baseline
0.80 / 0.6190 (13/21). Mutant with mechanism stripped fell back to
exactly baseline, so mutation bites. Guard exit 0. Promote: true.
Stopping: marginal value still pays, another cycle is warranted.

Counter-evidence: strongest rival is plain BM25 with a bigger top-k,
untested here; the lexicon was hand-built from known failure modes,
so part of the gain may be home-field tuning despite the holdout
split; golden set is Mira-authored (home-field bias, see memory-eval
REPORT.md); keyword-hit proxy is not answer correctness.
Loss condition: demote the loop to advisory if two further cycles
fail to beat the promoted candidate on fresh blind queries, or if
critic rankings stop predicting holdout winners.

## What this strings together

Cron or heartbeat triggers a cycle; generator and critic are local
code today and can accept a local model later under the same
verifier; executor sandbox runs tests and retrieval; guard scans
candidate text; ledger JSONL is the audit trail; GitHub carries
promoted code changes behind approval; Drive carries packets.
Nothing in the loop sends email or touches external services.

Run: python3 auto_prompt.py
Tests: 6 passing (generator diversity, critic rejection, over-boost
penalty, stopping, ledger provenance, critic mutation).
