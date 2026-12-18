import Quotient
open SweetBrashAdversarial TraceAudit

namespace AntigravityQuotientAudit

theorem reps_in_domain (n : ℕ) (p : ℕ × ℕ) (hp : p ∈ reps n) : p.1 + p.2 ≤ n := by
  simp only [reps, Finset.mem_insert, Finset.mem_image, Finset.mem_sigma, Finset.mem_range] at hp
  rcases hp with rfl | ⟨⟨i, j⟩, ⟨hi, hj⟩, rfl⟩
  · omega
  · dsimp only at hi hj ⊢; omega

theorem reps_pairwise_distinguishable (n : ℕ) (p q : ℕ × ℕ)
    (hp : p ∈ reps n) (hq : q ∈ reps n) (hobs : ∀ w, obs p w = obs q w) : p = q := by
  rcases p with ⟨a, b⟩
  have hdom : a + b ≤ n := reps_in_domain n (a, b) hp
  obtain ⟨r, _, huniq⟩ := uniqueRep a b n hdom
  have hp_eq : (a, b) = r := huniq (a, b) ⟨hp, fun _ => rfl⟩
  have hq_eq : q = r := huniq q ⟨hq, fun w => hobs w⟩
  exact hp_eq.trans hq_eq.symm

-- Independent formal proof of shortest-word lower bound:
-- While both B-stocks are >= length of word w (and A agrees), step i shifts A identically
-- and reduces B by at most 1 per step, so no word of length <= b can distinguish (a,b) and (a,c) for b < c!
lemma step_sync (i a b c : ℕ) (hb : 0 < b) (hbc : b ≤ c) :
    ∃ a' b' c', step i (a, b) = (a', b') ∧ step i (a, c) = (a', c') ∧ b - 1 ≤ b' ∧ b' ≤ c' := by
  have hc : 0 < c := by omega
  by_cases h0 : i = 0
  · subst h0
    by_cases ha : 0 < a
    · exact ⟨a + 1, b - 1, c - 1, by simp [step, ha, hb], by simp [step, ha, hc], by omega, by omega⟩
    · exact ⟨a, b, c, by simp [step, ha], by simp [step, ha], by omega, hbc⟩
  · by_cases h1 : i = 1
    · subst h1
      by_cases ha : 2 ≤ a
      · exact ⟨a - 1, b + 1, c + 1, by simp [step, ha], by simp [step, ha], by omega, by omega⟩
      · exact ⟨a, b, c, by simp [step, ha], by simp [step, ha], by omega, hbc⟩
    · by_cases h2 : i = 2
      · subst h2
        by_cases ha : 0 < a
        · exact ⟨a - 1, b + 1, c + 1, by simp [step, ha, hb], by simp [step, ha, hc], by omega, by omega⟩
        · exact ⟨a, b, c, by simp [step, ha], by simp [step, ha], by omega, hbc⟩
      · exact ⟨a, b, c, by simp [step, h0, h1, h2], by simp [step, h0, h1, h2], by omega, hbc⟩

lemma obs_eq_short (w : List ℕ) :
    ∀ a b c : ℕ, w.length ≤ b → b ≤ c → obs (a, b) w = obs (a, c) w := by
  induction w with
  | nil => intro a b c _ _; rfl
  | cons i w ih =>
    intro a b c hlen hbc
    have hb : 0 < b := by simp at hlen; omega
    obtain ⟨a', b', c', h1, h2, hge, hle⟩ := step_sync i a b c hb hbc
    change obs (step i (a, b)) w = obs (step i (a, c)) w
    rw [h1, h2]
    exact ih a' b' c' (by simp at hlen; omega) hle

theorem shortest_word_exact_lower_bound (a b c : ℕ) (hbc : b < c) (w : List ℕ)
    (hdist : obs (a, b) w ≠ obs (a, c) w) : b + 1 ≤ w.length := by
  by_contra hlt
  have hle : w.length ≤ b := by omega
  exact hdist (obs_eq_short w a b c hle (by omega))

#print axioms reps_in_domain
#print axioms reps_pairwise_distinguishable
#print axioms shortest_word_exact_lower_bound

end AntigravityQuotientAudit
