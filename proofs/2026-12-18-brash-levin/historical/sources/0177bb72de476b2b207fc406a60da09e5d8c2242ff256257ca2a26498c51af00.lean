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

theorem symmetric_equilibrium (k d z : ℝ) (hd : 0 < d) (hz : 0 < z)
    (h : k*z/(1+z)-d*z=0) : z=k/d-1 := by
  have hden : 1+z ≠ 0 := by positivity
  have hz0 : z ≠ 0 := ne_of_gt hz
  have h' : k*z = d*z*(1+z) := by
    have hh : k*z/(1+z)=d*z := by linarith
    exact (div_eq_iff hden).mp hh
  have hh : z*(k-d*(1+z))=0 := by nlinarith
  have hk : k-d*(1+z)=0 := (mul_eq_zero.mp hh).resolve_left hz0
  apply (eq_sub_iff_add_eq).2
  apply (eq_div_iff (ne_of_gt hd)).2
  nlinarith

-- L18: identifiability witness, product cannot determine k and c independently.

#print axioms symmetric_equilibrium
end SweetBrash
