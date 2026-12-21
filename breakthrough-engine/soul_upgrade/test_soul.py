#!/usr/bin/env python3
"""Structural regression for Mira SOUL.md candidate vs old.

Checks presence of decision-changing structure, not truth. Behavioral
arm results are scored separately in EVAL.md. Mutation probe: removing
Predictive Models or Loss condition must fail.
"""
import sys
from pathlib import Path

REQUIRED = [
    "## Core Truths", "## Predictive Models", "## Boundaries",
    "## Vibe", "## Avoid", "## Wren Irregular", "## Continuity",
    "Self:", "Other:", "World:", "Bad:", "Good:",
    "sunset", "Loss condition", "evidence outranks",
    "receipts outrank", "silence as consent",
]
FORBIDDEN = ["\u2014"]  # em dash, programme rule


def check(text):
    low = text.lower()
    missing = [r for r in REQUIRED if r.lower() not in low]
    forbidden = [f for f in FORBIDDEN if f in text]
    size_ok = len(text.encode()) <= 5200
    return {"missing": missing, "forbidden": forbidden,
            "bytes": len(text.encode()), "size_ok": size_ok,
            "pass": not missing and not forbidden and size_ok}


if __name__ == "__main__":
    for p in sys.argv[1:]:
        r = check(Path(p).read_text())
        print(p, r)
    cand = Path(sys.argv[-1]).read_text()
    mutant = cand.replace("## Predictive Models", "## Notes").replace(
        "Loss condition", "Note")
    m = check(mutant)
    print("mutation_stripped_predictive_and_loss:", m)
    assert not m["pass"], "mutation must fail"
    print("mutation bites")
