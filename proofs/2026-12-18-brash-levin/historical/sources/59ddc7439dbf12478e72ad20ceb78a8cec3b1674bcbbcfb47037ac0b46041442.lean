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
def B (m i : Nat) : Bool := (m / 2^i) % 2 == 1
def closeStep (m : Nat) (p : List Nat) : List Nat :=
  p ++ ((List.range 4).filter fun i => B m i &&
    (if i=0 then [0,1] else if i=1 then [2,1] else if i=2 then [1,3] else [2,3]).all p.contains).flatMap
    (fun i => if i=0 then [2] else if i=1 then [3] else [4])
def cl (m : Nat) : Nat → List Nat
  | 0 => [0,1]
  | n+1 => closeStep m (cl m n)
def raf (m a : Nat) : Bool := m != 0 && (List.range 4).all (fun i =>
  !(B m i) || (B a i &&
    (if i=0 then [0,1] else if i=1 then [2,1] else if i=2 then [1,3] else [2,3]).all (cl m 4).contains &&
    (cl m 4).contains (if i=0 then 3 else if i=1 then 0 else if i=2 then 4 else 3)))
def rafFormula (m a : Nat) : Bool := B m 0 && B m 1 &&
  (List.range 4).all (fun i => !(B m i) || B a i)
def seedPool (c d e : Bool) : Nat → Bool
  | 0 => true | 1 => true | 2 => c | 3 => d | 4 => e | _ => false
def seedEnables (c d e : Bool) : Bool :=
  (List.range 4).any (fun i =>
    (if i=0 then [0,1] else if i=1 then [2,1] else if i=2 then [1,3] else [2,3]).all (seedPool c d e) &&
    seedPool c d e (if i=0 then 3 else if i=1 then 0 else if i=2 then 4 else 3))

theorem startup_seed_characterization (c d e : Bool) : seedEnables c d e = (c || d) := by
  cases c <;> cases d <;> cases e <;> decide

#print axioms startup_seed_characterization
end SweetBrashAdversarial
