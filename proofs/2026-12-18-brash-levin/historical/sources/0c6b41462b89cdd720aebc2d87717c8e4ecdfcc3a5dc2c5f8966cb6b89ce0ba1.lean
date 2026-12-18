import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.


theorem conservation_weights (a b c : ℝ) :
    (-a-b+c=0 ∧ 2*a-c=0) ↔ (b=a ∧ c=2*a) := by
  constructor <;> rintro ⟨h1,h2⟩ <;> constructor <;> linarith

-- L32 / L08: actual state transitions, including disabled reaction stutter.

#print axioms conservation_weights
end SweetBrashAdversarial
