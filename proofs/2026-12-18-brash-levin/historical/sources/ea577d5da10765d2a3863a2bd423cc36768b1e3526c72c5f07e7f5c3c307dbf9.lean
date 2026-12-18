import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem reciprocal_log_bound (x : ℝ) (hx : 0<x) :
    x/(1+x) < Real.log (1+x) := by
  have hp : 0 < 1+x := by positivity
  have he : 1/(1+x) < (1:ℝ) := (div_lt_iff₀ hp).2 (by linarith)
  have h := Real.log_lt_sub_one_of_pos (by positivity : 0 < 1/(1+x)) (ne_of_lt he)
  rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt hp), Real.log_one, zero_sub] at h
  have ht : 1/(1+x)-1 = -(x/(1+x)) := by field_simp [ne_of_gt hp] <;> ring
  rw [ht] at h
  linarith

-- L62: if a strict logarithmic lower bound holds, the specified efficiency expression is negative.
-- Separates sign from actual derivative and global monotonicity.

#print axioms reciprocal_log_bound
end SweetBrashReadable
