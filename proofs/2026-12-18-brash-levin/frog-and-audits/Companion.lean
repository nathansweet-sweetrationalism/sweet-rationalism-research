/-
  Companion.lean — novelty/validity audit, 2026-12-17 (Lean 4 + Mathlib)
  Real-valued statements from the relevant draft (frog companion) and the relevant draft (Brash companion)
  that need ℝ, division or logarithms.
-/
import Mathlib

namespace Audit

open Real

/-! Frog lemma over ℝ with the draft's midpoint witness. -/

def Fits {n : ℕ} (e : ℝ) (r p : Fin n → ℝ) : Prop := ∀ i, |r i - p i| ≤ e

theorem frog_real {n : ℕ} (e : ℝ) (p q : Fin n → ℝ) :
    (∃ r, Fits e r p ∧ Fits e r q) ↔ ∀ i, |p i - q i| ≤ 2 * e := by
  constructor
  · rintro ⟨r, hp, hq⟩ i
    have h1 := hp i; have h2 := hq i
    calc |p i - q i| = |(r i - q i) - (r i - p i)| := by ring_nf
      _ ≤ |r i - q i| + |r i - p i| := abs_sub _ _
      _ ≤ 2 * e := by linarith
  · intro h
    refine ⟨fun i => (p i + q i) / 2, fun i => ?_, fun i => ?_⟩
    · have : (p i + q i) / 2 - p i = (q i - p i) / 2 := by ring
      rw [this, abs_div, abs_two, abs_sub_comm]; linarith [h i]
    · have : (p i + q i) / 2 - q i = (p i - q i) / 2 := by ring
      rw [this, abs_div, abs_two]; linarith [h i]

/-- Strong paraphrase refuted over ℝ as well. -/
theorem frog_strong_false :
    ¬ ∀ (e : ℝ) (p q r : Fin 1 → ℝ), (∀ i, |p i - q i| ≤ 2 * e) → Fits e r p → Fits e r q := by
  intro h
  have := h 1 (fun _ => 2) (fun _ => 4) (fun _ => 1) (by intro i; norm_num) (by intro i; norm_num)
  have h0 := this 0
  norm_num at h0

/-! Brash companion, real targets. -/

/-- L03: if |q−a| ≤ m and |q−b| ≤ m then (b−a)/2 ≤ m (minimax lower bound). -/
theorem L03 (a b q m : ℝ) (h1 : |q - a| ≤ m) (h2 : |q - b| ≤ m) : (b - a) / 2 ≤ m := by
  have := abs_le.mp h1; have := abs_le.mp h2; linarith

/-- L04: with a ≤ b the midpoint is (b−a)/2 from each endpoint. -/
theorem L04 (a b : ℝ) (h : a ≤ b) :
    |(a + b) / 2 - a| = (b - a) / 2 ∧ |(a + b) / 2 - b| = (b - a) / 2 := by
  constructor
  · rw [show (a + b) / 2 - a = (b - a) / 2 by ring]; exact abs_of_nonneg (by linarith)
  · rw [show (a + b) / 2 - b = -((b - a) / 2) by ring, abs_neg]; exact abs_of_nonneg (by linarith)

/-- L05: a = 0, b = 1/4 gives worst-case absolute error 1/8. -/
theorem L05 : ((1 : ℝ) / 4 - 0) / 2 = 1 / 8 := by norm_num

/-- L06: u/2 < v < u from the two positive net changes. -/
theorem L06 (u v : ℝ) (h1 : 0 < -u + 2 * v) (h2 : 0 < u - v) : u / 2 < v ∧ v < u := by
  constructor <;> linarith

/-- L12 (half Atwood): T = m a and T = n (g − a), m + n > 0 ⇒ a = n g/(m+n), T = m n g/(m+n). -/
theorem L12 (m n g a T : ℝ) (hmn : 0 < m + n) (h1 : T = m * a) (h2 : T = n * (g - a)) :
    a = n * g / (m + n) ∧ T = m * n * g / (m + n) := by
  have ha : (m + n) * a = n * g := by linarith
  have hne : m + n ≠ 0 := ne_of_gt hmn
  have ha' : a = n * g / (m + n) := by field_simp; linarith
  refine ⟨ha', ?_⟩
  rw [h1, ha']; field_simp

/-- L13 (Schneider numerator, rational step): for x > 0, x/(1+x) < 2x/(2+x). -/
theorem L13_rational (x : ℝ) (hx : 0 < x) : x / (1 + x) < 2 * x / (2 + x) := by
  rw [div_lt_div_iff₀ (by linarith) (by linarith)]
  nlinarith

/-- L13 (log step): for x > 0, x/(1+x) < log(1+x)  (strict tangent bound, via ln t < t − 1). -/
theorem L13_log (x : ℝ) (hx : 0 < x) : x / (1 + x) < Real.log (1 + x) := by
  have ht : 0 < 1 / (1 + x) := by positivity
  have hne : 1 / (1 + x) ≠ 1 := by
    intro h; field_simp at h; linarith
  have hlt := Real.log_lt_sub_one_of_pos ht hne
  rw [one_div, Real.log_inv] at hlt
  have : (1 + x)⁻¹ - 1 = -(x / (1 + x)) := by field_simp; ring
  linarith

/-- L14: dividing a negative numerator by x² > 0 keeps it negative. -/
theorem L14 (N x : ℝ) (hN : N < 0) (hx : x ≠ 0) : N / x ^ 2 < 0 :=
  div_neg_of_neg_of_pos hN (by positivity)

/-- L16 over probabilities: nonnegative cells ⇒ Fréchet bounds. -/
theorem L16 (p q j : ℝ) (h1 : 0 ≤ j) (h2 : 0 ≤ p - j) (h3 : 0 ≤ q - j) (h4 : 0 ≤ 1 - p - q + j) :
    max 0 (p + q - 1) ≤ j ∧ j ≤ min p q :=
  ⟨max_le h1 (by linarith), le_min (by linarith) (by linarith)⟩

/-- L19: with D = r + a + b > 0, (r/D, a/D, b/D) sums to one and satisfies
    a·pB = r·pH, b·pB = r·pT for (pH, pB, pT) = (a/D, r/D, b/D). -/
theorem L19 (r a b : ℝ) (hD : 0 < r + a + b) :
    a / (r + a + b) + r / (r + a + b) + b / (r + a + b) = 1 ∧
    a * (r / (r + a + b)) = r * (a / (r + a + b)) ∧
    b * (r / (r + a + b)) = r * (b / (r + a + b)) := by
  have hne : r + a + b ≠ 0 := ne_of_gt hD
  refine ⟨by field_simp; ring, by ring, by ring⟩

/-- L21: for z > 0, d ≠ 0, k z/(1+z) − d z = 0 ⇒ z = k/d − 1. -/
theorem L21 (k d z : ℝ) (hz : 0 < z) (hd : d ≠ 0) (h : k * z / (1 + z) - d * z = 0) :
    z = k / d - 1 := by
  have h1 : (1 + z) ≠ 0 := by linarith
  field_simp at h
  have h2 : k = d * (1 + z) := by
    have hz' : z ≠ 0 := ne_of_gt hz
    have : z * (k - d * (1 + z)) = 0 := by linarith
    rcases mul_eq_zero.mp this with h0 | h0
    · exact absurd h0 hz'
    · linarith
  rw [h2]; field_simp; ring

/-- L22: for t ≠ 0, (t k)(c/t) = k c. -/
theorem L22 (t k c : ℝ) (ht : t ≠ 0) : (t * k) * (c / t) = k * c := by
  field_simp

/-! Claim 2 (shared-core subtraction), formal core: evidence with equal likelihood under
    both hypotheses leaves the posterior odds equal to the prior odds (Bayes' rule in odds form). -/

theorem posterior_odds (pH1 pH2 pE1 pE2 : ℝ) (h1 : 0 < pH1) (h2 : 0 < pH2) (e2 : 0 < pE2) :
    (pE1 * pH1) / (pE2 * pH2) = (pE1 / pE2) * (pH1 / pH2) := by
  field_simp

theorem shared_core_no_shift (pH1 pH2 pE : ℝ) (h2 : 0 < pH2) (e : 0 < pE) :
    (pE * pH1) / (pE * pH2) = pH1 / pH2 := by
  have : pE ≠ 0 := ne_of_gt e
  have : pH2 ≠ 0 := ne_of_gt h2
  field_simp

/-- The converse direction that sinks the claim: if likelihoods differ, odds move. -/
theorem unequal_likelihood_moves (pH1 pH2 pE1 pE2 : ℝ) (h1 : 0 < pH1) (h2 : 0 < pH2)
    (_e1 : 0 < pE1) (e2 : 0 < pE2) (hne : pE1 ≠ pE2) :
    (pE1 * pH1) / (pE2 * pH2) ≠ pH1 / pH2 := by
  intro h
  rw [posterior_odds pH1 pH2 pE1 pE2 h1 h2 e2] at h
  have hq : pH1 / pH2 ≠ 0 := ne_of_gt (div_pos h1 h2)
  have : pE1 / pE2 = 1 := by
    have := mul_right_cancel₀ hq (h.trans (one_mul _).symm)
    exact this
  exact hne (by field_simp at this; linarith)

end Audit

#print axioms Audit.frog_real
#print axioms Audit.frog_strong_false
#print axioms Audit.L13_log
#print axioms Audit.L12
#print axioms Audit.L21
#print axioms Audit.unequal_likelihood_moves
