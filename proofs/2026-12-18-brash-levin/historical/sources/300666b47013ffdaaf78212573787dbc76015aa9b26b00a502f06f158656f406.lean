import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.


theorem factorization_image_unique {α β : Type*} (H : α → β) (F : α → α)
    (T U : β → β) (hT : ∀ x, T (H x) = H (F x))
    (hU : ∀ x, U (H x) = H (F x)) : ∀ x, T (H x) = U (H x) := by
  intro x; rw [hT x, hU x]

-- L26 / L02: probability normalization and nonnegativity are separate from row equality.

#print axioms factorization_image_unique
end SweetBrashAdversarial
