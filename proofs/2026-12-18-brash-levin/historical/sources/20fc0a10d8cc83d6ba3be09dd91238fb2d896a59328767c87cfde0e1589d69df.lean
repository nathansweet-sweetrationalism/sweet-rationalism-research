import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.


theorem productive_cone (v₁ v₂ : ℝ) :
    (0 < -v₁+2*v₂ ∧ 0 < v₁-v₂) ↔ (v₁/2 < v₂ ∧ v₂ < v₁) := by
  constructor <;> rintro ⟨h₁,h₂⟩ <;> constructor <;> linarith

#print axioms productive_cone
end SweetBrash
