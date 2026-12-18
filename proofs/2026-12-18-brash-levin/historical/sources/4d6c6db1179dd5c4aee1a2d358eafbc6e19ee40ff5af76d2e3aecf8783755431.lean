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

theorem distinct_joint_tables :
    let x : Fin 4 → ℚ := ![1/2,0,0,1/2]
    let y : Fin 4 → ℚ := ![0,1/2,1/2,0]
    (∀ i, 0≤x i ∧ 0≤y i) ∧ (∑ i,x i)=1 ∧ (∑ i,y i)=1 ∧
    x 0+x 1=y 0+y 1 ∧ x 0+x 2=y 0+y 2 ∧ x 0≠y 0 := by
  dsimp only
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro i
    fin_cases i <;> norm_num
  all_goals norm_num [Fin.sum_univ_succ]

-- L42 / L18: external work/fuel must cover specified downhill steps.

#print axioms distinct_joint_tables
end SweetBrashAdversarial
