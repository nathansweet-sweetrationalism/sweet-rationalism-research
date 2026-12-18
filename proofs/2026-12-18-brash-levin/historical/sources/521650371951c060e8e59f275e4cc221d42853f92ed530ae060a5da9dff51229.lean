import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.


theorem forward_factorization {α β : Type*} (H : α → β) (F : α → α)
    (hs : Function.Surjective H) :
    (∃ T : β → β, ∀ x, T (H x) = H (F x)) ↔
    (∀ x y, H x = H y → H (F x) = H (F y)) := by
  constructor
  · rintro ⟨T, hT⟩ x y h
    calc
      H (F x) = T (H x) := (hT x).symm
      _ = T (H y) := congrArg T h
      _ = H (F y) := hT y
  · intro h
    classical
    let rep : β → α := fun y => Classical.choose (hs y)
    have hr : ∀ y, H (rep y) = y := fun y => Classical.choose_spec (hs y)
    refine ⟨fun y => H (F (rep y)), ?_⟩
    intro x
    exact h (rep (H x)) x (hr (H x))

-- L02: same necessary/sufficient condition for already-aggregated outcome rows.
-- Nonnegativity and normalization are separate obligations for a probability kernel.

#print axioms forward_factorization
end SweetBrash
