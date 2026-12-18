import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem efficiency_sign_bridge (x l : ℝ) (hx : 0<x) (hl : x/(1+x)<l) :
    (x/(1+x)-l)/x^2 < 0 := by
  exact div_neg_of_neg_of_pos (sub_neg.mpr hl) (by positivity)

-- L63: distinct likelihood factors distinguish products only if remaining factor is nonzero.

#print axioms efficiency_sign_bridge
end SweetBrashReadable
