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

theorem joint_bounds (p q j : ℝ) (h₁ : 0 ≤ j) (h₂ : 0 ≤ p-j)
    (h₃ : 0 ≤ q-j) (h₄ : 0 ≤ 1-p-q+j) :
    max 0 (p+q-1) ≤ j ∧ j ≤ min p q := by
  constructor
  · exact max_le h₁ (by linarith)
  · exact le_min (by linarith) (by linarith)

#print axioms joint_bounds
end SweetBrash
