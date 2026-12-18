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

theorem positive_equilibrium_exists (k d : ℝ) (hd : 0<d) (hk : d<k) :
    ∃ z : ℝ, 0<z ∧ k*z/(1+z)-d*z=0 := by
  have hk0 : 0<k := lt_trans hd hk
  have hd0 := ne_of_gt hd
  have hkne := ne_of_gt hk0
  refine ⟨k/d-1, ?_, ?_⟩
  · have h : (1:ℝ)<k/d := (lt_div_iff₀ hd).2 (by simpa using hk)
    linarith
  · have he : 1+(k/d-1)=k/d := by ring
    rw [he]; field_simp [hd0,hkne] <;> ring

-- L46 / L22: an independent calibrated observation removes the product symmetry.

#print axioms positive_equilibrium_exists
end SweetBrashAdversarial
