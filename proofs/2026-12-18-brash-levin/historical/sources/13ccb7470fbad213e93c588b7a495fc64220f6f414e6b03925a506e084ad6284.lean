import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem zero_dissipation_stationary (y z : ℝ) (h : -2*y^2=0) (hd : -2*y+z=0) :
    y=0 ∧ z=0 := by
  have hsq : y*y=0 := by nlinarith
  have hy : y=0 := (mul_eq_zero.mp hsq).elim id id
  exact ⟨hy,by linarith⟩

-- L69: a positive equilibrium's balance necessarily exceeds loss (reduced equation).

#print axioms zero_dissipation_stationary
end SweetBrashReadable
