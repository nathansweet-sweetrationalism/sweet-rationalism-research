import Mathlib

/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.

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

theorem startup_blocked : ((List.range 4).any (fun i =>
    (reactants i).all (fun x => ([0,1] : List Nat).contains x) &&
      ([0,1] : List Nat).contains (catalyst i))) = false := by decide

#print axioms startup_blocked
end SweetBrash
