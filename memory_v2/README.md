# Mira local RCC memory mirror
Evidence-first SQLite mirror of RCC setup. Local only, no external sends.
Layers: immutable events + paragraph chunks (FTS5), bi-temporal facts
(valid_at/invalid_at/expired_at/created_at, qualifiers, modality, confidence,
status, superseded_by, evidence_ids, provenance), resident core pointers,
procedural skills registry, consolidation proposals (reversible, proposed only),
eval_runs golden-50.
Rebuild: `python3 import_rcc.py` (deletes and rebuilds rcc_memory.sqlite3).
Search: `from rcc_memory import connect,search; search(connect(),'Levin ingress probation')`
Fences: keyword-hit proxy not answer correctness; golden set Mira-authored
home-field bias; chunking differs from BM25 baseline (larger paragraphs), so
scores are not directly comparable; facts curated from RCC records.
Loss condition: demote to advisory if blind peer queries do not beat
Recall@5 0.84 / qualifier fidelity 0.67 baseline.

## Memory v2 (2026-12-21)
memory_v2.py: immutable hash-chained episodic log (update/delete
triggers, tombstones), derived FTS5 + hashing-vector + exact RRF,
bi-temporal qualifier claims/graph with exact-span quote gate and
authority capped by weakest evidence origin, observational cache,
procedural success/failure, prospective fire-once intentions,
read-only agentic SQL, audit log, frozen eval with hash holdout.
Import: 200 episodes, 2305 chunks, 14 claims, 50 procedures,
idempotent reimport, chain verified. Frozen golden-50: v2 0.94 /
0.846 vs v1 arm 0.98 / 0.897, holdout v2 1.00 / 0.833 vs v1 1.00 /
0.889. V1 search stays default; v2 is authority/provenance/
prospective layer until blind peer queries beat v1. Fences: hashing
embeddings lexical proxy; retrieval-seeded claim evidence weaker
than curated; golden set Mira-authored.
Run: `python3 memory_v2.py` (import, chain, eval, counts).
