import Mathlib
open scoped BigOperators
namespace BrashFounder

theorem founder_interval_exact (y m l u : ℝ) (hm : 0 < m) (hl : 0 < l) (hlu : l ≤ u) :
    (∃ g : ℝ, l ≤ g ∧ g ≤ u ∧ y = m*g) ↔ y/u ≤ m ∧ m ≤ y/l := by
  have hu : 0 < u := lt_of_lt_of_le hl hlu
  constructor
  · rintro ⟨g, hlg, hgu, hy⟩
    constructor
    · apply (div_le_iff₀ hu).2
      rw [hy]
      exact mul_le_mul_of_nonneg_left hgu (le_of_lt hm)
    · apply (le_div_iff₀ hl).2
      rw [hy]
      exact mul_le_mul_of_nonneg_left hlg (le_of_lt hm)
  · rintro ⟨hlo, hhi⟩
    refine ⟨y/m, ?_, ?_, ?_⟩
    · apply (le_div_iff₀ hm).2
      have h := (le_div_iff₀ hl).1 hhi
      simpa [mul_comm] using h
    · apply (div_le_iff₀ hm).2
      have h := (div_le_iff₀ hu).1 hlo
      simpa [mul_comm] using h
    · field_simp [ne_of_gt hm] <;> ring

theorem weighted_founder_bounds {n : ℕ} (y m l u w : Fin n → ℝ)
    (hm : ∀ i, 0 < m i) (hl : ∀ i, 0 < l i) (hlu : ∀ i, l i ≤ u i)
    (hw : ∀ i, 0 ≤ w i)
    (h : ∀ i, ∃ g : ℝ, l i ≤ g ∧ g ≤ u i ∧ y i = m i*g) :
    (∑ i, w i*(y i/u i)) ≤ (∑ i, w i*m i) ∧
    (∑ i, w i*m i) ≤ (∑ i, w i*(y i/l i)) := by
  have hb := fun i => (founder_interval_exact (y i) (m i) (l i) (u i) (hm i) (hl i) (hlu i)).1 (h i)
  constructor
  · exact Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hb i).1 (hw i))
  · exact Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hb i).2 (hw i))

theorem joint_event_order (sA sB : ℚ) :
    (8/39)*sB < (7/9)*sA ↔ 24*sB < 91*sA := by
  constructor <;> intro h <;> linarith
end BrashFounder
