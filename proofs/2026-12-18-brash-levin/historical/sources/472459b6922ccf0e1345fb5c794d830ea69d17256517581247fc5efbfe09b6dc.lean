import Model
set_option maxRecDepth 16000
set_option maxHeartbeats 20000000
namespace Cross
def iter (a b : ℕ) : ℕ → ℕ × ℕ
 | 0 => (a,b)
 | n+1 => if a=0 ∨ b=0 then iter a b n else iter (a+1) (b-1) n
def subMask (x y : Fin 16) : Bool := (x.val &&& y.val) == x.val
def raf (s m : Fin 16) : Bool :=
 let a := subMask 1 s
 let b := subMask 2 s
 let c := subMask 4 s
 let d := subMask 8 s
 let madeC := a
 let madeD := b && madeC
 let madeE := (c && madeD) || (d && madeC && madeD)
 s != 0 && subMask s m && (!a || madeD) && (!b || madeC) &&
   (!c || (madeD && madeE)) && (!d || (madeC && madeD))
def greatest (m : Fin 16) : Fin 16 := if subMask 3 m then m else 0
def fire (p : ℕ × ℕ) (i : ℕ) : ℕ × ℕ :=
 if i=0 ∧ p.1>0 ∧ p.2>0 then (p.1+1,p.2-1)
 else if (i=1 ∧ p.1≥2) ∨ (i=2 ∧ p.1>0 ∧ p.2>0) then (p.1-1,p.2+1) else p
def seedRound (s : Bool × Bool × Bool) : Bool × Bool × Bool :=
 let (c,d,e) := s
 (c || d,d || c,e || (d && e) || (c && d))
theorem matchIter (a b n : ℕ) : iter a b n = SweetBrash.run1 n (a,b) := by
  induction n generalizing a b with
  | zero => rfl
  | succ n ih =>
    simp only [iter,SweetBrash.run1,SweetBrash.fire1]
    split <;> apply ih
theorem matchStep (s : ℕ × ℕ) (i : ℕ) : fire s i = SweetBrashAdversarial.step i s := by
  rcases s with ⟨a,b⟩
  simp only [fire,SweetBrashAdversarial.step]
  split_ifs <;> first | rfl | omega
theorem matchWord (s : ℕ × ℕ) (w : List ℕ) :
    w.foldl fire s = w.foldl (fun z i => SweetBrashAdversarial.step i z) s := by
  induction w generalizing s with
  | nil => rfl
  | cons i w ih => simp only [List.foldl_cons,matchStep,ih]
theorem matchSeeds (s : Bool × Bool × Bool) : seedRound s = SweetBrashReadable.seedRound s := by
  rcases s with ⟨a,b,c⟩
  cases a <;> cases b <;> cases c <;> decide
theorem matchRaf : ∀ s m : Fin 16, raf s m = SweetBrash.isRAF s.val m.val ∧
  raf s m = SweetBrashAdversarial.raf s.val m.val := by decide +kernel
#print axioms matchIter
#print axioms matchStep
#print axioms matchWord
#print axioms matchSeeds
#print axioms matchRaf
end Cross
