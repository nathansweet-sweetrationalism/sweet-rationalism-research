/-
  Companion2.lean — coverage additions, 2026-12-18 (Lean 4.37.0 + Mathlib).
  Kernel-checked versions of computed numbers in Brash companion the relevant draft (draft 0.4.14)
  that the companion presents as exact calculations but does not claim as Lean-verified.
  Rate model (companion §"Exact certificate"): g(k)/λ = Σ_m h_m · k m /(k m + 6 − m).
  Histograms h are those the companion states; the lattice enumeration itself is
  code-checked in codecheck/companion_numbers.py.
-/
import Mathlib

namespace Audit2

/-- normalized gross-acquisition rate for a six-bin histogram -/
def rate (h : Fin 6 → ℚ) (k : ℚ) : ℚ :=
  ∑ i : Fin 6, h i * (k * ((i : ℚ) + 1)) / (k * ((i : ℚ) + 1) + 6 - ((i : ℚ) + 1))

def hA : Fin 6 → ℚ := ![6, 4, 0, 0, 0, 0]   -- straight three-site clone
def hB : Fin 6 → ℚ := ![7, 2, 1, 0, 0, 0]   -- bent three-site clone
def hT : Fin 6 → ℚ := ![6, 3, 0, 0, 0, 0]   -- triangular three-site clone (E = 12)

theorem crossing_edges :
    (∑ i : Fin 6, ((i : ℚ) + 1) * hA i) = 14 ∧ (∑ i : Fin 6, ((i : ℚ) + 1) * hB i) = 14 ∧
    (∑ i : Fin 6, ((i : ℚ) + 1) * hT i) = 12 := by
  simp [hA, hB, hT, Fin.sum_univ_succ]; norm_num

theorem rates_k1 : rate hA 1 = 7/3 ∧ rate hB 1 = 7/3 ∧ rate hT 1 = 2 := by
  simp [rate, hA, hB, hT, Fin.sum_univ_succ]; norm_num

theorem rates_k2 : rate hA 2 = 26/7 ∧ rate hB 2 = 11/3 ∧ rate hA 2 - rate hB 2 = 1/21 := by
  simp [rate, hA, hB, Fin.sum_univ_succ]; norm_num

theorem gap_r8 : rate hA 8 - rate hB 8 = 56/585 := by
  simp [rate, hA, hB, Fin.sum_univ_succ]; norm_num

/-- Minimax: any common prediction q has error at least half the gap. -/
theorem common_prediction_lower (x y q : ℚ) : |x - y| / 2 ≤ max |q - x| |q - y| := by
  rcases le_total x y with h | h <;>
  · rw [le_max_iff]
    by_contra hc; push Not at hc
    have h1 := abs_lt.mp (lt_of_le_of_lt (le_refl _) hc.1)
    have h2 := abs_lt.mp (lt_of_le_of_lt (le_refl _) hc.2)
    rcases abs_cases (x - y) with ⟨hxy, _⟩ | ⟨hxy, _⟩ <;> rw [hxy] at h1 h2 <;> linarith [h1.1, h1.2, h2.1, h2.2]

theorem minimax_k2 : (rate hA 2 - rate hB 2) / 2 = 1/42 := by
  simp [rate, hA, hB, Fin.sum_univ_succ]; norm_num

/-! Frog companion: the four published-equation fixtures (Zhang–Goldstein–Levin Eq. 3–4 as
    transcribed), values [E, strict ascents, n − E, n]. -/

def E3 : List ℤ → ℕ
  | a :: b :: t => (if b < a then 1 else 0) + E3 (b :: t)
  | _ => 0
def asc : List ℤ → ℕ
  | a :: b :: t => (if a < b then 1 else 0) + asc (b :: t)
  | _ => 0
def probe (V : List ℤ) : ℕ × ℕ × ℕ × ℕ := (E3 V, asc V, V.length - E3 V, V.length)

theorem published_fixtures :
    probe [1,2,3,4] = (0,3,4,4) ∧ probe [2,4,1,3] = (1,2,3,4) ∧
    probe [2,1,4,3] = (2,1,2,4) ∧ probe [1,1,1,1] = (0,0,4,4) := by decide

end Audit2

#print axioms Audit2.rates_k1
#print axioms Audit2.rates_k2
#print axioms Audit2.gap_r8
#print axioms Audit2.common_prediction_lower
#print axioms Audit2.published_fixtures
