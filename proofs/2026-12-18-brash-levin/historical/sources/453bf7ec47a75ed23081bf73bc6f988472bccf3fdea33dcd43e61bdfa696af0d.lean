import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem error_triangle (a b q r : ℝ) (ha : |q-a| ≤ r) (hb : |q-b| ≤ r) :
    |a-b| ≤ 2*r := by
  have ha' := abs_le.mp ha
  have hb' := abs_le.mp hb
  exact abs_le.mpr ⟨by linarith [ha'.1,hb'.2], by linarith [ha'.2,hb'.1]⟩

-- L52: exact feasible prediction interval for ordered endpoints.

#print axioms error_triangle
end SweetBrashReadable
