import Mathlib

/- Uncompiled candidates. The statement and definitions are frozen separately.
   All finite checks must be performed by ordinary kernel reduction, not native_decide. -/
namespace BrashDynamic
abbrev Site := Int × Int
abbrev Shape := List Site
def offsets : List Site := [(1,0),(-1,0),(0,1),(0,-1),(1,-1),(-1,1)]
def adjSites (z : Site) : List Site := offsets.map (fun d => (z.1+d.1,z.2+d.2))
def frontier (c : Shape) : List Site :=
  ((c.flatMap adjSites).eraseDups).filter (fun z => !c.contains z)
def neighborCount (c : Shape) (z : Site) : Nat :=
  ((adjSites z).filter (fun v => c.contains v)).length
def hist (c : Shape) : List Nat :=
  ([1,2,3,4,5,6] : List Nat).map (fun m => ((frontier c).filter (fun v => neighborCount c v == m)).length)
def weight (m : Nat) : ℚ := 2*(m : ℚ)/(6+(m : ℚ))
def gain (c : Shape) : ℚ := (frontier c).foldl (fun a z => a + weight (neighborCount c z)) 0
def A : Shape := [(0,0),(1,-3),(1,-2),(1,-1),(2,-1)]
def B : Shape := [(0,0),(1,0),(2,-1),(3,-1),(4,-2)]
def eventH : List (List Nat) := [[9,2,3,0,0,0],[9,4,3,0,0,0],[10,2,2,1,0,0],[10,3,2,1,0,0]]
def eventProb (c : Shape) : ℚ :=
  ((frontier c).foldl (fun a z => a + if eventH.contains (hist (z::c)) then weight (neighborCount c z) else 0) 0) / gain c
def nextMean (c : Shape) : ℚ :=
  ((frontier c).foldl (fun a z => a + weight (neighborCount c z) * gain (z::c)) 0) / gain c

-- D01-D04 compute from coordinates, not from pre-entered aggregate tables.
theorem hist_witness : hist A = [9,2,3,0,0,0] ∧ hist B = hist A := by decide

theorem gain_witness : gain A = 39/7 ∧ gain B = gain A := by decide +kernel

theorem event_witness : eventProb A = 7/9 ∧ eventProb B = 8/39 ∧ eventProb A-eventProb B=67/117 := by decide +kernel

theorem mean_witness : nextMean A = 14969/2457 ∧ nextMean B=2381/390 := by decide +kernel

-- D05 Universal loss bound for any common scalar probability prediction.
theorem common_event_error (a b q : ℚ) : a-b ≤ |a-q|+|b-q| := by
  have ha : a-q ≤ |a-q| := le_abs_self _
  have hb : -(b-q) ≤ |b-q| := neg_le_abs _
  linarith

-- D06 Failure of exact factorization through the histogram.
theorem histogram_not_sufficient : ¬ ∃ f : List Nat → ℚ, ∀ c : Shape, f (hist c) = eventProb c := by
  rintro ⟨f,hf⟩
  have hh := hist_witness.2
  have ha := hf A
  have hb := hf B
  rw [hh] at hb
  rw [event_witness.1] at ha
  rw [event_witness.2.1] at hb
  linarith

-- D07 Robust difference after separately bounded discrepancies.
theorem robust_event_gap (a b p q e f : ℚ)
    (ha : |p-a| ≤ e) (hb : |q-b| ≤ f) : a-b-e-f ≤ p-q := by
  have ha' := (abs_le.mp ha).1
  have hb' := (abs_le.mp hb).2
  linarith

-- D08 A universal scalar recurrence bound. The coupling construction is a separate obligation.
theorem horizon_error_bound (δ : ℝ) (e : ℕ → ℝ)
    (hd0 : 0 ≤ δ) (hd1 : δ ≤ 1) (h0 : e 0 = 0)
    (hstep : ∀ n, e (n+1) ≤ δ+(1-δ)*e n) :
    ∀ n, e n ≤ 1-(1-δ)^n := by
  intro n
  induction n with
  | zero => simp [h0]
  | succ n ih =>
    have hm := mul_le_mul_of_nonneg_left ih (sub_nonneg.mpr hd1)
    calc
      e (n+1) ≤ δ+(1-δ)*e n := hstep n
      _ ≤ δ+(1-δ)*(1-(1-δ)^n) := add_le_add le_rfl hm
      _ = 1-(1-δ)^(n+1) := by rw [pow_succ]; ring

-- D09 Coarsest-refinement induction. The operator is abstract; the bridge to
-- finite stochastic kernels requires block-constant test expectations.
def ConstantOn {X : Type} (R : X → X → Prop) (f : X → ℚ) : Prop :=
  ∀ x y, R x y → f x = f y
def Stable {X Act : Type} (K : Act → X → (X → ℚ) → ℚ) (R : X → X → Prop) : Prop :=
  ∀ x y, R x y → ∀ a f, ConstantOn R f → K a x f = K a y f
def refineRel {X Act : Type} (K : Act → X → (X → ℚ) → ℚ) (R : X → X → Prop) : Nat → X → X → Prop
  | 0 => R
  | n+1 => fun x y => refineRel K R n x y ∧ ∀ a f, ConstantOn (refineRel K R n) f → K a x f = K a y f

theorem stable_refines_every_round {X Act : Type} (K : Act → X → (X → ℚ) → ℚ)
    (R S : X → X → Prop) (hsub : ∀ x y, S x y → R x y) (hs : Stable K S) :
    ∀ n x y, S x y → refineRel K R n x y := by
  intro n
  induction n with
  | zero => exact hsub
  | succ n ih =>
    intro x y hxy
    change refineRel K R n x y ∧ _
    refine ⟨ih x y hxy, ?_⟩
    intro a f hf
    apply hs x y hxy a f
    intro u v huv
    exact hf u v (ih u v huv)

-- D10 Exact rational certificate for the ST4 threshold, at the specified point.
def rh (d k : ℚ) : ℚ := (d*d+d)*k^3+(d*d/10+2*d/5+1/10)*k^2+(81*d-62)/50*k+17/500
def rhder (d k : ℚ) : ℚ := 3*(d*d+d)*k^2+2*(d*d/10+2*d/5+1/10)*k+(81*d-62)/50

theorem st4_bracket_certificate :
    rh (59167/100000) (263/1250) < 0 ∧
    0 < rh (59168/100000) (263/1250) -
      (rhder (59168/100000) (263/1250))^2 /
       (4*((59168/100000 : ℚ)^2/10+2*(59168/100000)/5+1/10)) := by
  norm_num [rh,rhder]

-- D11 Finite geometry validity: flood reachable sites from one occupied site.
def flood (c reached : Shape) : Shape :=
  (reached ++ c.filter (fun z => reached.any (fun v => (adjSites v).contains z))).eraseDups
def floodN (c : Shape) : Nat → Shape → Shape
  | 0, reached => reached
  | n+1, reached => floodN c n (flood c reached)
def connectedCheck (c : Shape) : Bool :=
  match c with
  | [] => false
  | z::_ => c.all (fun v => (floodN c c.length [z]).contains v)
theorem valid_geometry_witness : A.length=5 ∧ B.length=5 ∧ A.Nodup ∧ B.Nodup ∧
    connectedCheck A = true ∧ connectedCheck B = true := by decide

-- D12 Universal real upper-endpoint certificate, separate from the finite rational substitution.
noncomputable def rhReal (d k : ℝ) : ℝ := (d*d+d)*k^3+(d*d/10+2*d/5+1/10)*k^2+(81*d-62)/50*k+17/500

theorem st4_upper_positive (k : ℝ) (hk : 0 ≤ k) :
    0 < rhReal (59168/100000) k := by
  let d : ℝ := 59168/100000
  let k0 : ℝ := 263/1250
  let a : ℝ := d*d+d
  let b : ℝ := d*d/10+2*d/5+1/10
  let slope : ℝ := 3*a*k0^2+2*b*k0+(81*d-62)/50
  have h1 : 0 ≤ a*(k+2*k0)*(k-k0)^2 := by
    have ha : 0 ≤ a := by norm_num [a,d]
    have hkk : 0 ≤ k+2*k0 := by dsimp [k0]; linarith
    exact mul_nonneg (mul_nonneg ha hkk) (sq_nonneg _)
  have hb : 0 ≤ b := by norm_num [b,d]
  have h2 : 0 ≤ b*(k-k0+slope/(2*b))^2 := mul_nonneg hb (sq_nonneg _)
  have hc : 0 < rhReal d k0-slope^2/(4*b) := by
    norm_num [rhReal,d,k0,a,b,slope]
  have hid : rhReal d k = a*(k+2*k0)*(k-k0)^2 +
      b*(k-k0+slope/(2*b))^2 + (rhReal d k0-slope^2/(4*b)) := by
    dsimp [rhReal,d,k0,a,b,slope]
    ring
  change 0 < rhReal d k
  rw [hid]
  exact add_pos_of_nonneg_of_pos (add_nonneg h1 h2) hc

end BrashDynamic
