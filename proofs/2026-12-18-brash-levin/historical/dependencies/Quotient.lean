import Solution
open SweetBrashAdversarial
namespace TraceAudit
def obs (x : ℕ × ℕ) (w : List ℕ) := (w.foldl (fun z i => step i z) x).1
lemma many (a b n : ℕ) (ha : 0 < a) :
    obs (a,b) (List.replicate n 0) = a + min n b := by
  induction n generalizing a b with
  | zero => simp [obs]
  | succ n ih =>
    rw [List.replicate_succ]
    change obs (step 0 (a,b)) _ = _
    cases b with
    | zero => simp [step,ih a 0 ha]
    | succ b =>
      simp only [step, ite_true,ha,Nat.succ_pos,and_self,Nat.add_sub_cancel]
      rw [ih _ _ (by omega)]
      omega
theorem exactClass (a b u v : ℕ) :
    (∀ w, obs (a,b) w = obs (u,v) w) ↔ a=u ∧ (a=0 ∨ b=v) := by
  constructor
  · intro h
    have e : a=u := h []
    subst u
    refine ⟨rfl, ?_⟩
    by_cases z : a=0
    · exact Or.inl z
    have h' := h (List.replicate (b+v) 0)
    rw [many _ _ _ (by omega), many _ _ _ (by omega)] at h'
    omega
  · rintro ⟨rfl,z|rfl⟩ w
    · subst a
      simp [obs,zero_trap]
    · rfl
def reps (n : ℕ) : Finset (ℕ × ℕ) :=
  insert (0,0) (((Finset.range n).sigma (fun i => Finset.range (n-i))).image
    (fun p => (p.fst+1,p.snd)))
theorem size (n : ℕ) : 2 * (reps n).card = 2 + n*(n+1) := by
  have inj : Function.Injective (fun p : Σ _i : ℕ, ℕ => (p.fst+1,p.snd)) := by
    rintro ⟨i,j⟩ ⟨k,l⟩ h
    simp at h
    rcases h with ⟨rfl,rfl⟩
    rfl
  unfold reps
  rw [Finset.card_insert_of_notMem (by simp),Finset.card_image_of_injective _ inj,Finset.card_sigma]
  simp only [Finset.card_range]
  rw [← Finset.sum_range_reflect (fun i => n-i)]
  have z : ∑ i ∈ Finset.range n, (n-(n-1-i)) = ∑ i ∈ Finset.range n, (i+1) :=
    Finset.sum_congr rfl fun i hi => by have := Finset.mem_range.mp hi; omega
  rw [z, Finset.sum_add_distrib]
  simp only [Finset.sum_const,Finset.card_range,smul_eq_mul,mul_one]
  have h : 2 * (∑ i ∈ Finset.range n, i) = n*(n-1) := by
    clear z
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Finset.sum_range_succ]
      cases n <;> simp_all <;> nlinarith
  cases n <;> simp_all <;> nlinarith
theorem uniqueRep (a b n : ℕ) (bound : a+b ≤ n) :
    ∃! p ∈ reps n, ∀ w, obs (a,b) w = obs p w := by
  have mem (i j : ℕ) : (i,j) ∈ reps n ↔ (i=0 ∧ j=0) ∨ (0 < i ∧ i+j ≤ n) := by
    simp [reps,Finset.mem_sigma]
    constructor
    · rintro (e|⟨k,h,g⟩)
      · exact Or.inl e
      · right; omega
    · rintro (e|⟨h,g⟩)
      · exact Or.inl e
      · exact Or.inr ⟨i-1,by omega,by omega⟩
  refine ⟨(a,if a=0 then 0 else b), ?_, ?_⟩
  · dsimp only
    rw [mem,exactClass]
    split <;> omega
  · rintro ⟨i,j⟩ ⟨h,e⟩
    rw [mem] at h
    rw [exactClass] at e
    simp only [Prod.mk.injEq]
    split <;> omega
#print axioms exactClass
#print axioms size
#print axioms uniqueRep
end TraceAudit
