import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem plateau_identifies (a b c n : Nat) (hb : b≤n) (hc : c≤n)
    (h : a+min n b=a+min n c) : b=c := by
  rw [min_eq_right hb,min_eq_right hc] at h
  omega

-- L60: reduced force balance with measured friction/load included.

#print axioms plateau_identifies
end SweetBrashReadable
