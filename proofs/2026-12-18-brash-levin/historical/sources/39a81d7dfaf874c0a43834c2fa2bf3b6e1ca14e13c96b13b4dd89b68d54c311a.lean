import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem independence_feasible (p q : ℝ) (hp0 : 0≤p) (hp1 : p≤1)
    (hq0 : 0≤q) (hq1 : q≤1) : max 0 (p+q-1) ≤ p*q ∧ p*q ≤ min p q := by
  constructor
  · exact max_le (mul_nonneg hp0 hq0) (by nlinarith [mul_nonneg (sub_nonneg.mpr hp1) (sub_nonneg.mpr hq1)])
  · exact le_min (by nlinarith [mul_nonneg hp0 (sub_nonneg.mpr hq1)])
      (by nlinarith [mul_nonneg hq0 (sub_nonneg.mpr hp1)])

-- L65: sharp lower radius for the three distinct deterministic categorical outcomes.

#print axioms independence_feasible
end SweetBrashReadable
