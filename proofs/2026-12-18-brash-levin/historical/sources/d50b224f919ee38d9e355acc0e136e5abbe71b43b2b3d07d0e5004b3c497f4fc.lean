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

theorem calibrated_product_identifies (k c k' c' u : ℚ)
    (hu : u≠0) (hk : k≠0) (h1 : k*c*u=k'*c'*u) (h2 : k*u=k'*u) :
    k=k' ∧ c=c' := by
  have e : k=k' := mul_right_cancel₀ hu h2
  subst k'
  have h : k*c=k*c' := mul_right_cancel₀ hu h1
  exact ⟨rfl,mul_left_cancel₀ hk h⟩

-- L47 / L23: independent Boolean characterization on bounded masks.
-- Food generation ignores catalysts; 0,1 are required for every nonempty RAF.

#print axioms calibrated_product_identifies
end SweetBrashAdversarial
