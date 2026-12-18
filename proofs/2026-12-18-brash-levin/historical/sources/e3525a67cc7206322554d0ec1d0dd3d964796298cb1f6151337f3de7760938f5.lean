import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem positive_requires_gain (k d z : ℝ) (hd : 0<d) (hz : 0<z)
    (h : k=d*(1+z)) : d<k := by nlinarith [mul_pos hd hz]

-- L70: concrete distinct positive parameter pair with identical product observation.

#print axioms positive_requires_gain
end SweetBrashReadable
