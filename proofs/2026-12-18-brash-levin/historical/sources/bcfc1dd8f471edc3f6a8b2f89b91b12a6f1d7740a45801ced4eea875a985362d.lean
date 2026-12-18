import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem required_pair_monotone {R : Type*} (req m a b : Set R)
    (h : req ⊆ m ∧ m ⊆ a) (hab : a ⊆ b) : req ⊆ m ∧ m ⊆ b := by
  exact ⟨h.1, h.2.trans hab⟩

-- L72: two synchronous rounds of presence-only mandatory-catalyst expansion.
-- Food a,b always present, all catalyst assignments allowed, no depletion.

#print axioms required_pair_monotone
end SweetBrashReadable
