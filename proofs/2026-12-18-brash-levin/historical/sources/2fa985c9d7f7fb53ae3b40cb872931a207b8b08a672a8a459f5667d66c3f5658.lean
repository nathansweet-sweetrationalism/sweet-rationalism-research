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

theorem repeated_r1 (n a b : Nat) (ha : 0 < a) :
    run1 n (a,b) = (a+min n b,b-n) := by
  induction n generalizing a b with
  | zero => simp [run1]
  | succ n ih =>
    by_cases hb : b = 0
    · subst b
      have hane : a ≠ 0 := by omega
      simp [run1, fire1, hane, ih a 0 ha]
    · have hane : a ≠ 0 := by omega
      have ha' : 0 < a+1 := by omega
      simp only [run1, fire1, hane, hb, false_or, if_false]
      rw [ih (a+1) (b-1) ha']
      congr 1 <;> omega

-- L10: source mechanics, Newtonian and reduced equations agree for nonzero total mass.

#print axioms repeated_r1
end SweetBrash
