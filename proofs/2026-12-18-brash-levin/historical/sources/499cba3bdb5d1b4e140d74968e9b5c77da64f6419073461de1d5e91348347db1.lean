import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.


theorem minimax_lower (a b q : ℝ) : (b-a)/2 ≤ max |q-a| |q-b| := by
  have h₁ : q-a ≤ max |q-a| |q-b| := (le_abs_self (q-a)).trans (le_max_left _ _)
  have h₂ : b-q ≤ max |q-a| |q-b| := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
  linarith

#print axioms minimax_lower
end SweetBrash
