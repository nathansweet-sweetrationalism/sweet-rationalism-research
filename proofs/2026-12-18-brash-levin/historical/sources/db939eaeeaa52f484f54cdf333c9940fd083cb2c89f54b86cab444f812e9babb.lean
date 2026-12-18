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

theorem min_trace_discriminator (a b c : Nat) (h : b < c) :
    a + min (b+1) b ≠ a + min (b+1) c := by omega

-- L36 / L12: sufficiency and physical sign in the ideal half-Atwood assumptions.

#print axioms min_trace_discriminator
end SweetBrashAdversarial
