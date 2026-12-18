import Mathlib
namespace GeometryPredictiveBridge

theorem exact_factorization_iff {S R Q : Type*} (encode : S → R)
    (predict : S → Q → ℝ) :
    (∃ decode : R → Q → ℝ, ∀ x q, decode (encode x) q = predict x q) ↔
      (∀ x y, encode x = encode y → ∀ q, predict x q = predict y q) := by
  classical
  constructor
  · rintro ⟨decode, h⟩ x y hxy q
    rw [← h x q, ← h y q, hxy]
  · intro h
    let decode : R → Q → ℝ := fun r q =>
      if hr : ∃ x, encode x = r then predict (Classical.choose hr) q else 0
    refine ⟨decode, ?_⟩
    intro x q
    have hx : ∃ y, encode y = encode x := ⟨x, rfl⟩
    simp only [decode, dif_pos hx]
    exact h (Classical.choose hx) x (Classical.choose_spec hx) q

theorem prediction_distance_bridge {Y : Type*} [PseudoMetricSpace Y]
    (p q pHat qHat : Y) (eP eQ : ℝ)
    (hp : dist p pHat ≤ eP) (hq : dist q qHat ≤ eQ) :
    dist p q ≤ dist pHat qHat + eP + eQ ∧
    dist pHat qHat ≤ dist p q + eP + eQ := by
  have h1 := dist_triangle p pHat q
  have h2 := dist_triangle pHat qHat q
  have h3 := dist_triangle pHat p qHat
  have h4 := dist_triangle p q qHat
  rw [dist_comm qHat q] at h2
  rw [dist_comm pHat p] at h3
  constructor <;> linarith

end GeometryPredictiveBridge
