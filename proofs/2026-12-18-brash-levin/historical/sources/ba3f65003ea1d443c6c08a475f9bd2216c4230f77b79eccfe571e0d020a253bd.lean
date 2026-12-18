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

theorem atwood_sufficient (m n g : ℝ) (hm : 0 < m) (hn : 0<n) (hg : 0<g) :
    let a := n*g/(m+n)
    let T := m*n*g/(m+n)
    T=m*a ∧ T=n*(g-a) ∧ 0<a ∧ a<g := by
  dsimp
  have hd : 0 < m+n := by positivity
  have hz : m+n ≠ 0 := ne_of_gt hd
  refine ⟨?_,?_,by positivity,?_⟩
  · ring
  · field_simp [hz] <;> ring
  · apply (div_lt_iff₀ hd).2; nlinarith [mul_pos hm hg]

-- L37 / L13: log inequality via an independent standard log upper bound at reciprocal.

#print axioms atwood_sufficient
end SweetBrashAdversarial
