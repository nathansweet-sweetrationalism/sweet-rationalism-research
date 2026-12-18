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

theorem wound_stationary (a b r : ℚ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hr : 0 < r) :
    let pB := r/(r+a+b)
    let pH := a/(r+a+b)
    let pT := b/(r+a+b)
    pB+pH+pT=1 ∧ a*pB=r*pH ∧ b*pB=r*pT := by
  dsimp
  have hn : r+a+b ≠ 0 := by positivity
  constructor
  · field_simp [hn] <;> ring
  · constructor <;> ring

-- L16: integral control equilibrium under explicitly stated equations.

#print axioms wound_stationary
end SweetBrash
