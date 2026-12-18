import Mathlib

namespace RCFClosure

-- Definitional use of Set predicates avoids dependence on executable instances.
def Down {α : Type*} (F : Set α → Set α) (S : Set α) : Set α := S ∩ F S
def Up {α : Type*} (F : Set α → Set α) (S : Set α) : Set α := S ∪ F S

def descend {α : Type*} (F : Set α → Set α) (A : Set α) : ℕ → Set α
  | 0 => A
  | n+1 => Down F (descend F A n)

def ascend {α : Type*} (F : Set α → Set α) (A : Set α) : ℕ → Set α
  | 0 => A
  | n+1 => Up F (ascend F A n)

-- C01: invariant for any internally supported subset of the initial availability.
theorem supported_survives {α : Type*} (F : Set α → Set α)
    (hm : Monotone F) (A S : Set α) (ha : S ⊆ A) (hs : S ⊆ F S) :
    ∀ n, S ⊆ descend F A n := by
  intro n
  induction n with
  | zero => exact ha
  | succ n ih =>
    intro x hx
    exact ⟨ih hx, hm ih (hs hx)⟩

-- C02: once the decreasing iteration stabilizes it is the greatest supported subset.
theorem stable_is_greatest {α : Type*} (F : Set α → Set α)
    (hm : Monotone F) (A : Set α) (n : ℕ)
    (hfix : descend F A (n+1) = descend F A n) :
    descend F A n ⊆ A ∧ descend F A n ⊆ F (descend F A n) ∧
    ∀ S : Set α, S ⊆ A → S ⊆ F S → S ⊆ descend F A n := by
  have subA : ∀ k, descend F A k ⊆ A := by
    intro k
    induction k with
    | zero => exact fun _ hx => hx
    | succ k ih => exact fun _ hx => ih hx.1
  refine ⟨subA n, ?_, ?_⟩
  · intro x hx
    have h : x ∈ descend F A (n+1) := by rw [hfix]; exact hx
    exact h.2
  · intro S ha hs
    exact supported_survives F hm A S ha hs n

-- C03: reducing the initial available set cannot enlarge any stage.
theorem descend_monotone {α : Type*} (F : Set α → Set α)
    (hm : Monotone F) (A B : Set α) (h : A ⊆ B) :
    ∀ n, descend F A n ⊆ descend F B n := by
  intro n
  induction n with
  | zero => exact h
  | succ n ih => exact fun _ hx => ⟨ih hx.1, hm ih hx.2⟩

-- C04: dual induction. Every step is justified in every closed interpretation.
theorem derivation_sound {α : Type*} (F : Set α → Set α)
    (hm : Monotone F) (A M : Set α) (ha : A ⊆ M) (hc : F M ⊆ M) :
    ∀ n, ascend F A n ⊆ M := by
  intro n
  induction n with
  | zero => exact ha
  | succ n ih =>
    intro x hx
    rcases hx with h | h
    · exact ih h
    · exact hc (hm ih h)

-- C05: stabilized upward derivation is the least closed superset of the facts.
theorem stable_is_least {α : Type*} (F : Set α → Set α)
    (hm : Monotone F) (A : Set α) (n : ℕ)
    (hfix : ascend F A (n+1) = ascend F A n) :
    A ⊆ ascend F A n ∧ F (ascend F A n) ⊆ ascend F A n ∧
    ∀ M : Set α, A ⊆ M → F M ⊆ M → ascend F A n ⊆ M := by
  have supA : ∀ k, A ⊆ ascend F A k := by
    intro k
    induction k with
    | zero => exact fun _ hx => hx
    | succ k ih => exact fun _ hx => Or.inl (ih hx)
  refine ⟨supA n, ?_, ?_⟩
  · intro x hx
    have h : x ∈ ascend F A (n+1) := Or.inr hx
    rw [hfix] at h
    exact h
  · intro M ha hc
    exact derivation_sound F hm A M ha hc n

-- C06: a bounded strictly decreasing cardinality cannot persist past its bound.
-- The bridge to finite subsets uses strict cardinal decrease on proper inclusion.
theorem finite_descent_bound (s : ℕ → ℕ) (N : ℕ) (h0 : s 0 ≤ N)
    (h : ∀ k, s (k+1) ≤ s k) : ∃ k ≤ N, s (k+1) = s k := by
  by_contra hn
  push_neg at hn
  have hb : ∀ k, k ≤ N+1 → s k + k ≤ N := by
    intro k
    induction k with
    | zero => intro _; omega
    | succ k ih =>
      intro hk
      have hk' : k ≤ N := by omega
      have hprev := ih (by omega)
      have hle := h k
      have hne := hn k hk'
      omega
  have := hb (N+1) (by omega)
  omega

-- C07: a seedless cycle cannot ground a new conclusion in finite derivation.
theorem no_seed_no_derivation {α : Type*} (F : Set α → Set α)
    (h : F ∅ = ∅) : ∀ n, ascend F ∅ n = ∅ := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih => simp [ascend, Up, ih, h]

-- C08: an actual witness of the formation/persistence distinction.
def swapSupport (S : Set Bool) : Set Bool := {b | (!b) ∈ S}

theorem cycle_persists_not_derived :
    descend swapSupport Set.univ 1 = Set.univ ∧
    ∀ n, ascend swapSupport ∅ n = ∅ := by
  constructor
  · ext b
    simp [descend, Down, swapSupport]
  · apply no_seed_no_derivation
    ext b
    simp [swapSupport]

-- C09: actual finite-set stabilization (not only a cardinal bound).
theorem finset_descent_stabilizes {α : Type*} (s : ℕ → Finset α)
    (h : ∀ n, s (n+1) ⊆ s n) : ∃ k ≤ (s 0).card, s (k+1) = s k := by
  obtain ⟨k, hk, he⟩ := finite_descent_bound (fun j => (s j).card) (s 0).card le_rfl
    (fun j => Finset.card_le_card (h j))
  exact ⟨k, hk, Finset.eq_of_subset_of_card_le (h k) (by omega)⟩

-- C10: finite ascending stabilization with a fixed cardinal bound.
theorem finset_ascent_stabilizes {α : Type*} (s : ℕ → Finset α) (N : ℕ)
    (h : ∀ n, s n ⊆ s (n+1)) (hb : ∀ n, (s n).card ≤ N) :
    ∃ k ≤ N - (s 0).card, s (k+1) = s k := by
  have hm : ∀ j, N - (s (j+1)).card ≤ N - (s j).card := by
    intro j
    have hj := Finset.card_le_card (h j)
    omega
  obtain ⟨k,hk,he⟩ := finite_descent_bound (fun j => N - (s j).card)
    (N - (s 0).card) le_rfl hm
  have heq : (s (k+1)).card = (s k).card := by
    have h1 := hb k
    have h2 := hb (k+1)
    omega
  exact ⟨k,hk,(Finset.eq_of_subset_of_card_le (h k) (by omega)).symm⟩

end RCFClosure
