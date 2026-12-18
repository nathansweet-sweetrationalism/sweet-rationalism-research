import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem three_point_radius (p q s r : ℝ) (h : p+q+s=1)
    (hp : 1-p≤r) (hq : 1-q≤r) (hs : 1-s≤r) : (2/3 : ℝ)≤r := by linarith

-- L66: cycle telescoping exposes external budget, not physical sufficiency.

#print axioms three_point_radius
end SweetBrashReadable
