import AntigravityQuotientAudit
open SweetBrashAdversarial TraceAudit AntigravityQuotientAudit
namespace RCFHorizon

theorem finite_horizon_exact (a b u v T : ℕ) :
    (∀ w : List ℕ, w.length ≤ T → obs (a,b) w = obs (u,v) w) ↔
    a=u ∧ (a=0 ∨ min b T = min v T) := by
  constructor
  · intro h
    have ha : a = u := h [] (by simp)
    subst u
    refine ⟨rfl, ?_⟩
    by_cases hz : a = 0
    · exact Or.inl hz
    · right
      have hT := h (List.replicate T 0) (by simp)
      rw [many a b T (by omega), many a v T (by omega)] at hT
      omega
  · rintro ⟨rfl, hz | hmin⟩ w hw
    · subst a
      simp [obs, zero_trap]
    · by_cases hbt : b < T
      · have hbv : b = v := by omega
        subst hbv
        rfl
      · have hTb : T ≤ b := by omega
        have hTv : T ≤ v := by omega
        by_cases hbv : b ≤ v
        · exact obs_eq_short w a b v (by omega) hbv
        · exact (obs_eq_short w a v b (by omega) (by omega)).symm

#print axioms finite_horizon_exact

end RCFHorizon
