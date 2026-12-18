import Lean
namespace DecisionSufficiency

/-- A view is sufficient for a specified decision exactly when the decision is
    constant on each observational equivalence class of admissible worlds.
    The classifier below is noncomputable; executable search needs finite data. -/
theorem exact_policy_iff {W O A : Type} (obs : W → O) (answer : W → A) :
    (∃ rule : O → Option A, ∀ w, rule (obs w) = some (answer w)) ↔
    (∀ u v, obs u = obs v → answer u = answer v) := by
  classical
  constructor
  · rintro ⟨rule, ok⟩ u v hu
    have hh : some (answer u) = some (answer v) := calc
      some (answer u) = rule (obs u) := (ok u).symm
      _ = rule (obs v) := congrArg rule hu
      _ = some (answer v) := ok v
    exact Option.some.inj hh
  · intro same
    let choose : O → Option A := fun o =>
      if h : ∃ w, obs w = o then some (answer (Classical.choose h)) else none
    refine ⟨choose, ?_⟩
    intro w
    have hw : ∃ u, obs u = obs w := ⟨w,rfl⟩
    dsimp [choose]
    rw [dif_pos hw]
    exact congrArg some (same _ w (Classical.choose_spec hw))

end DecisionSufficiency
