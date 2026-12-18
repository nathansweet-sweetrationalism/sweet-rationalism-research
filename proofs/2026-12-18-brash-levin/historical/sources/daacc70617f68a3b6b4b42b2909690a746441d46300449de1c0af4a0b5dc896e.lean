import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem productivity_ratio (u v : ℝ) (hu : 0<u) :
    (0 < -u+2*v ∧ 0 < u-v) ↔ (1/2 < v/u ∧ v/u < 1) := by
  constructor
  · rintro ⟨h1,h2⟩
    exact ⟨(lt_div_iff₀ hu).2 (by linarith), (div_lt_iff₀ hu).2 (by linarith)⟩
  · rintro ⟨h1,h2⟩
    have h3 := (lt_div_iff₀ hu).1 h1
    have h4 := (div_lt_iff₀ hu).1 h2
    exact ⟨by linarith,by linarith⟩

-- L55: a positive conservation weight excludes strictly positive change in every coordinate.

#print axioms productivity_ratio
end SweetBrashReadable
