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

theorem null_cone_complete (u v w : ℝ) (hv : 0 ≤ v) (hw : 0 ≤ w) :
    u-v-w=0 ↔ ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ u=s+t ∧ v=s ∧ w=t := by
  constructor
  · intro h; exact ⟨v,w,hv,hw,by linarith,rfl,rfl⟩
  · rintro ⟨s,t,_,_,h1,h2,h3⟩; linarith

-- L34 / L10: all finite attempted sequences preserve the A=0 trap.

#print axioms null_cone_complete
end SweetBrashAdversarial
