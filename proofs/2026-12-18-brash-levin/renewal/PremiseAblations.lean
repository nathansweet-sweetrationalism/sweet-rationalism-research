import Lean
namespace BrashAblation
def cross (v00 v01 v10 v11 : Int) : Int := v11 - v10 - v01 + v00

/-- No bound on overall level, on the activity main effect, or on the gate
    main effect is needed. Their factorial interaction is exactly zero. -/
theorem additive_cancels (a l g : Int) :
    cross a (a+l) (a+g) (a+l+g) = 0 := by unfold cross; omega

/-- Equal error bounds are optional; only an appropriate bound on the
    signed error contrast is needed. Here we use unequal arm budgets. -/
theorem heterogeneous_error
    (y00 y01 y10 y11 beta nuisance e00 e01 e10 e11 L r00 r01 r10 r11 : Int)
    (h : cross y00 y01 y10 y11 = beta + nuisance + cross e00 e01 e10 e11)
    (hL : -L ≤ nuisance ∧ nuisance ≤ L)
    (h00 : -r00 ≤ e00 ∧ e00 ≤ r00)
    (h01 : -r01 ≤ e01 ∧ e01 ≤ r01)
    (h10 : -r10 ≤ e10 ∧ e10 ≤ r10)
    (h11 : -r11 ≤ e11 ∧ e11 ≤ r11) :
    let B := L + r00 + r01 + r10 + r11
    cross y00 y01 y10 y11 - B ≤ beta ∧ beta ≤ cross y00 y01 y10 y11 + B := by
  unfold cross at *
  omega

/-- The forward-factorization codomain in the archived theorem has a
    default (e.g. the all-zero predictor), so surjectivity is optional. -/
theorem factor_without_surj {M O P : Type} (obs : M → O) (pred : M → P)
    (default : P) (agrees : ∀ a b, obs a = obs b → pred a = pred b) :
    ∃ f : O → P, ∀ m, f (obs m) = pred m := by
  classical
  let f : O → P := fun o =>
    if h : ∃ m, obs m = o then pred (Classical.choose h) else default
  refine ⟨f, ?_⟩
  intro m
  have hm : ∃ k, obs k = obs m := ⟨m,rfl⟩
  dsimp [f]
  rw [dif_pos hm]
  exact agrees _ _ (Classical.choose_spec hm)

/-- Distinct coarse observations do not force distinct predictions. -/
theorem different_obs_can_agree : ∃ obs pred : Bool → Bool,
    obs false ≠ obs true ∧ (∀ w, pred w = false) :=
  ⟨id, fun _ => false, by decide, fun _ => rfl⟩

#print axioms BrashAblation.additive_cancels
#print axioms BrashAblation.heterogeneous_error
#print axioms BrashAblation.factor_without_surj
#print axioms BrashAblation.different_obs_can_agree
end BrashAblation
