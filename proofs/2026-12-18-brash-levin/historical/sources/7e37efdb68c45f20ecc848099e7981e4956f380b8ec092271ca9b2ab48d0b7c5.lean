import Mathlib

/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.


theorem absolute_minimax_lower (a b q : ℝ) :
    |a-b|/2 ≤ max |q-a| |q-b| := by
  have h1 : a-q ≤ max |q-a| |q-b| := by
    calc
      a-q ≤ |a-q| := le_abs_self _
      _ = |q-a| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_left _ _
  have h2 : q-b ≤ max |q-a| |q-b| := (le_abs_self _).trans (le_max_right _ _)
  have h3 : q-a ≤ max |q-a| |q-b| := (le_abs_self _).trans (le_max_left _ _)
  have h4 : b-q ≤ max |q-a| |q-b| := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
  by_cases h : 0 ≤ a-b
  · rw [abs_of_nonneg h]; linarith
  · rw [abs_of_neg (lt_of_not_ge h)]; linarith

-- L28 / L04: attaining the lower bound forces the midpoint, including a=b.

#print axioms absolute_minimax_lower
end SweetBrashAdversarial
