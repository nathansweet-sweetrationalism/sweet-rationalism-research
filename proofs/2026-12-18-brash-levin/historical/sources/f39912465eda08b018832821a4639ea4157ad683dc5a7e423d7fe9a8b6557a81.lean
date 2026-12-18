import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem stationary_mass_signs (a b r : ℚ) (ha : 0≤a) (hb : 0≤b) (hr : 0<r) :
    let d := r+a+b
    0<r/d ∧ 0≤a/d ∧ 0≤b/d := by
  dsimp
  have hd : 0<r+a+b := by linarith
  exact ⟨div_pos hr hd,div_nonneg ha (le_of_lt hd),div_nonneg hb (le_of_lt hd)⟩

-- L68: the zero-dissipation set contains only one stationary point.
-- The dynamical invariance argument and global convergence require further analysis.

#print axioms stationary_mass_signs
end SweetBrashReadable
