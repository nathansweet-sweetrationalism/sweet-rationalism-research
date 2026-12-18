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

theorem efficiency_has_derivative (x : ℝ) (hx : 0<x) :
    HasDerivAt (fun t : ℝ => Real.log (1+t)/t)
      ((x/(1+x)-Real.log (1+x))/x^2) x := by
  have h := (((hasDerivAt_id' x).const_add 1).log (by dsimp; positivity)).div (hasDerivAt_id' x) hx.ne'
  convert h using 1 <;> ring

-- L39 / L15: equal observational pairs yet different intervention outcomes.

#print axioms efficiency_has_derivative
end SweetBrashAdversarial
