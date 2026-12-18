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
def xyObs (u : Bool) : Bool × Bool := (u,u)
def yxObs (u : Bool) : Bool × Bool := (u,u)
def xyDoX (u : Bool) : Bool × Bool := (true,true)
def yxDoX (u : Bool) : Bool × Bool := (true,u)

theorem joint_bounds_sufficient (p q j : ℝ)
    (h1 : max 0 (p+q-1) ≤ j) (h2 : j ≤ min p q) :
    0≤j ∧ 0≤p-j ∧ 0≤q-j ∧ 0≤1-p-q+j ∧
    j+(p-j)+(q-j)+(1-p-q+j)=1 := by
  have h0 := (le_max_left (0:ℝ) (p+q-1)).trans h1
  have h3 := (le_max_right (0:ℝ) (p+q-1)).trans h1
  have hp := h2.trans (min_le_left p q)
  have hq := h2.trans (min_le_right p q)
  exact ⟨h0,by linarith,by linarith,by linarith,by ring⟩

-- L41 / L17: explicit distinct normalized joint distributions with same marginals.

#print axioms joint_bounds_sufficient
end SweetBrashAdversarial
