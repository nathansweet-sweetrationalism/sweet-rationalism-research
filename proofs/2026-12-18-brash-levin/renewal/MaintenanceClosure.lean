import Lean

namespace BrashMaintenance

def Viable (c : Nat → Int) (floor : Int) : Prop :=
  ∀ n, floor ≤ c n

/-- A sufficient invariant, conditional on the step bound for all times. -/
theorem sustained_of_invariant (c : Nat → Int) (floor : Int)
    (initial : floor ≤ c 0)
    (step : ∀ n, floor ≤ c n → floor ≤ c (n+1)) : Viable c floor := by
  intro n
  induction n with
  | zero => exact initial
  | succ n ih => exact step n ih

/-- A decrease budget bounds the blocked arm at any finite horizon. -/
theorem blocked_upper (c : Nat → Int) (d : Int)
    (step : ∀ n, c (n+1) ≤ c n - d) (n : Nat) :
    c n ≤ c 0 - d * (n : Int) := by
  induction n with
  | zero => simp
  | succ n ih =>
    have hn := step n
    have hc : ((n+1 : Nat) : Int) = (n : Int) + 1 := by omega
    rw [hc, Int.mul_add, Int.mul_one]
    omega

theorem blocked_crosses (c : Nat → Int) (d floor : Int)
    (step : ∀ n, c (n+1) ≤ c n - d) (n : Nat)
    (margin : c 0 - floor < d * (n : Int)) : c n < floor := by
  have h := blocked_upper c d step n
  omega

/-- Positive conservative increments may prove recovery by a chosen horizon. -/
theorem rescue_recovers (c : Nat → Int) (d floor : Int)
    (step : ∀ n, c n + d ≤ c (n+1)) (n : Nat)
    (margin : floor - c 0 ≤ d * (n : Int)) : floor ≤ c n := by
  have h : ∀ k : Nat, c 0 + d * (k : Int) ≤ c k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      have hk := step k
      have hc : ((k+1 : Nat) : Int) = (k : Int) + 1 := by omega
      rw [hc, Int.mul_add, Int.mul_one]
      omega
  have hn := h n
  omega

/-- Identical finite observations do not imply identical indefinite viability. -/
theorem finite_prefix_not_indefinite (H : Nat) (floor : Int) :
    ∃ stable failing : Nat → Int,
      (∀ t ≤ H, stable t = failing t) ∧ Viable stable floor ∧
      failing (H+1) < floor := by
  refine ⟨fun _ => floor, fun t => if t ≤ H then floor else floor-1, ?_, ?_, ?_⟩
  · intro t ht
    simp [ht]
  · intro t
    exact Int.le_refl floor
  · have h : ¬ H+1 ≤ H := by omega
    simp only [if_neg h]
    omega

end BrashMaintenance

namespace BrashClosure

def ClosedWithin {V : Type} (edge : V → V → Prop) (member : V → Prop) : Prop :=
  ∀ i, member i →
    (∃ j, member j ∧ j ≠ i ∧ edge j i) ∧
    (∃ k, member k ∧ k ≠ i ∧ edge i k)

def Overall {V : Type} (edge : V → V → Prop) : Prop :=
  ClosedWithin edge (fun _ => True)

def Splits {V : Type} (edge : V → V → Prop) : Prop :=
  ∃ s : V → Prop, (∃ i, s i) ∧ (∃ j, ¬ s j) ∧
    ClosedWithin edge s ∧ ClosedWithin edge (fun i => ¬ s i)

def Strict {V : Type} (edge : V → V → Prop) : Prop :=
  Overall edge ∧ ¬ Splits edge

def loneCycle (i j : Fin 3) : Prop :=
  (i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 0)

def twoPairs (i j : Fin 4) : Prop :=
  ((i = 0 ∧ j = 1) ∨ (i = 1 ∧ j = 0)) ∨
  ((i = 2 ∧ j = 3) ∨ (i = 3 ∧ j = 2))

def firstPair (i : Fin 4) : Prop := i = 0 ∨ i = 1

theorem local_return_not_overall :
    loneCycle 0 1 ∧ loneCycle 1 0 ∧ ¬ Overall loneCycle := by
  have h : loneCycle 0 1 ∧ loneCycle 1 0 := by simp [loneCycle]
  refine ⟨h.1, h.2, ?_⟩
  intro c
  obtain ⟨j, _, _, hji⟩ := (c 2 trivial).1
  have hn : ∀ j : Fin 3, ¬ loneCycle j 2 := by simp [loneCycle]
  exact hn j hji

private theorem pairs_closed (s : Fin 4 → Prop)
    (h01 : s 0 ↔ s 1) (h23 : s 2 ↔ s 3) : ClosedWithin twoPairs s := by
  intro i hi
  have hc : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by
    have lt := i.isLt
    simp only [Fin.ext_iff, Fin.val_zero, Fin.val_one]
    omega
  rcases hc with h0 | h1 | h2 | h3
  · subst i
    exact ⟨⟨1, h01.mp hi, by decide, by simp [twoPairs]⟩,
      ⟨1, h01.mp hi, by decide, by simp [twoPairs]⟩⟩
  · subst i
    exact ⟨⟨0, h01.mpr hi, by decide, by simp [twoPairs]⟩,
      ⟨0, h01.mpr hi, by decide, by simp [twoPairs]⟩⟩
  · subst i
    exact ⟨⟨3, h23.mp hi, by decide, by simp [twoPairs]⟩,
      ⟨3, h23.mp hi, by decide, by simp [twoPairs]⟩⟩
  · subst i
    exact ⟨⟨2, h23.mpr hi, by decide, by simp [twoPairs]⟩,
      ⟨2, h23.mpr hi, by decide, by simp [twoPairs]⟩⟩

theorem overall_not_strict : Overall twoPairs ∧ ¬ Strict twoPairs := by
  have o : Overall twoPairs := pairs_closed _ (by simp) (by simp)
  have left : ClosedWithin twoPairs firstPair :=
    pairs_closed _ (by simp [firstPair]) (by simp [firstPair])
  have right : ClosedWithin twoPairs (fun i => ¬ firstPair i) :=
    pairs_closed _ (by simp [firstPair]) (by simp [firstPair])
  have l0 : firstPair 0 := by simp [firstPair]
  have r2 : ¬ firstPair 2 := by simp [firstPair]
  exact ⟨o, fun h => h.2 ⟨firstPair, ⟨0,l0⟩, ⟨2,r2⟩, left, right⟩⟩

end BrashClosure
