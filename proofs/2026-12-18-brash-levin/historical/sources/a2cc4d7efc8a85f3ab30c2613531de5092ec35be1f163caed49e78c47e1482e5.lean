import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem measurement_gap (a b A B e f q r : ℝ)
    (ha : |a-A| ≤ e) (hb : |b-B| ≤ f)
    (hqa : |q-a| ≤ r) (hqb : |q-b| ≤ r) : B-A-e-f ≤ 2*r := by
  linarith [(abs_le.mp ha).2,(abs_le.mp hb).1,(abs_le.mp hqa).2,(abs_le.mp hqb).1]

-- L54: productivity region in dimensionless flow ratio.

#print axioms measurement_gap
end SweetBrashReadable
