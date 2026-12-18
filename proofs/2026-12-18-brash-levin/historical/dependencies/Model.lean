import Mathlib
open scoped BigOperators
set_option maxRecDepth 10000
namespace SweetBrash
def enabled1 (a b : Nat) : Prop := 1 ≤ a ∧ 1 ≤ b
def fire1 (z : Nat × Nat) : Nat × Nat :=
  if z.1 = 0 ∨ z.2 = 0 then z else (z.1+1,z.2-1)
def run1 : Nat → Nat × Nat → Nat × Nat
  | 0,z => z
  | n+1,z => run1 n (fire1 z)
def bit (m i : Nat) : Bool := (m / 2^i) % 2 == 1
def reactants : Nat → List Nat
  | 0 => [0,1] | 1 => [2,1] | 2 => [1,3] | _ => [2,3]
def products : Nat → List Nat
  | 0 => [2] | 1 => [3] | _ => [4]
def catalyst : Nat → Nat
  | 0 => 3 | 1 => 0 | 2 => 4 | _ => 3
def closureStep (mask : Nat) (pool : List Nat) : List Nat :=
  pool ++ ((List.range 4).filter fun i => bit mask i && (reactants i).all pool.contains).flatMap products
def reach (mask : Nat) : Nat → List Nat
  | 0 => [0,1]
  | n+1 => closureStep mask (reach mask n)
def isRAF (mask allowed : Nat) : Bool :=
  mask != 0 && (List.range 4).all (fun i =>
    !(bit mask i) || (bit allowed i && (reactants i).all (reach mask 4).contains && (reach mask 4).contains (catalyst i)))
def candidateMax (allowed : Nat) : Nat := if bit allowed 0 && bit allowed 1 then allowed else 0
def subsetMask (m n : Nat) : Bool := (List.range 4).all (fun i => !(bit m i) || bit n i)
def verifyMax (allowed : Nat) : Bool :=
  (candidateMax allowed == 0 || isRAF (candidateMax allowed) allowed) &&
    (List.range 16).all (fun mask => !(isRAF mask allowed) || subsetMask mask (candidateMax allowed))
end SweetBrash
namespace SweetBrashAdversarial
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
end SweetBrashAdversarial
namespace SweetBrashReadable
def seedRound (s : Bool × Bool × Bool) : Bool × Bool × Bool :=
  let (c,d,e) := s
  (c || d, d || c, e || (c && d))
end SweetBrashReadable
