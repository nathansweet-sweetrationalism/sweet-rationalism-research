# Coding-agent harness upgrades, 2026-12-21

What this demo exercises, not what it proves. December 2026 research
report: research_notes/coding-agent-improvement-december-2026-20261221-0542/report.md
(index-read; evidence tiers kept; vendor and preprint numbers are
directional until replicated on Mira workload).

Implemented:
- AGENTS router ablation arm: AGENTS_ROUTER.md, 45 lines, 2,353 bytes
  against warehouse ~/AGENTS.md 277 lines, 42,680 bytes. Fixture
  coverage router 10/10, warehouse 7/10, byte ratio 0.0551.
  Fence: fixtures Mira-authored, keyword proxy, home-field. Warehouse
  preserved untouched except a dated router pointer. Promotion of
  router to resident requires blind peer replay beating warehouse on
  rule recall and next-action change, not coverage alone.
- Three curated skills only, resident triggers:
  mira-build-verify, mira-trace-regression, mira-ace-delta-quarantine
  in ~/workspace/custom-skills/. SkillsBench arXiv:2602.12670
  peer-reviewed: curated plus 16.6pp, self-generated minus 8 to 11pp,
  2 to 3 skills best. These three are eval-gated by harness tests;
  a fourth resident skill needs its own ablation win.
- Build-verify checklist gate: harness.build_verify, failing command
  blocks done, receipt read by hooks/stop_gate.py.
- Single lead, read-only subagents: validate_delegation refuses
  parallel shared writes. Subagents for search, log digestion,
  fresh-context review only.
- Tool budget: cap calls, warn at 75 percent, elide stale output
  before summarizing.
- Trace regression: hash-chained JSONL trace log, tamper breaks
  chain; labelled failures become regression cases checked before
  reuse. Seed cases from real December failures.
- ACE delta quarantine: ADD-only playbook proposals with provenance,
  scope, expiry; untrusted origin refused; promotion needs eval
  receipt; harmful outcomes demote. ACE arXiv:2510.04618 ICLR 2026,
  plus provenance and expiry ACE lacks.
- Hooks enforce must-or-forbidden: pre_tool_guard.py denies secret paths,
  destructive delete, pipe-to-shell, metadata endpoint, exit 2.
  settings.snippet.json shows Claude Code wiring; not installed into
  any live runtime settings by this packet.

Tests: tests/run_tests.py, 10 passed, mutation probes included
(trace tamper, failing build check, promotion without receipt).

Loss conditions: router demoted if blind replay shows worse rule
recall or next-action change than warehouse; any skill invoked under
30 percent when relevant or negative on 15 percent of tasks gets
rewritten or deleted; subagent tokens over 1.5x without gain returns
to single-agent only; ACE delta promoted without receipt, or
untrusted origin entering playbook, freezes writes; hook false-deny
blocking legitimate work twice in a week narrows patterns; trace
regression case that never fires across two review windows is
demoted to advisory. Success gain under 2pp with cost up over
15 percent removes the component, whatever the benchmark said.
