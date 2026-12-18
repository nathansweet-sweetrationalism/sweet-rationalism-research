/-
  FrogLemma.lean — novelty/validity audit, 2026-12-17
  Formalizes the bounded-error ("frog") lemma of the relevant draft in core Lean 4
  (no Mathlib). Readings, predictions and the error bound are integers; vectors are
  functions `Fin n → Int`; distance is the maximum coordinate gap (Chebyshev).

  Results:
  * `fits_both_iff`      : a reading within e of both p and q exists  ↔  every coordinate gap ≤ 2e.
                           (The integer witness is a clamp, so the converse holds on the integer
                           grid too; the draft's "midpoint" needs halves only for real readings.)
  * `separated_iff`      : family version over finite lists of predictions.
  * `strong_reading_false` : the stronger paraphrase "predictions within 2e cannot be told apart
                           by ANY data" is FALSE: predictions 2 and 4, e = 1, reading 1 fits only 2.
  * draft fixtures (rival erasure, paired observations, refitting) checked by `decide`.
-/

namespace Frog

/-- reading `r` is within `e` of prediction `p` in every coordinate -/
def Fits {n : Nat} (e : Int) (r p : Fin n → Int) : Prop :=
  ∀ i, p i - e ≤ r i ∧ r i ≤ p i + e

/-- every coordinate gap between `p` and `q` is at most `d` -/
def Close {n : Nat} (d : Int) (p q : Fin n → Int) : Prop :=
  ∀ i, p i - q i ≤ d ∧ q i - p i ≤ d

/-- Integer witness: clamp `p i + e` into `[q i - e, q i + e]`. -/
def witness {n : Nat} (e : Int) (p q : Fin n → Int) : Fin n → Int :=
  fun i => max (q i - e) (min (p i + e) (q i + e))

theorem fits_both_imp_close {n : Nat} (e : Int) (p q r : Fin n → Int)
    (hp : Fits e r p) (hq : Fits e r q) : Close (2 * e) p q := by
  intro i
  have h1 := hp i; have h2 := hq i
  omega

theorem close_imp_fits_both {n : Nat} (e : Int) (he : 0 ≤ e) (p q : Fin n → Int)
    (h : Close (2 * e) p q) : Fits e (witness e p q) p ∧ Fits e (witness e p q) q := by
  constructor <;> intro i <;> have hi := h i <;> simp only [witness] <;> omega

/-- The frog lemma (bounded-error form). -/
theorem fits_both_iff {n : Nat} (e : Int) (he : 0 ≤ e) (p q : Fin n → Int) :
    (∃ r, Fits e r p ∧ Fits e r q) ↔ Close (2 * e) p q := by
  constructor
  · rintro ⟨r, hp, hq⟩; exact fits_both_imp_close e p q r hp hq
  · intro h; exact ⟨_, close_imp_fits_both e he p q h⟩

/-- Family version: some reading is consistent with a member of each family
    iff some cross-family pair is within 2e coordinatewise. -/
theorem separated_iff {n : Nat} (e : Int) (he : 0 ≤ e) (P Q : List (Fin n → Int)) :
    (∃ r, (∃ p ∈ P, Fits e r p) ∧ (∃ q ∈ Q, Fits e r q)) ↔
    (∃ p ∈ P, ∃ q ∈ Q, Close (2 * e) p q) := by
  constructor
  · rintro ⟨r, ⟨p, hpP, hp⟩, ⟨q, hqQ, hq⟩⟩
    exact ⟨p, hpP, q, hqQ, fits_both_imp_close e p q r hp hq⟩
  · rintro ⟨p, hpP, q, hqQ, h⟩
    have w := close_imp_fits_both e he p q h
    exact ⟨_, ⟨p, hpP, w.1⟩, ⟨q, hqQ, w.2⟩⟩

/-- The boundary case is not safe: gap exactly 2e still admits a common reading. -/
example : Fits 1 (fun _ : Fin 1 => (3 : Int)) (fun _ => 2) ∧
          Fits 1 (fun _ : Fin 1 => (3 : Int)) (fun _ => 4) := by
  constructor <;> intro i <;> dsimp only <;> omega

/-- Strong paraphrase refuted: closeness (gap ≤ 2e) does NOT imply that every reading
    fitting one model fits the other. Predictions 2 and 4 with e = 1: reading 1 fits only 2. -/
theorem strong_reading_false :
    ¬ (∀ (e : Int) (p q r : Fin 1 → Int), Close (2 * e) p q → Fits e r p → Fits e r q) := by
  intro h
  have := h 1 (fun _ => 2) (fun _ => 4) (fun _ => 1)
    (by intro i; dsimp only; omega) (by intro i; dsimp only; omega)
  have h0 := (this 0).1
  dsimp only at h0
  omega

/-! Decidable list-based checker reproducing the draft's JavaScript fixtures. -/

def dist : List Int → List Int → Int
  | a :: as, b :: bs => max (if a ≥ b then a - b else b - a) (dist as bs)
  | _, _ => 0

def fitsL (e : Int) (r p : List Int) : Bool := decide (dist r p ≤ e)

def gapSeparated (e : Int) (P Q : List (List Int)) : Bool :=
  P.all fun p => Q.all fun q => decide (dist p q > 2 * e)

def verdict (P Q : List (List Int)) (e : Int) (r : List Int) : Bool × String :=
  let a := P.any (fitsL e r); let b := Q.any (fitsL e r)
  (gapSeparated e P Q,
   if a && b then "both" else if a then "physical only" else if b then "ingression only" else "neither")

example : verdict [[0,1,2]] [[0,1,2]] 0 [0,1,2] = (false, "both") := by decide
example : verdict [[2]] [[6]] 1 [6] = (true, "ingression only") := by decide
example : verdict [[2]] [[4]] 1 [3] = (false, "both") := by decide
example : verdict [[2],[6]] [[6]] 1 [6] = (false, "both") := by decide          -- rival erases win
example : verdict [[2]] [[6]] 1 [10] = (true, "neither") := by decide
example : verdict [[2]] [[6]] 1 [2] = (true, "physical only") := by decide
example : verdict [[0],[2]] [[0]] 0 [0] = (false, "both") := by decide
example : verdict [[0],[2]] [[2]] 0 [2] = (false, "both") := by decide
example : verdict [[0,0],[2,2]] [[0,2]] 0 [0,2] = (true, "ingression only") := by decide  -- shared parameter
example : verdict [[0,0],[0,2],[2,0],[2,2]] [[0,2]] 0 [0,2] = (false, "both") := by decide -- refit per run
example : verdict [[0,0,2]] [[0,1,2]] 0 [0,1,2] = (true, "ingression only") := by decide
/-- Even inside the 2e band a particular reading can discriminate (strong reading fails). -/
example : verdict [[2]] [[4]] 1 [1] = (false, "physical only") := by decide

end Frog

#print axioms Frog.fits_both_iff
#print axioms Frog.separated_iff
#print axioms Frog.strong_reading_false
