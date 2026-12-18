import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem no_all_positive_change (a b c : ℝ) (h : a+b+2*c=0) :
    ¬ (0<a ∧ 0<b ∧ 0<c) := by rintro ⟨ha,hb,hc⟩; linarith

-- L56: any preserved scalar observable remains preserved under a finite intervention word.

#print axioms no_all_positive_change
end SweetBrashReadable
