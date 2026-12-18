import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.


theorem stochastic_row_factorization {α β γ : Type*} (H : α → β)
    (P : α → γ → ℚ) (hs : Function.Surjective H) :
    (∃ K : β → γ → ℚ, ∀ x, K (H x) = P x) ↔
    (∀ x y, H x = H y → P x = P y) := by
  constructor
  · rintro ⟨K, hk⟩ x y h
    calc
      P x = K (H x) := (hk x).symm
      _ = K (H y) := congrArg K h
      _ = P y := hk y
  · intro h
    classical
    let rep : β → α := fun y => Classical.choose (hs y)
    have hr : ∀ y, H (rep y) = y := fun y => Classical.choose_spec (hs y)
    refine ⟨fun y => P (rep y), ?_⟩
    intro x
    exact h (rep (H x)) x (hr (H x))

-- L03/L04: sharp worst-case error for aggregating two scalar probabilities.

#print axioms stochastic_row_factorization
end SweetBrash
