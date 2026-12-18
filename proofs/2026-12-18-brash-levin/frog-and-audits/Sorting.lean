/-
  Sorting.lean — novelty/validity audit, 2026-12-17 (core Lean 4, no Mathlib)
  Claims from the relevant draft (Levin review) and the relevant draft (frog companion):
  * `adj_swap_inv` : swapping an adjacent strictly descending pair removes exactly one
                     global inversion (for any surrounding prefix/suffix). Classical: Knuth TAOCP 3, §5.2.2.
  * `desc_can_rise` : the paper's local measure (adjacent descents, Zhang–Goldstein–Levin Eq. 3)
                     can rise under such a swap: [2,4,1,3] → [2,1,4,3], 1 → 2, while inversions 3 → 2.
  * Eq. 4 inconsistency: Σ strict ascents / n ≠ 1 − E/n on sorted and constant lists.
  * Exhaustive census (native_decide, i.e. trusts the compiler): over all permutations of
    {0..n-1}, n = 2..8, the number of adjacent descending pairs is 158,323, and the number of
    those swaps that raise the adjacent-descent count is 18,682 (the figures in the Levin review).
  * Selection jump: swapping a non-adjacent inverted pair never raises inversions
    (exhaustive for permutations up to n = 6, native_decide).
-/

namespace Sorting

/-- number of elements of `t` strictly below `h` -/
def below (h : Int) (t : List Int) : Nat := t.countP (fun z => decide (z < h))

/-- global inversion count -/
def inv : List Int → Nat
  | [] => 0
  | h :: t => below h t + inv t

/-- adjacent descents (the paper's E) -/
def desc : List Int → Nat
  | a :: b :: t => (if b < a then 1 else 0) + desc (b :: t)
  | _ => 0

/-- strict ascents (numerator of the paper's S) -/
def asc : List Int → Nat
  | a :: b :: t => (if a < b then 1 else 0) + asc (b :: t)
  | _ => 0

theorem below_swap (h x y : Int) (a b : List Int) :
    below h (a ++ x :: y :: b) = below h (a ++ y :: x :: b) := by
  simp only [below, List.countP_append, List.countP_cons]
  omega

theorem adj_swap_inv (a b : List Int) (x y : Int) (hxy : y < x) :
    inv (a ++ x :: y :: b) = inv (a ++ y :: x :: b) + 1 := by
  induction a with
  | nil =>
    have h2 : ¬ x < y := by omega
    simp only [List.nil_append, inv, below, List.countP_cons, hxy, h2, decide_true,
      decide_false, ite_true, ite_false, Bool.false_eq_true]
    omega
  | cons h t ih =>
    simp only [List.cons_append, inv]
    rw [below_swap h x y t b]
    omega

/-- the local measure can rise while global disorder falls -/
theorem desc_can_rise :
    desc [2,4,1,3] = 1 ∧ desc [2,1,4,3] = 2 ∧ inv [2,4,1,3] = 3 ∧ inv [2,1,4,3] = 2 := by
  decide

/-- Eq. 4: left side asc/n vs right side 1 − E/n, written as numerators over n. -/
theorem eq4_mismatch :
    (asc [1,2,3,4], 4 - desc [1,2,3,4]) = (3, 4) ∧
    (asc [1,1,1,1], 4 - desc [1,1,1,1]) = (0, 4) := by decide

/-! Exhaustive census -/

/-- insert `x` at every position -/
def insertAll (x : Int) : List Int → List (List Int)
  | [] => [[x]]
  | h :: t => (x :: h :: t) :: (insertAll x t).map (h :: ·)

/-- all permutations of [0, …, n-1] -/
def permsN : Nat → List (List Int)
  | 0 => [[]]
  | n + 1 => (permsN n).flatMap (insertAll n)

/-- swap positions i and j -/
def swapAt (l : List Int) (i j : Nat) : List Int :=
  (List.range l.length).map fun k =>
    if k = i then l.getD j 0 else if k = j then l.getD i 0 else l.getD k 0

/-- (eligible adjacent descending swaps, those raising `desc`, those NOT lowering `inv` by exactly 1) -/
def censusN (n : Nat) : Nat × Nat × Nat :=
  (permsN n).foldl (fun acc l =>
    (List.range (l.length - 1)).foldl (fun (a, b, c) i =>
      if l.getD (i+1) 0 < l.getD i 0 then
        let l' := swapAt l i (i+1)
        (a + 1, b + (if desc l' > desc l then 1 else 0), c + (if inv l' + 1 = inv l then 0 else 1))
      else (a, b, c)) acc) (0, 0, 0)

def census : Nat × Nat × Nat :=
  (List.range 7).foldl (fun (a, b, c) k =>
    let (x, y, z) := censusN (k + 2); (a + x, b + y, c + z)) (0, 0, 0)

/-- Figures quoted in the Levin review: 158,323 eligible swaps, 18,682 raise the local count;
    and zero exceptions to "one inversion removed". Uses `native_decide` (trusts compiled code). -/
-- Kernel-checked per-size census (no native code) for n ≤ 6.
theorem census_n2_4 : censusN 2 = (1, 0, 0) ∧ censusN 3 = (6, 0, 0) ∧ censusN 4 = (36, 2, 0) := by
  decide +kernel
set_option maxRecDepth 200000 in
theorem census_n5 : censusN 5 = (240, 20, 0) := by decide +kernel
set_option maxRecDepth 400000 in
theorem census_n6 : censusN 6 = (1800, 180, 0) := by decide +kernel
-- n = 7, 8 exceed the kernel's budget (deterministic timeout / deep recursion, see
-- kernel_trial3.log); they remain native_decide, i.e. they trust the compiler.
-- An independent exhaustive Python count gives the same values (codecheck/sorting_census.py).
theorem census_n7 : censusN 7 = (15120, 1680, 0) := by native_decide
theorem census_n8 : censusN 8 = (141120, 16800, 0) := by native_decide
/-- The review's totals (158,323 eligible swaps; 18,682 raise the local count) as one statement. -/
theorem census_figures : census = (158323, 18682, 0) := by native_decide

/-- Selection-style jump: any swap of an inverted pair (i < j, l[i] > l[j]) strictly lowers
    inversions, exhaustively for permutations of length ≤ 6. -/
def jumpOK (n : Nat) : Bool :=
  (permsN n).all fun l =>
    (List.range n).all fun i => (List.range n).all fun j =>
      !(i < j && decide (l.getD j 0 < l.getD i 0)) || decide (inv (swapAt l i j) < inv l)

theorem jump_lowers : (List.range 7).all jumpOK = true := by decide +kernel

end Sorting

#print axioms Sorting.adj_swap_inv
#print axioms Sorting.desc_can_rise
#print axioms Sorting.eq4_mismatch
#print axioms Sorting.census_n6
#print axioms Sorting.census_n8
#print axioms Sorting.census_figures
#print axioms Sorting.jump_lowers
