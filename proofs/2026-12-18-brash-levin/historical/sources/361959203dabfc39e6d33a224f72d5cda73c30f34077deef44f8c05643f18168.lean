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

theorem wound_unique (a b r pB pH pT : ℚ) (ha : 0≤a) (hb : 0≤b) (hr : 0<r)
    (hs : pB+pH+pT=1) (hH : a*pB=r*pH) (hT : b*pB=r*pT) :
    pB=r/(r+a+b) ∧ pH=a/(r+a+b) ∧ pT=b/(r+a+b) := by
  have hd : 0 < r+a+b := by linarith
  have hd0 := ne_of_gt hd
  have e : pB*(r+a+b)=r := by nlinarith [congrArg (fun x : ℚ => r*x) hs]
  have ep : pB=r/(r+a+b) := (eq_div_iff hd0).2 e
  refine ⟨ep, ?_, ?_⟩
  · apply (eq_div_iff hd0).2
    have hh : r*(pH*(r+a+b)-a)=0 := by nlinarith [congrArg (fun x : ℚ => x*(r+a+b)) hH, congrArg (fun x : ℚ => a*x) e]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hh).resolve_left (ne_of_gt hr))
  · apply (eq_div_iff hd0).2
    have hh : r*(pT*(r+a+b)-b)=0 := by nlinarith [congrArg (fun x : ℚ => x*(r+a+b)) hT, congrArg (fun x : ℚ => b*x) e]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hh).resolve_left (ne_of_gt hr))

-- L44 / L20: zero-error equilibrium alone cannot certify stable feedback.
-- Lyapunov derivative identity for the shifted, correctly signed integral fixture.

#print axioms wound_unique
end SweetBrashAdversarial
