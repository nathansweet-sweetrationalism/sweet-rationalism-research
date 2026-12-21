#!/usr/bin/env python3
"""Verbatim recall + qualifier test for the framework deposit.

For each index entry: exact phrase must occur at the recorded line in
the recorded source, file and phrase hashes must match, and required
qualifier context must occur within 1200 chars of the phrase.
Mutation: altering one word of a phrase must fail exact recall.
"""
import hashlib, json
from pathlib import Path

HERE = Path(__file__).parent
BASE = Path.home() / "workspace/your_files/Nathan's Frameworks"
doc = json.loads((HERE / "verbatim_deposit_index.json").read_text())

passed = 0
for e in doc["entries"]:
    p = BASE / e["source_file"]
    text = p.read_text(errors="ignore")
    assert hashlib.sha256(p.read_bytes()).hexdigest() == e["source_sha256"], e["id"]
    assert hashlib.sha256(e["exact_phrase"].encode()).hexdigest() == e["phrase_sha256"], e["id"]
    i = text.index(e["exact_phrase"])
    line = text[:i].count("\n") + 1
    assert line == e["line"], (e["id"], line, e["line"])
    window = text[max(0, i - 600): i + 1200]
    for q in e["qualifier_context_required"]:
        assert q in window, (e["id"], q)
    passed += 1
    print("PASS", e["id"], e["source_file"], e["line"],
          "qualifiers", len(e["qualifier_context_required"]))

mutant = doc["entries"][0]["exact_phrase"].replace("earn", "deserve")
src = (BASE / doc["entries"][0]["source_file"]).read_text(errors="ignore")
assert mutant not in src, "mutation must fail exact recall"
print(f"verbatim_recall {passed}/{len(doc['entries'])} mutation bites")
print("archive_files", doc["archive_files"], "archive_bytes", doc["archive_bytes"])
