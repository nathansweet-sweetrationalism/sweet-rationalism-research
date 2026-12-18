import Mathlib
open scoped BigOperators
namespace InferenceAudit

-- I01: soundness of a nonnegative linear infeasibility certificate.
-- Rows are already instantiated at one candidate parameter value.
theorem infeasible_certificate {n : ℕ} (a b w : Fin n → ℝ)
    (hw : ∀ i, 0 ≤ w i) (ha : ∑ i, w i * a i = 0)
    (hb : (∑ i, w i * b i) < 0) : ¬ (∀ i, a i ≤ b i) := by
  intro h
  have hs : (∑ i, w i * a i) ≤ ∑ i, w i * b i :=
    Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (h i) (hw i))
  rw [ha] at hs
  linarith

-- I02: target identified by exact measurements even when parameters are not.
theorem target_from_row_combination {n : ℕ} (a b w : Fin n → ℝ)
    (x y : ℝ) (ha : x = ∑ i, w i * a i)
    (hb : y = ∑ i, w i * b i) (h : ∀ i, a i = b i) : x = y := by
  rw [ha, hb]
  exact Finset.sum_congr rfl (fun i _ => by rw [h i])

-- I03: sharp population mean bounds for binary outcomes with missing mass.
theorem missing_binary_sharp (p s q : ℝ) (hp : 0 ≤ p) (hp1 : p ≤ 1) :
    (∃ u : ℝ, 0 ≤ u ∧ u ≤ 1 - p ∧ q = s + u) ↔
      s ≤ q ∧ q ≤ s + (1 - p) := by
  constructor
  · rintro ⟨u, hu, hu1, rfl⟩
    constructor <;> linarith
  · rintro ⟨hl, hh⟩
    exact ⟨q-s, by linarith, by linarith, by ring⟩

-- I04: paired measurements with shared nuisance, exact common-envelope threshold.
theorem paired_nuisance_threshold (e : ℝ) :
    (∃ t s x y : ℝ,
       |x-t| ≤ e ∧ |y-t| ≤ e ∧ |x-s| ≤ e ∧ |y-(s+1)| ≤ e) ↔
      1/4 ≤ e := by
  constructor
  · rintro ⟨t,s,x,y,h1,h2,h3,h4⟩
    have a := (abs_le.mp h1).1
    have b := (abs_le.mp h2).2
    have c := (abs_le.mp h3).2
    have d := (abs_le.mp h4).1
    linarith
  · intro h
    refine ⟨0, -(1/2), -(1/4), 1/4, ?_, ?_, ?_, ?_⟩ <;>
      apply abs_le.mpr <;> constructor <;> linarith

-- I05: a joint measurement set distinguishes every pair of rival signatures
-- iff it hits all pairwise difference sets. Finite cost optimization is separate.
theorem measurement_cover_iff {A B Q : Type*} (p : A → Q → ℝ)
    (q : B → Q → ℝ) (chosen : Set Q) :
    (∀ a b, ∃ i ∈ chosen, p a i ≠ q b i) ↔
      ¬ ∃ a b, ∀ i ∈ chosen, p a i = q b i := by
  classical
  constructor
  · intro h hc
    rcases hc with ⟨a,b,he⟩
    rcases h a b with ⟨i,hi,hn⟩
    exact hn (he i hi)
  · intro h a b
    by_contra hn
    apply h
    refine ⟨a,b,?_⟩
    intro i hi
    by_contra hd
    exact hn ⟨i,hi,hd⟩

-- I06: sharp difference bounds under two independent rectangular intervals.
theorem difference_interval_sharp (a b c d z : ℝ) (hab : a ≤ b) (hcd : c ≤ d) :
    (∃ x y : ℝ, a ≤ x ∧ x ≤ b ∧ c ≤ y ∧ y ≤ d ∧ z = x-y) ↔
      a-d ≤ z ∧ z ≤ b-c := by
  constructor
  · rintro ⟨x,y,h1,h2,h3,h4,rfl⟩
    constructor <;> linarith
  · rintro ⟨hl,hh⟩
    by_cases h : a ≤ z+c
    · refine ⟨z+c,c,h,by linarith,le_rfl,hcd,by ring⟩
    · refine ⟨a,a-z,le_rfl,hab,by linarith,by linarith,by ring⟩
end InferenceAudit
