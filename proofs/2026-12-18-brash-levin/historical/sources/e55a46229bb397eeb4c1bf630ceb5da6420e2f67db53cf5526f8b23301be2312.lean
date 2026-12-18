import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.

def seedRound (s : Bool × Bool × Bool) : Bool × Bool × Bool :=
  let (c,d,e) := s
  (c || d, d || c, e || (c && d))

theorem two_round_seed_closure (c d e : Bool) :
    seedRound (seedRound (c,d,e)) = (true,true,true) ↔ (c || d)=true := by
  cases c <;> cases d <;> cases e <;> decide

#print axioms two_round_seed_closure
end SweetBrashReadable
