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

theorem equal_likelihood {α : Type*} (p q : α → ℝ) (xs : List α)
    (h : ∀ x, p x = q x) : (xs.map p).prod = (xs.map q).prod := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [h x, ih]

-- L13: joint head outcomes do not follow from marginals alone.

#print axioms equal_likelihood
end SweetBrash
