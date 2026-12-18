import HorizonBridge_Blind
import Mathlib

open scoped BigOperators
open SweetBrashAdversarial TraceAudit AntigravityQuotientAudit RCFHorizon

namespace ObligationsU01U03

-- ============================================================
-- U01: General finite-horizon chemical quotient cardinality
-- ============================================================

def horizonReps (N T : ℕ) : Finset (ℕ × ℕ) :=
  insert (0, 0) (((Finset.range N).sigma (fun i => Finset.range (min T (N - 1 - i) + 1))).image
    (fun p => (p.fst + 1, p.snd)))

lemma mem_horizonReps (N T a b : ℕ) :
    (a, b) ∈ horizonReps N T ↔ (a = 0 ∧ b = 0) ∨ (0 < a ∧ a + b ≤ N ∧ b ≤ T) := by
  simp only [horizonReps, Finset.mem_insert, Prod.mk.injEq, Finset.mem_image,
    Finset.mem_sigma, Finset.mem_range]
  constructor
  · rintro (⟨rfl, rfl⟩ | ⟨⟨i, j⟩, ⟨hi, hj⟩, h1, h2⟩)
    · exact Or.inl ⟨rfl, rfl⟩
    · dsimp only at hi hj h1 h2
      right
      omega
  · rintro (⟨rfl, rfl⟩ | ⟨ha, hab, hbt⟩)
    · exact Or.inl ⟨rfl, rfl⟩
    · right
      refine ⟨⟨a - 1, b⟩, ⟨?_, ?_⟩, ?_, rfl⟩ <;> dsimp only <;> omega

theorem U01a_horizon_uniqueRep (a b N T : ℕ) (hbound : a + b ≤ N) :
    ∃! p ∈ horizonReps N T, ∀ w : List ℕ, w.length ≤ T → obs (a, b) w = obs p w := by
  refine ⟨(a, if a = 0 then 0 else min b T), ?_, ?_⟩
  · constructor
    · rw [mem_horizonReps]
      split_ifs with hz
      · exact Or.inl ⟨hz, rfl⟩
      · right; refine ⟨by omega, ?_, min_le_right _ _⟩; omega
    · rw [finite_horizon_exact]
      refine ⟨rfl, ?_⟩
      split_ifs with hz
      · exact Or.inl hz
      · right; omega
  · rintro ⟨u, v⟩ ⟨hmem, heq⟩
    rw [mem_horizonReps] at hmem
    rw [finite_horizon_exact] at heq
    rcases heq with ⟨rfl, hz | hmin⟩
    · simp only [hz, ite_true, Prod.mk.injEq, true_and]
      rcases hmem with ⟨_, rfl⟩ | ⟨hpos, _, _⟩
      · rfl
      · omega
    · by_cases hz : a = 0
      · simp only [hz, ite_true, Prod.mk.injEq, true_and]
        rcases hmem with ⟨_, rfl⟩ | ⟨hpos, _, _⟩
        · rfl
        · omega
      · simp only [hz, ite_false, Prod.mk.injEq, true_and]
        rcases hmem with ⟨ha0, _⟩ | ⟨_, _, hvt⟩
        · exact absurd ha0 hz
        · omega

private lemma two_mul_sum_min (N T : ℕ) :
    2 * (∑ k ∈ Finset.range N, min T k) + min T N * (min T N + 1) = 2 * min T N * N := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.sum_range_succ]
    by_cases h : N < T
    · have h1 : min T N = N := min_eq_right (by omega)
      have h2 : min T (N + 1) = N + 1 := min_eq_right (by omega)
      rw [h1] at ih ⊢
      rw [h2]
      nlinarith
    · have h1 : min T N = T := min_eq_left (by omega)
      have h2 : min T (N + 1) = T := min_eq_left (by omega)
      rw [h1] at ih ⊢
      rw [h2]
      nlinarith

theorem U01b_horizon_cardinality_exact (N T : ℕ) :
    2 * (horizonReps N T).card + min T N * (min T N + 1) =
      2 + 2 * N + 2 * min T N * N := by
  have inj : Function.Injective (fun p : Σ _i : ℕ, ℕ => (p.fst + 1, p.snd)) := by
    rintro ⟨i, j⟩ ⟨k, l⟩ h
    simp only [Prod.mk.injEq] at h
    rcases h with ⟨h1, rfl⟩
    have : i = k := by omega
    subst this
    rfl
  unfold horizonReps
  rw [Finset.card_insert_of_notMem (by simp), Finset.card_image_of_injective _ inj, Finset.card_sigma]
  simp only [Finset.card_range]
  have href : ∑ i ∈ Finset.range N, (min T (N - 1 - i) + 1) =
      ∑ k ∈ Finset.range N, (min T k + 1) := by
    rw [← Finset.sum_range_reflect (fun k => min T k + 1) N]
  rw [href, Finset.sum_add_distrib]
  simp only [Finset.sum_const, Finset.card_range, smul_eq_mul, mul_one]
  have hsum := two_mul_sum_min N T
  omega

theorem U01c_horizon_cardinality_formula (N T : ℕ) :
    (horizonReps N T).card = 1 + N + min T N * N - min T N * (min T N + 1) / 2 := by
  have hex := U01b_horizon_cardinality_exact N T
  rcases Nat.even_mul_succ_self (min T N) with ⟨k, hk⟩
  have h2 : min T N * (min T N + 1) = 2 * k := by omega
  have hdiv : min T N * (min T N + 1) / 2 = k := by omega
  have hmul : 2 * min T N * N = 2 * (min T N * N) := by ring
  rw [h2, hmul] at hex
  rw [hdiv]
  omega

-- ============================================================
-- U02: Four distinct nonneutral assay injectivity
-- ============================================================

noncomputable def assayG (z : Fin 6 → ℝ) (r : ℝ) : ℝ :=
  ∑ m : Fin 6, z m * (r * ((m.1 : ℝ) + 1)) / ((6 - ((m.1 : ℝ) + 1)) + r * ((m.1 : ℝ) + 1))

private noncomputable def assayPole (i : Fin 5) : ℝ :=
  (5 - (i.1 : ℝ)) / ((i.1 : ℝ) + 1)

private lemma assayPole_pos (i : Fin 5) : 0 < assayPole i := by
  fin_cases i <;> norm_num [assayPole]

private lemma assayPole_inj : Function.Injective assayPole := by
  intro i j h
  fin_cases i <;> fin_cases j <;> first | rfl | (norm_num [assayPole] at h)

theorem U02_four_assay_injectivity (z : Fin 6 → ℝ)
    (hsum : ∑ m : Fin 6, z m = 0)
    (hmean : ∑ m : Fin 6, ((m.1 : ℝ) + 1) * z m = 0)
    (r : Fin 4 → ℝ)
    (hr_pos : ∀ j, 0 < r j)
    (hr_ne1 : ∀ j, r j ≠ 1)
    (hr_inj : Function.Injective r)
    (hzero : ∀ j, assayG z (r j) = 0) :
    ∀ m : Fin 6, z m = 0 := by
  classical
  let Q : Polynomial ℝ :=
    ∑ i : Fin 5, Polynomial.C (assayPole i * z i.castSucc) *
      ∏ k ∈ Finset.univ.erase i, (Polynomial.X + Polynomial.C (assayPole k))
  -- Step 1: natDegree Q <= 4
  have hQ_deg : Q.natDegree ≤ 4 := by
    refine Polynomial.natDegree_sum_le_of_forall_le _ _ fun i _ => ?_
    calc (Polynomial.C (assayPole i * z i.castSucc) *
            ∏ k ∈ Finset.univ.erase i, (Polynomial.X + Polynomial.C (assayPole k))).natDegree
        ≤ (Polynomial.C (assayPole i * z i.castSucc)).natDegree +
            (∏ k ∈ Finset.univ.erase i, (Polynomial.X + Polynomial.C (assayPole k))).natDegree :=
          Polynomial.natDegree_mul_le
      _ ≤ 0 + ∑ k ∈ Finset.univ.erase i, (Polynomial.X + Polynomial.C (assayPole k)).natDegree := by
          rw [Polynomial.natDegree_C]
          exact Nat.add_le_add_left (Polynomial.natDegree_prod_le _ _) 0
      _ ≤ 0 + ∑ _k ∈ Finset.univ.erase i, 1 := by
          refine Nat.add_le_add_left (Finset.sum_le_sum fun k _ => ?_) 0
          rw [Polynomial.natDegree_X_add_C]
      _ = 4 := by
          simp [Finset.card_erase_of_mem (Finset.mem_univ i)]
  -- Step 2: Evaluation identity for Q at any x > 0
  have hQ_eval_formula : ∀ x : ℝ,
      Q.eval x = ∑ i : Fin 5, (assayPole i * z i.castSucc) *
        ∏ k ∈ Finset.univ.erase i, (x + assayPole k) := by
    intro x
    change (Polynomial.evalRingHom x) Q = _
    simp only [Q, map_sum, map_mul, map_prod, map_add, Polynomial.coe_evalRingHom,
      Polynomial.eval_C, Polynomial.eval_X]
  have hQ_eval : ∀ x : ℝ, 0 < x → Q.eval x = -(∏ k : Fin 5, (x + assayPole k)) * assayG z x := by
    intro x hx
    have hterm : ∀ i : Fin 5,
        z i.castSucc * (x * ((i.1 : ℝ) + 1)) /
          ((6 - ((i.1 : ℝ) + 1)) + x * ((i.1 : ℝ) + 1)) =
        z i.castSucc - (assayPole i * z i.castSucc) / (x + assayPole i) := by
      intro i
      fin_cases i <;> unfold assayPole <;> dsimp only <;>
        (have h1 : (0 : ℝ) < x := hx; field_simp; ring)
    have hlast : z (Fin.last 5) * (x * ((5 : ℝ) + 1)) / ((6 - ((5 : ℝ) + 1)) + x * ((5 : ℝ) + 1)) =
        z (Fin.last 5) := by
      have hx0 : x ≠ 0 := ne_of_gt hx
      field_simp
      ring
    have hG : assayG z x = - ∑ i : Fin 5, (assayPole i * z i.castSucc) / (x + assayPole i) := by
      unfold assayG
      rw [Fin.sum_univ_castSucc]
      simp only [Fin.val_last, Fin.val_castSucc, Nat.cast_ofNat]
      rw [hlast]
      have hsum5 : ∑ i : Fin 5,
          z i.castSucc * (x * ((i.1 : ℝ) + 1)) / ((6 - ((i.1 : ℝ) + 1)) + x * ((i.1 : ℝ) + 1)) =
          ∑ i : Fin 5, (z i.castSucc - (assayPole i * z i.castSucc) / (x + assayPole i)) :=
        Finset.sum_congr rfl fun i _ => hterm i
      rw [hsum5, Finset.sum_sub_distrib]
      have hsum_split : (∑ i : Fin 5, z i.castSucc) + z (Fin.last 5) = 0 := by
        simpa [Fin.sum_univ_castSucc] using hsum
      linarith
    rw [hQ_eval_formula x, hG, mul_neg, neg_mul, neg_neg, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    have hden : x + assayPole i ≠ 0 := by linarith [assayPole_pos i]
    rw [← Finset.mul_prod_erase Finset.univ (fun k => x + assayPole k) (Finset.mem_univ i)]
    field_simp
  -- Step 3: Q vanishes at 1 and at all r j
  have hG1 : assayG z 1 = 0 := by
    unfold assayG
    have h1 : ∀ m : Fin 6,
        z m * (1 * ((m.1 : ℝ) + 1)) / ((6 - ((m.1 : ℝ) + 1)) + 1 * ((m.1 : ℝ) + 1)) =
        (1 / 6 : ℝ) * (((m.1 : ℝ) + 1) * z m) := by
      intro m; ring
    simp_rw [h1, ← Finset.mul_sum, hmean, mul_zero]
  have hQ1 : Q.eval 1 = 0 := by
    rw [hQ_eval 1 one_pos, hG1, mul_zero]
  have hQr : ∀ j : Fin 4, Q.eval (r j) = 0 := by
    intro j
    rw [hQ_eval (r j) (hr_pos j), hzero j, mul_zero]
  -- Step 4: 5 distinct roots imply Q = 0
  have hQ_zero : Q = 0 := by
    by_contra hne
    let S : Finset ℝ := insert 1 (Finset.univ.image r)
    have h1_not : (1 : ℝ) ∉ Finset.univ.image r := by
      simp only [Finset.mem_image, Finset.mem_univ, true_and, not_exists]
      exact hr_ne1
    have hScard : S.card = 5 := by
      rw [Finset.card_insert_of_notMem h1_not, Finset.card_image_of_injective _ hr_inj,
        Finset.card_univ, Fintype.card_fin]
    have hSsub : S ⊆ Q.roots.toFinset := by
      intro x hx
      rw [Multiset.mem_toFinset, Polynomial.mem_roots hne, Polynomial.IsRoot.def]
      simp only [S, Finset.mem_insert, Finset.mem_image, Finset.mem_univ, true_and] at hx
      rcases hx with rfl | ⟨j, rfl⟩
      · exact hQ1
      · exact hQr j
    have hle1 : S.card ≤ Q.roots.toFinset.card := Finset.card_le_card hSsub
    have hle2 : Q.roots.toFinset.card ≤ Q.roots.card := Multiset.toFinset_card_le _
    have hle3 : Q.roots.card ≤ Q.natDegree := Polynomial.card_roots' Q
    omega
  -- Step 5: Evaluate Q = 0 at each negative pole -assayPole j
  have hz5 : ∀ j : Fin 5, z j.castSucc = 0 := by
    intro j
    have hev : Q.eval (-assayPole j) = 0 := by rw [hQ_zero, Polynomial.eval_zero]
    rw [hQ_eval_formula (-assayPole j)] at hev
    rw [Finset.sum_eq_single j] at hev
    · have hpne : assayPole j ≠ 0 := ne_of_gt (assayPole_pos j)
      have hprodne : (∏ k ∈ Finset.univ.erase j, (-assayPole j + assayPole k)) ≠ 0 := by
        rw [Finset.prod_ne_zero_iff]
        intro k hk
        have hkj : k ≠ j := Finset.ne_of_mem_erase hk
        intro heq
        apply hkj
        apply assayPole_inj
        linarith
      have hmul : assayPole j * z j.castSucc = 0 := (mul_eq_zero.mp hev).resolve_right hprodne
      exact (mul_eq_zero.mp hmul).resolve_left hpne
    · intro i _ hij
      have hj_in : j ∈ Finset.univ.erase i := Finset.mem_erase.mpr ⟨hij.symm, Finset.mem_univ j⟩
      have hprod0 : (∏ k ∈ Finset.univ.erase i, (-assayPole j + assayPole k)) = 0 :=
        Finset.prod_eq_zero hj_in (by ring)
      rw [hprod0, mul_zero]
    · intro hj
      exact absurd (Finset.mem_univ j) hj
  -- Step 6: Conclude z (Fin.last 5) = 0 from sum = 0
  have hz_last : z (Fin.last 5) = 0 := by
    rw [Fin.sum_univ_castSucc] at hsum
    have h0 : ∑ i : Fin 5, z i.castSucc = 0 := Finset.sum_eq_zero fun i _ => hz5 i
    linarith
  intro m
  refine Fin.lastCases hz_last hz5 m

-- ============================================================
-- U03: ST4 unique continuum oscillatory threshold
-- ============================================================

def a_st4 (d : ℝ) : ℝ := d^2 + d
noncomputable def b_st4 (d : ℝ) : ℝ := d^2 / 10 + 2 * d / 5 + 1 / 10
noncomputable def c_st4 (d : ℝ) : ℝ := (81 * d - 62) / 50

noncomputable def P_st4 (d K : ℝ) : ℝ :=
  a_st4 d * K^3 + b_st4 d * K^2 + c_st4 d * K + 17 / 500

noncomputable def dP_st4 (d K : ℝ) : ℝ :=
  3 * a_st4 d * K^2 + 2 * b_st4 d * K + c_st4 d

noncomputable def Kstar_st4 (d : ℝ) : ℝ :=
  max 0 ((-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d))

noncomputable def minP_st4 (d : ℝ) : ℝ := P_st4 d (Kstar_st4 d)

theorem U03a_strict_mono_d {d1 d2 K : ℝ} (hd1 : 0 < d1) (h12 : d1 < d2) (hK : 0 < K) :
    P_st4 d1 K < P_st4 d2 K := by
  have hdiff : P_st4 d2 K - P_st4 d1 K =
      (d2 - d1) * K * ((d1 + d2 + 1) * K^2 + (d1 + d2 + 4) / 10 * K + 81 / 50) := by
    unfold P_st4 a_st4 b_st4 c_st4; ring
  have hpos : 0 < (d2 - d1) * K * ((d1 + d2 + 1) * K^2 + (d1 + d2 + 4) / 10 * K + 81 / 50) := by
    have h1 : 0 < d2 - d1 := by linarith
    have h2 : 0 < (d1 + d2 + 1) * K^2 + (d1 + d2 + 4) / 10 * K + 81 / 50 := by nlinarith
    positivity
  linarith

theorem U03b_strict_convex_K {d : ℝ} (hd : 0 < d) :
    StrictConvexOn ℝ (Set.Ici 0) (P_st4 d) := by
  refine ⟨convex_Ici 0, ?_⟩
  intro x hx y hy hxy a b ha hb hab
  simp only [Set.mem_Ici] at hx hy
  simp only [smul_eq_mul]
  have hid : a * P_st4 d x + b * P_st4 d y - P_st4 d (a * x + b * y) =
      a * b * (x - y)^2 * (a_st4 d * ((1 + a) * x + (1 + b) * y) + b_st4 d) := by
    have ha' : a = 1 - b := by linarith
    rw [ha']
    unfold P_st4 a_st4 b_st4 c_st4
    ring
  have hxy2 : 0 < (x - y)^2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hxy)
  have ha_pos : 0 < a_st4 d := by unfold a_st4; nlinarith
  have hb_pos : 0 < b_st4 d := by unfold b_st4; nlinarith
  have hlin : 0 ≤ a_st4 d * ((1 + a) * x + (1 + b) * y) := by positivity
  have hpos : 0 < a * b * (x - y)^2 * (a_st4 d * ((1 + a) * x + (1 + b) * y) + b_st4 d) := by
    have hsum : 0 < a_st4 d * ((1 + a) * x + (1 + b) * y) + b_st4 d := by linarith
    positivity
  linarith

private lemma P_st4_taylor (d K K0 : ℝ) :
    P_st4 d K - P_st4 d K0 =
      dP_st4 d K0 * (K - K0) + (a_st4 d * K + 2 * a_st4 d * K0 + b_st4 d) * (K - K0)^2 := by
  unfold P_st4 dP_st4; ring

theorem U03c_unique_global_minimizer {d : ℝ} (hd : 0 < d) :
    0 ≤ Kstar_st4 d ∧
    (∀ K : ℝ, 0 ≤ K → P_st4 d (Kstar_st4 d) ≤ P_st4 d K) ∧
    (∀ K : ℝ, 0 ≤ K → K ≠ Kstar_st4 d → P_st4 d (Kstar_st4 d) < P_st4 d K) := by
  have ha_pos : 0 < a_st4 d := by unfold a_st4; nlinarith
  have hb_pos : 0 < b_st4 d := by unfold b_st4; nlinarith
  have hK0 : 0 ≤ Kstar_st4 d := le_max_left _ _
  have hstrict : ∀ K : ℝ, 0 ≤ K → K ≠ Kstar_st4 d → P_st4 d (Kstar_st4 d) < P_st4 d K := by
    intro K hK hne
    rw [← sub_pos, P_st4_taylor d K (Kstar_st4 d)]
    have hsq : 0 < (K - Kstar_st4 d)^2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hne)
    have hcoeff : 0 < a_st4 d * K + 2 * a_st4 d * Kstar_st4 d + b_st4 d := by nlinarith
    have hquad : 0 < (a_st4 d * K + 2 * a_st4 d * Kstar_st4 d + b_st4 d) * (K - Kstar_st4 d)^2 :=
      mul_pos hcoeff hsq
    by_cases hc : c_st4 d < 0
    · have hdisc : 0 ≤ (b_st4 d)^2 - 3 * a_st4 d * c_st4 d := by nlinarith
      have hsqrt_gt : b_st4 d < Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d) := by
        calc b_st4 d = Real.sqrt ((b_st4 d)^2) := (Real.sqrt_sq (le_of_lt hb_pos)).symm
          _ < Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d) :=
              Real.sqrt_lt_sqrt (sq_nonneg _) (by nlinarith)
      have hroot_pos : 0 < (-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d) :=
        div_pos (by linarith) (by linarith)
      have hKeq : Kstar_st4 d = (-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d) :=
        max_eq_right (le_of_lt hroot_pos)
      have hdP0 : dP_st4 d (Kstar_st4 d) = 0 := by
        rw [hKeq]
        unfold dP_st4
        have ha3 : 3 * a_st4 d ≠ 0 := by linarith
        have hsq_rt : (Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d))^2 =
            (b_st4 d)^2 - 3 * a_st4 d * c_st4 d := Real.sq_sqrt hdisc
        field_simp
        nlinarith
      rw [hdP0, zero_mul, zero_add]
      exact hquad
    · push Not at hc
      have hsqrt_le : Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d) ≤ b_st4 d := by
        calc Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)
            ≤ Real.sqrt ((b_st4 d)^2) := Real.sqrt_le_sqrt (by nlinarith)
          _ = b_st4 d := Real.sqrt_sq (le_of_lt hb_pos)
      have hroot_le0 : (-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d) ≤ 0 :=
        div_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
      have hKeq : Kstar_st4 d = 0 := max_eq_left hroot_le0
      have hdP_nonneg : 0 ≤ dP_st4 d (Kstar_st4 d) := by
        rw [hKeq]; unfold dP_st4; linarith
      have hKpos : 0 ≤ K - Kstar_st4 d := by rw [hKeq]; linarith
      nlinarith
  refine ⟨hK0, ?_, hstrict⟩
  intro K hK
  by_cases hne : K = Kstar_st4 d
  · subst hne; exact le_rfl
  · exact le_of_lt (hstrict K hK hne)

theorem U03d_coercive {d : ℝ} (hd : 0 < d) :
    ∀ M : ℝ, ∃ K0 : ℝ, 0 ≤ K0 ∧ ∀ K : ℝ, K0 ≤ K → M ≤ P_st4 d K := by
  intro M
  have ha_pos : 0 < a_st4 d := by unfold a_st4; nlinarith
  have hb_pos : 0 < b_st4 d := by unfold b_st4; nlinarith
  let K0 : ℝ := max 1 (max (|c_st4 d| / a_st4 d + 1) (|M| / a_st4 d + 1))
  refine ⟨K0, le_trans zero_le_one (le_max_left _ _), fun K hK => ?_⟩
  have hK1 : 1 ≤ K := le_trans (le_max_left _ _) hK
  have hKc : |c_st4 d| / a_st4 d + 1 ≤ K :=
    le_trans (le_trans (le_max_left _ _) (le_max_right _ _)) hK
  have hKM : |M| / a_st4 d + 1 ≤ K :=
    le_trans (le_trans (le_max_right _ _) (le_max_right _ _)) hK
  have h1 : |c_st4 d| + a_st4 d ≤ a_st4 d * K := by
    have := mul_le_mul_of_nonneg_left hKc (le_of_lt ha_pos)
    have ha0 : a_st4 d ≠ 0 := ne_of_gt ha_pos
    field_simp at this
    linarith
  have h2 : |M| + a_st4 d ≤ a_st4 d * K := by
    have := mul_le_mul_of_nonneg_left hKM (le_of_lt ha_pos)
    have ha0 : a_st4 d ≠ 0 := ne_of_gt ha_pos
    field_simp at this
    linarith
  have hK2 : K ≤ K^2 := by nlinarith
  have hK3 : K^2 ≤ K^3 := by nlinarith
  have hc_abs : -|c_st4 d| ≤ c_st4 d := neg_abs_le _
  have hM_abs : M ≤ |M| := le_abs_self _
  unfold P_st4
  nlinarith

theorem U03e_endpoint_below_negative :
    P_st4 (59167 / 100000) (263 / 1250) < 0 := by
  unfold P_st4 a_st4 b_st4 c_st4
  norm_num

theorem U03f_endpoint_above_positive (K : ℝ) (hK : 0 ≤ K) :
    0 < P_st4 (59168 / 100000) K := by
  let dR : ℝ := 59168 / 100000
  let KR : ℝ := 263 / 1250
  change 0 < P_st4 dR K
  have ht : P_st4 dR K =
      a_st4 dR * K * (K - KR)^2 +
      ((2 * a_st4 dR * KR + b_st4 dR) * (K - KR)^2 + dP_st4 dR KR * (K - KR) + P_st4 dR KR) := by
    have := P_st4_taylor dR K KR
    linarith
  have hfirst : 0 ≤ a_st4 dR * K * (K - KR)^2 := by
    have ha : 0 < a_st4 dR := by unfold a_st4; norm_num [dR]
    positivity
  have hquad : 0 < (2 * a_st4 dR * KR + b_st4 dR) * (K - KR)^2 + dP_st4 dR KR * (K - KR) + P_st4 dR KR := by
    have hA : 0 < 2 * a_st4 dR * KR + b_st4 dR := by
      unfold a_st4 b_st4; norm_num [dR, KR]
    have hdisc : 0 < 4 * (2 * a_st4 dR * KR + b_st4 dR) * P_st4 dR KR - (dP_st4 dR KR)^2 := by
      unfold P_st4 dP_st4 a_st4 b_st4 c_st4; norm_num [dR, KR]
    nlinarith [sq_nonneg (2 * (2 * a_st4 dR * KR + b_st4 dR) * (K - KR) + dP_st4 dR KR)]
  linarith

theorem U03g_unique_threshold :
    ∃! dStar : ℝ, 0 < dStar ∧ minP_st4 dStar = 0 ∧
      (59167 / 100000 < dStar ∧ dStar < 59168 / 100000) ∧
      (0 < Kstar_st4 dStar) ∧
      (∀ d : ℝ, 0 < d → d < dStar → ∃ K : ℝ, 0 < K ∧ P_st4 d K < 0) ∧
      (∀ d : ℝ, dStar < d → ∀ K : ℝ, 0 ≤ K → 0 < P_st4 d K) ∧
      (∀ K : ℝ, 0 ≤ K → 0 ≤ P_st4 dStar K) ∧
      (∀ K : ℝ, 0 ≤ K → P_st4 dStar K = 0 → K = Kstar_st4 dStar) := by
  let dL : ℝ := 59167 / 100000
  let dR : ℝ := 59168 / 100000
  have hdL_pos : 0 < dL := by norm_num [dL]
  have hdR_pos : 0 < dR := by norm_num [dR]
  have hLR : dL ≤ dR := by norm_num [dL, dR]
  -- Continuity of minP_st4 on [dL, dR]
  have hcont_a : Continuous a_st4 := by unfold a_st4; fun_prop
  have hcont_b : Continuous b_st4 := by unfold b_st4; fun_prop
  have hcont_c : Continuous c_st4 := by unfold c_st4; fun_prop
  have hcont_Kstar : ContinuousOn Kstar_st4 (Set.Icc dL dR) := by
    have hdiv : ContinuousOn (fun d => (-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d)) (Set.Icc dL dR) := by
      refine ContinuousOn.div ?_ ?_ ?_
      · refine hcont_b.neg.continuousOn.add ?_
        refine Continuous.continuousOn ?_
        exact Continuous.sqrt ((hcont_b.pow 2).sub ((continuous_const.mul hcont_a).mul hcont_c))
      · exact (continuous_const.mul hcont_a).continuousOn
      · intro d hd
        have hd_pos : 0 < d := lt_of_lt_of_le hdL_pos hd.1
        have ha_pos : 0 < a_st4 d := by unfold a_st4; nlinarith
        change 3 * a_st4 d ≠ 0
        linarith
    exact continuousOn_const.sup hdiv
  have hcont_minP : ContinuousOn minP_st4 (Set.Icc dL dR) := by
    unfold minP_st4 P_st4
    exact (((hcont_a.continuousOn.mul (hcont_Kstar.pow 3)).add
      (hcont_b.continuousOn.mul (hcont_Kstar.pow 2))).add
      (hcont_c.continuousOn.mul hcont_Kstar)).add continuousOn_const
  -- Signs at dL and dR
  have hmin_dL : minP_st4 dL < 0 := by
    have hle := (U03c_unique_global_minimizer hdL_pos).2.1 (263 / 1250) (by norm_num)
    exact lt_of_le_of_lt hle U03e_endpoint_below_negative
  have hmin_dR : 0 < minP_st4 dR :=
    U03f_endpoint_above_positive (Kstar_st4 dR) (U03c_unique_global_minimizer hdR_pos).1
  -- IVT gives dStar in [dL, dR] with minP_st4 dStar = 0
  have h0_mem : (0 : ℝ) ∈ Set.Icc (minP_st4 dL) (minP_st4 dR) := ⟨le_of_lt hmin_dL, le_of_lt hmin_dR⟩
  obtain ⟨dStar, hdStar_mem, hdStar_zero⟩ := intermediate_value_Icc hLR hcont_minP h0_mem
  have hdStar_gt : dL < dStar := lt_of_le_of_ne hdStar_mem.1 (fun h => by rw [← h] at hdStar_zero; linarith)
  have hdStar_lt : dStar < dR := lt_of_le_of_ne hdStar_mem.2 (fun h => by rw [h] at hdStar_zero; linarith)
  have hdStar_pos : 0 < dStar := lt_trans hdL_pos hdStar_gt
  have hKstar_pos : ∀ d : ℝ, 0 < d → d < 62 / 81 → 0 < Kstar_st4 d := by
    intro d hd hlt
    have ha_pos : 0 < a_st4 d := by unfold a_st4; nlinarith
    have hb_pos : 0 < b_st4 d := by unfold b_st4; nlinarith
    have hc_neg : c_st4 d < 0 := by unfold c_st4; linarith
    have hsqrt_gt : b_st4 d < Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d) := by
      calc b_st4 d = Real.sqrt ((b_st4 d)^2) := (Real.sqrt_sq (le_of_lt hb_pos)).symm
        _ < Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d) :=
            Real.sqrt_lt_sqrt (sq_nonneg _) (by nlinarith)
    have hrpos : 0 < (-b_st4 d + Real.sqrt ((b_st4 d)^2 - 3 * a_st4 d * c_st4 d)) / (3 * a_st4 d) :=
      div_pos (by linarith) (by linarith)
    exact lt_of_lt_of_le hrpos (le_max_right _ _)
  have hdStar_lt62 : dStar < 62 / 81 := lt_trans hdStar_lt (by norm_num [dR])
  have hKstar_dStar_pos : 0 < Kstar_st4 dStar := hKstar_pos dStar hdStar_pos hdStar_lt62
  have hmin_lt : ∀ d1 d2 : ℝ, 0 < d1 → d1 < d2 → 0 < Kstar_st4 d2 → minP_st4 d1 < minP_st4 d2 := by
    intro d1 d2 hd1 h12 hK2
    calc minP_st4 d1 = P_st4 d1 (Kstar_st4 d1) := rfl
      _ ≤ P_st4 d1 (Kstar_st4 d2) := (U03c_unique_global_minimizer hd1).2.1 _ (le_of_lt hK2)
      _ < P_st4 d2 (Kstar_st4 d2) := U03a_strict_mono_d hd1 h12 hK2
  have hhigh_pos : ∀ d K : ℝ, 62 / 81 ≤ d → 0 ≤ K → 0 < P_st4 d K := by
    intro d K hd hK
    unfold P_st4 a_st4 b_st4 c_st4
    have ha : 0 < d^2 + d := by nlinarith
    have hb : 0 < d^2 / 10 + 2 * d / 5 + 1 / 10 := by nlinarith
    have hc : 0 ≤ (81 * d - 62) / 50 := by linarith
    nlinarith [pow_nonneg hK 3, sq_nonneg K]
  refine ⟨dStar, ⟨hdStar_pos, hdStar_zero, ⟨hdStar_gt, hdStar_lt⟩, hKstar_dStar_pos, ?_, ?_, ?_, ?_⟩, ?_⟩
  · intro d hd hlt
    refine ⟨Kstar_st4 dStar, hKstar_dStar_pos, ?_⟩
    have := U03a_strict_mono_d hd hlt hKstar_dStar_pos
    unfold minP_st4 at hdStar_zero
    linarith
  · intro d hgt K hK
    by_cases hhi : 62 / 81 ≤ d
    · exact hhigh_pos d K hhi hK
    · push Not at hhi
      have hd_pos : 0 < d := lt_trans hdStar_pos hgt
      have hKpos : 0 < Kstar_st4 d := hKstar_pos d hd_pos hhi
      have hmlt : minP_st4 dStar < minP_st4 d := hmin_lt dStar d hdStar_pos hgt hKpos
      have hle := (U03c_unique_global_minimizer hd_pos).2.1 K hK
      unfold minP_st4 at hdStar_zero hmlt
      linarith
  · intro K hK
    have hle := (U03c_unique_global_minimizer hdStar_pos).2.1 K hK
    unfold minP_st4 at hdStar_zero
    linarith
  · intro K hK hP0
    by_contra hne
    have hlt := (U03c_unique_global_minimizer hdStar_pos).2.2 K hK hne
    unfold minP_st4 at hdStar_zero
    linarith
  · rintro d' ⟨hd'_pos, hd'_zero, _, _, _, _, _, _⟩
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · have := hmin_lt d' dStar hd'_pos hlt hKstar_dStar_pos
      linarith
    · by_cases hhi : 62 / 81 ≤ d'
      · have hpos := hhigh_pos d' (Kstar_st4 d') hhi (U03c_unique_global_minimizer hd'_pos).1
        unfold minP_st4 at hd'_zero
        linarith
      · push Not at hhi
        have hKpos : 0 < Kstar_st4 d' := hKstar_pos d' hd'_pos hhi
        have := hmin_lt dStar d' hdStar_pos hgt hKpos
        linarith

#print axioms U01a_horizon_uniqueRep
#print axioms U01b_horizon_cardinality_exact
#print axioms U01c_horizon_cardinality_formula
#print axioms U02_four_assay_injectivity
#print axioms U03a_strict_mono_d
#print axioms U03b_strict_convex_K
#print axioms U03c_unique_global_minimizer
#print axioms U03d_coercive
#print axioms U03e_endpoint_below_negative
#print axioms U03f_endpoint_above_positive
#print axioms U03g_unique_threshold

end ObligationsU01U03
