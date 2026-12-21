import json, sys, tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent.parent))
from auto_prompt import (hong_page_candidate_generator, shinn_reflexion_critic,
                         howard_voi_stopping, moreau_prov_ledger_append)

def test_generator_diverse():
    ids = [c["id"] for c in hong_page_candidate_generator("t")]
    assert len(ids) == len(set(ids)) >= 6

def test_critic_rejects_external_send():
    acc, rej = shinn_reflexion_critic(hong_page_candidate_generator("t"))
    assert any(c["id"] == "unsafe-send" for c in rej)
    assert all(c["id"] != "unsafe-send" for c in acc)

def test_critic_penalizes_overboost():
    acc, _ = shinn_reflexion_critic(hong_page_candidate_generator("t"),
                                    budget=10)
    gains = {c["id"]: c["expected_gain"] for c in acc}
    assert gains["combined"] > gains["qualifier-strong"]

def test_stopping_marginal_value():
    assert howard_voi_stopping([0.67])[0] is False
    assert howard_voi_stopping([0.67, 0.671])[0] is True
    assert howard_voi_stopping([0.67, 0.75])[0] is False

def test_ledger_jsonl_provenance():
    with tempfile.TemporaryDirectory() as td:
        led = Path(td) / "ledger.jsonl"
        row = moreau_prov_ledger_append("test", {"x": 1}, led)
        lines = led.read_text().strip().splitlines()
        assert len(lines) == 1
        parsed = json.loads(lines[0])
        assert parsed["stage"] == "test" and parsed["sha256"] == row["sha256"]

def test_mutation_of_critic_bites():
    # Mutant critic that accepts everything must be caught by the
    # unsafe-send expectation above; here we assert the real critic
    # differs from the mutant on the unsafe candidate.
    cands = hong_page_candidate_generator("t")
    mutant_accepted = cands  # accept-all mutant
    acc, _ = shinn_reflexion_critic(cands, budget=10)
    assert len(acc) < len(mutant_accepted)
