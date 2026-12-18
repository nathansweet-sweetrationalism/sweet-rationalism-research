import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem positive_product_ambiguity (k c : ℚ) (hk : 0<k) :
    (2*k)*(c/2)=k*c ∧ 2*k≠k := by
  exact ⟨by ring,by intro h; linarith⟩

-- L71: when the required-reactions characterization applies, adding permissions preserves admissibility.
-- The characterization must first be shown to match the physical catalyst network.

#print axioms positive_product_ambiguity
end SweetBrashReadable
