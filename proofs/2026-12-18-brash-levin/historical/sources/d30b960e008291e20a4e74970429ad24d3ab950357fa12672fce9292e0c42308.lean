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

theorem half_atwood (m₁ m₂ g a T : ℝ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (h₁ : T = m₁*a) (h₂ : T = m₂*(g-a)) :
    a = m₂*g/(m₁+m₂) ∧ T = m₁*m₂*g/(m₁+m₂) := by
  have hn : m₁+m₂ ≠ 0 := by positivity
  have he : a*(m₁+m₂)=m₂*g := by nlinarith [h₁,h₂]
  have ha : a = m₂*g/(m₁+m₂) := (eq_div_iff hn).2 he
  refine ⟨ha, ?_⟩
  rw [h₁,ha]
  ring

-- L11: Schneider derivative numerator strictly negative; derivative and monotonicity
-- must also be formalized independently, not assumed from this lemma alone.

#print axioms half_atwood
end SweetBrash
