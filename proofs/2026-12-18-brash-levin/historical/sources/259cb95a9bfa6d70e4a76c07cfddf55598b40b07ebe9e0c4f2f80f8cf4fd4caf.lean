import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.


theorem midpoint_unique (a b q : ℝ) (h : a ≤ b)
    (hq : max |q-a| |q-b| ≤ (b-a)/2) : q = (a+b)/2 := by
  have h1 := (le_abs_self (q-a)).trans ((le_max_left _ _).trans hq)
  have h2 : b-q ≤ (b-a)/2 := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
      _ ≤ (b-a)/2 := hq
  linarith

-- L29 / L05: robust lower bound under explicitly supplied interval endpoints.

#print axioms midpoint_unique
end SweetBrashAdversarial
