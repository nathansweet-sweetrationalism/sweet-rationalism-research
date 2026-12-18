import Mathlib
open scoped BigOperators
namespace ExternalAudit
-- E01: Hardy/Weinberg biallelic random-union algebra, not finite-population stochastic invariance.
theorem hardy_weinberg (p : ℝ) :
    p^2 + 2*p*(1-p) + (1-p)^2 = 1 ∧
    p^2 + (2*p*(1-p))/2 = p := by
  constructor <;> ring

-- E02: Price 1970 covariance identity with transmission, raw sums version.
-- n is number of equally weighted ancestors, W is total descendant weight.
-- No causality follows from this algebra; use a common association mapping.
theorem price_raw_identity (n W z wz wd : ℝ) (hn : n ≠ 0) (hW : W ≠ 0) :
    (W/n)*((wz+wd)/W-z/n) = (wz/n-(W/n)*(z/n))+wd/n := by
  field_simp <;> ring

-- E03: affine factor of von Bertalanffy growth, Vieira's forestIPM
-- full source theorem includes exponential and convergence; this is a scoped reconstruction.
theorem affine_growth_distance (k r x y : ℝ) :
    |(r*x+(1-r)*k)-(r*y+(1-r)*k)| = |r| * |x-y| := by
  rw [show (r*x+(1-r)*k)-(r*y+(1-r)*k) = r*(x-y) by ring, abs_mul]

-- E04: finite Bernoulli stochastic channel TV contraction (special case).
theorem binary_channel_contraction (p q a b : ℝ)
    (ha : 0 ≤ a) (ha1 : a ≤ 1) (hb : 0 ≤ b) (hb1 : b ≤ 1) :
    |(p*a+(1-p)*b)-(q*a+(1-q)*b)| ≤ |p-q| := by
  rw [show (p*a+(1-p)*b)-(q*a+(1-q)*b) = (p-q)*(a-b) by ring, abs_mul]
  have h : |a-b| ≤ 1 := abs_le.mpr ⟨by linarith,by linarith⟩
  calc
    |p-q| * |a-b| ≤ |p-q| * 1 := mul_le_mul_of_nonneg_left h (abs_nonneg _)
    _ = |p-q| := mul_one _

-- E05: two-state detailed balance implies stationarity; probability premises are separate.
theorem two_state_balance (p a b : ℝ) (h : p*a = (1-p)*b) :
    p*(1-a)+(1-p)*b = p := by linarith

-- E06: Manski-type bounded missing-data inference for observed mass m and
-- missing outcome in [lo,hi]. Assumes 0 ≤ m ≤ 1; units shared.
theorem missing_mean_bounds (m s u lo hi : ℝ) (hm : 0 ≤ m) (hm1 : m ≤ 1)
    (hl : lo ≤ u) (hh : u ≤ hi) :
    s+(1-m)*lo ≤ s+(1-m)*u ∧ s+(1-m)*u ≤ s+(1-m)*hi := by
  have h : 0 ≤ 1-m := by linarith
  exact ⟨add_le_add le_rfl (mul_le_mul_of_nonneg_left hl h),
    add_le_add le_rfl (mul_le_mul_of_nonneg_left hh h)⟩

-- E07: standard Simpson reversal fixture, arithmetic only, not a causal effect.
theorem simpson_fixture :
    (9:ℚ)/10 > 72/90 ∧ (9:ℚ)/90 > 0/10 ∧
      (9+9:ℚ)/100 < (72+0:ℚ)/100 := by norm_num
end ExternalAudit
