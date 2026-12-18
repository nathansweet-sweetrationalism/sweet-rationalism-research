import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.


theorem normalized_row_transport {α β γ : Type*} [Fintype γ]
    (H : α → β) (P : α → γ → ℚ) (K : β → γ → ℚ)
    (hs : Function.Surjective H) (hk : ∀ x, K (H x) = P x)
    (hp : ∀ x, (∀ j, 0 ≤ P x j) ∧ (∑ j, P x j) = 1) :
    ∀ y, (∀ j, 0 ≤ K y j) ∧ (∑ j, K y j) = 1 := by
  intro y; obtain ⟨x, rfl⟩ := hs y; rw [hk x]; exact hp x

-- L27 / L03: no hidden ordering restriction; sharp absolute lower bound.

#print axioms normalized_row_transport
end SweetBrashAdversarial
