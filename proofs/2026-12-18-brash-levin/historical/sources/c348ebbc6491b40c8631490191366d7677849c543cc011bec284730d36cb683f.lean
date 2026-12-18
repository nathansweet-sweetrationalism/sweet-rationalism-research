import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.


theorem minimax_midpoint (a b : ℝ) (h : a ≤ b) :
    max |(a+b)/2-a| |(a+b)/2-b| = (b-a)/2 := by
  have h₁ : 0 ≤ (a+b)/2-a := by linarith
  have h₂ : (a+b)/2-b ≤ 0 := by linarith
  rw [abs_of_nonneg h₁, abs_of_nonpos h₂]
  have e₁ : (a+b)/2-a = (b-a)/2 := by ring
  have e₂ : -((a+b)/2-b) = (b-a)/2 := by ring
  rw [e₁,e₂,max_self]

#print axioms minimax_midpoint
end SweetBrash
