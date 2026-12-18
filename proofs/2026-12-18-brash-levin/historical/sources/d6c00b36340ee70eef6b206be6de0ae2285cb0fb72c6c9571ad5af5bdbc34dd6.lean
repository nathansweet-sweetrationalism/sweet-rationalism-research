import AntigravityQuotientAudit
open SweetBrashAdversarial TraceAudit AntigravityQuotientAudit
namespace RCFHorizon

-- H01: exact horizon equivalence, including all attempted action words.
-- Use the prior checked shortest-word and repeated-acquisition lemmas.
theorem finite_horizon_exact (a b u v T : ℕ) :
    (∀ w : List ℕ, w.length ≤ T → obs (a,b) w = obs (u,v) w) ↔
    a=u ∧ (a=0 ∨ min b T = min v T) := by
  constructor
  · intro h
    have he : a=u := h [] (by simp)
    subst u
    refine ⟨rfl, ?_⟩
    by_cases hz : a=0
    · exact Or.inl hz
    · right
      have heq := h (List.replicate T 0) (by simp)
      rw [many _ _ _ (by omega), many _ _ _ (by omega)] at heq
      omega
  · rintro ⟨rfl, hz | hm⟩ w hw
    · subst a
      simp [obs, zero_trap]
    · by_cases he : b=v
      · subst v; rfl
      · have hb : T ≤ b := by omega
        have hv : T ≤ v := by omega
        rcases le_total b v with h | h
        · exact obs_eq_short w a b v (by omega) h
        · exact (obs_eq_short w a v b (by omega) h).symm

end RCFHorizon
