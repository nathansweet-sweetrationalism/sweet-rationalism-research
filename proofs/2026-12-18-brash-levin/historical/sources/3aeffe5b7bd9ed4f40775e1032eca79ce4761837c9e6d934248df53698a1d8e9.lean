import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem radius_interval (a b q r : ℝ) (hab : a ≤ b) :
    (|q-a| ≤ r ∧ |q-b| ≤ r) ↔ (b-r ≤ q ∧ q ≤ a+r) := by
  constructor
  · rintro ⟨ha,hb⟩
    exact ⟨by linarith [(abs_le.mp hb).1], by linarith [(abs_le.mp ha).2]⟩
  · rintro ⟨hl,hu⟩
    exact ⟨abs_le.mpr ⟨by linarith,by linarith⟩,
      abs_le.mpr ⟨by linarith,by linarith⟩⟩

-- L53: measurement uncertainty subtracts from guaranteed separation.

#print axioms radius_interval
end SweetBrashReadable
