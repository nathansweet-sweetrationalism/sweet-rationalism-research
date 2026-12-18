import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.

def step (i : Nat) (z : Nat × Nat) : Nat × Nat :=
  let (a,b) := z
  if i=0 then (if 0<a ∧ 0<b then (a+1,b-1) else z)
  else if i=1 then (if 2≤a then (a-1,b+1) else z)
  else if i=2 then (if 0<a ∧ 0<b then (a-1,b+1) else z) else z

theorem log_reciprocal_bridge (x : ℝ) (hx : 0<x)
    (hlog : Real.log (1/(1+x)) < 1/(1+x)-1) :
    x/(1+x) < Real.log (1+x) := by
  have h : 1+x ≠ 0 := by positivity
  rw [Real.log_div (by norm_num) h, Real.log_one, zero_sub] at hlog
  have he : 1/(1+x)-1 = - (x/(1+x)) := by field_simp [h] <;> ring
  rw [he] at hlog; linarith

-- L38 / L14: actually connect the derivative to the expression, with x>0.

#print axioms log_reciprocal_bridge
end SweetBrashAdversarial
