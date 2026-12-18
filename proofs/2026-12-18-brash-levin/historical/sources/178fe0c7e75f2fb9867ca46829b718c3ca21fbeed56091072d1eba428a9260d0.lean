import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.

def enabled1 (a b : Nat) : Prop := 1 ≤ a ∧ 1 ≤ b
def fire1 (z : Nat × Nat) : Nat × Nat :=
  if z.1 = 0 ∨ z.2 = 0 then z else (z.1+1,z.2-1)
def run1 : Nat → Nat × Nat → Nat × Nat
  | 0,z => z
  | n+1,z => run1 n (fire1 z)

theorem schneider_numerator (x : ℝ) (hx : 0 < x) :
    x/(1+x)-Real.log (1+x) < 0 := by
  have h₁ : x/(1+x) < 2*x/(x+2) := by
    apply (div_lt_div_iff₀ (by positivity : 0 < 1+x) (by positivity : 0 < x+2)).2
    nlinarith [sq_pos_of_pos hx]
  have h₂ := Real.lt_log_one_add_of_pos hx
  linarith

#print axioms schneider_numerator
end SweetBrash
