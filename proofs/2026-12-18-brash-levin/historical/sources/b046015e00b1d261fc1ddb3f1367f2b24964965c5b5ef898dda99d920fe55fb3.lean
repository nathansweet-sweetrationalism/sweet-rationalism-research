import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem loaded_atwood_balance (m n g a T f : ℝ)
    (h1 : T-f=m*a) (h2 : n*g-T=n*a) : (m+n)*a=n*g-f := by nlinarith

-- L61: the strict logarithmic inequality follows from the tangent bound at reciprocal.

#print axioms loaded_atwood_balance
end SweetBrashReadable
