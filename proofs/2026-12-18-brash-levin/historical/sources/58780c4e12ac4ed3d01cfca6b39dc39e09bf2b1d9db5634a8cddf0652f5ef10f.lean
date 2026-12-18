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

theorem zero_trap (b : Nat) (w : List Nat) :
    w.foldl (fun z i => step i z) (0,b) = (0,b) := by
  induction w with
  | nil => rfl
  | cons i w ih =>
    have h : step i (0,b) = (0,b) := by simp [step]
    exact (congrArg (fun t => w.foldl (fun z i => step i z) t) h).trans ih

-- L35 / L11: finite observation horizon distinguishes hidden B at positive A.
-- This is the closed-form discriminator; still connect it to independently proved run1.

#print axioms zero_trap
end SweetBrashAdversarial
