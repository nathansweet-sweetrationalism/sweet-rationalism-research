import Model


/- Candidate statements and proofs L25–L48. Independently authored, not compiled.
   Each is paired to one original declaration, in declaration order.
   Preserve this file unmodified; put repairs in a new file and audit statement changes. -/
open scoped BigOperators
namespace SweetBrashAdversarial

-- L25 / L01: uniqueness on the observed image, rather than assume all labels occur.
theorem factorization_image_unique {α β : Type*} (H : α → β) (F : α → α)
    (T U : β → β) (hT : ∀ x, T (H x) = H (F x))
    (hU : ∀ x, U (H x) = H (F x)) : ∀ x, T (H x) = U (H x) := by
  intro x; rw [hT x, hU x]

-- L26 / L02: probability normalization and nonnegativity are separate from row equality.
theorem normalized_row_transport {α β γ : Type*} [Fintype γ]
    (H : α → β) (P : α → γ → ℚ) (K : β → γ → ℚ)
    (hs : Function.Surjective H) (hk : ∀ x, K (H x) = P x)
    (hp : ∀ x, (∀ j, 0 ≤ P x j) ∧ (∑ j, P x j) = 1) :
    ∀ y, (∀ j, 0 ≤ K y j) ∧ (∑ j, K y j) = 1 := by
  intro y; obtain ⟨x, rfl⟩ := hs y; rw [hk x]; exact hp x

-- L27 / L03: no hidden ordering restriction; sharp absolute lower bound.
theorem absolute_minimax_lower (a b q : ℝ) :
    |a-b|/2 ≤ max |q-a| |q-b| := by
  have h1 : a-q ≤ max |q-a| |q-b| := by
    calc
      a-q ≤ |a-q| := le_abs_self _
      _ = |q-a| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_left _ _
  have h2 : q-b ≤ max |q-a| |q-b| := (le_abs_self _).trans (le_max_right _ _)
  have h3 : q-a ≤ max |q-a| |q-b| := (le_abs_self _).trans (le_max_left _ _)
  have h4 : b-q ≤ max |q-a| |q-b| := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
  by_cases h : 0 ≤ a-b
  · rw [abs_of_nonneg h]; linarith
  · rw [abs_of_neg (lt_of_not_ge h)]; linarith

-- L28 / L04: attaining the lower bound forces the midpoint, including a=b.
theorem midpoint_unique (a b q : ℝ) (h : a ≤ b)
    (hq : max |q-a| |q-b| ≤ (b-a)/2) : q = (a+b)/2 := by
  have h1 := (le_abs_self (q-a)).trans ((le_max_left _ _).trans hq)
  have h2 : b-q ≤ (b-a)/2 := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
      _ ≤ (b-a)/2 := hq
  linarith

-- L29 / L05: robust lower bound under explicitly supplied interval endpoints.
theorem separated_interval_lower (a b ahi blo q : ℝ)
    (ha : a ≤ ahi) (hb : blo ≤ b) (hsep : ahi ≤ blo) :
    (blo-ahi)/2 ≤ max |q-a| |q-b| := by
  have h := absolute_minimax_lower a b q
  have hab : a-b ≤ 0 := by linarith
  rw [abs_of_nonpos hab] at h
  linarith

-- L30 / L06: strict productivity forces positive flow and negative food change.
theorem productive_positive_consumes (u v : ℝ)
    (h1 : 0 < -u+2*v) (h2 : 0 < u-v) :
    0 < u ∧ 0 < v ∧ -u < 0 := by
  constructor
  · linarith
  · constructor <;> linarith

-- L31 / L07: all linear conservation weights of the two specified columns.
theorem conservation_weights (a b c : ℝ) :
    (-a-b+c=0 ∧ 2*a-c=0) ↔ (b=a ∧ c=2*a) := by
  constructor <;> rintro ⟨h1,h2⟩ <;> constructor <;> linarith

-- L32 / L08: actual state transitions, including disabled reaction stutter.


theorem step_conserves (i a b : Nat) :
    (step i (a,b)).1 + (step i (a,b)).2 = a+b := by
  simp only [step]
  split_ifs <;> simp <;> omega

-- L33 / L09: entire nonnegative null cone, not just two examples.
theorem null_cone_complete (u v w : ℝ) (hv : 0 ≤ v) (hw : 0 ≤ w) :
    u-v-w=0 ↔ ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ u=s+t ∧ v=s ∧ w=t := by
  constructor
  · intro h; exact ⟨v,w,hv,hw,by linarith,rfl,rfl⟩
  · rintro ⟨s,t,_,_,h1,h2,h3⟩; linarith

-- L34 / L10: all finite attempted sequences preserve the A=0 trap.
theorem zero_trap (b : Nat) (w : List Nat) :
    w.foldl (fun z i => step i z) (0,b) = (0,b) := by
  induction w with
  | nil => rfl
  | cons i w ih =>
    have h : step i (0,b) = (0,b) := by simp [step]
    exact (congrArg (fun t => w.foldl (fun z i => step i z) t) h).trans ih

-- L35 / L11: finite observation horizon distinguishes hidden B at positive A.
-- This is the closed-form discriminator; still connect it to independently proved run1.
theorem min_trace_discriminator (a b c : Nat) (h : b < c) :
    a + min (b+1) b ≠ a + min (b+1) c := by omega

-- L36 / L12: sufficiency and physical sign in the ideal half-Atwood assumptions.
theorem atwood_sufficient (m n g : ℝ) (hm : 0 < m) (hn : 0<n) (hg : 0<g) :
    let a := n*g/(m+n)
    let T := m*n*g/(m+n)
    T=m*a ∧ T=n*(g-a) ∧ 0<a ∧ a<g := by
  dsimp
  have hd : 0 < m+n := by positivity
  have hz : m+n ≠ 0 := ne_of_gt hd
  refine ⟨?_,?_,by positivity,?_⟩
  · ring
  · field_simp [hz] <;> ring
  · apply (div_lt_iff₀ hd).2; nlinarith [mul_pos hm hg]

-- L37 / L13: log inequality via an independent standard log upper bound at reciprocal.
theorem log_reciprocal_bridge (x : ℝ) (hx : 0<x)
    (hlog : Real.log (1/(1+x)) < 1/(1+x)-1) :
    x/(1+x) < Real.log (1+x) := by
  have h : 1+x ≠ 0 := by positivity
  rw [Real.log_div (by norm_num) h, Real.log_one, zero_sub] at hlog
  have he : 1/(1+x)-1 = - (x/(1+x)) := by field_simp [h] <;> ring
  rw [he] at hlog; linarith

-- L38 / L14: actually connect the derivative to the expression, with x>0.
theorem efficiency_has_derivative (x : ℝ) (hx : 0<x) :
    HasDerivAt (fun t : ℝ => Real.log (1+t)/t)
      ((x/(1+x)-Real.log (1+x))/x^2) x := by
  have h := (((hasDerivAt_id' x).const_add 1).log (by dsimp; positivity)).div (hasDerivAt_id' x) hx.ne'
  convert h using 1 <;> ring

-- L39 / L15: equal observational pairs yet different intervention outcomes.




theorem observation_not_intervention :
    (∀ u, xyObs u = yxObs u) ∧ xyDoX false ≠ yxDoX false := by
  constructor
  · intro u; rfl
  · decide

-- L40 / L16: converse to Fréchet necessity; construct four nonnegative cells.
theorem joint_bounds_sufficient (p q j : ℝ)
    (h1 : max 0 (p+q-1) ≤ j) (h2 : j ≤ min p q) :
    0≤j ∧ 0≤p-j ∧ 0≤q-j ∧ 0≤1-p-q+j ∧
    j+(p-j)+(q-j)+(1-p-q+j)=1 := by
  have h0 := (le_max_left (0:ℝ) (p+q-1)).trans h1
  have h3 := (le_max_right (0:ℝ) (p+q-1)).trans h1
  have hp := h2.trans (min_le_left p q)
  have hq := h2.trans (min_le_right p q)
  exact ⟨h0,by linarith,by linarith,by linarith,by ring⟩

-- L41 / L17: explicit distinct normalized joint distributions with same marginals.
theorem distinct_joint_tables :
    let x : Fin 4 → ℚ := ![1/2,0,0,1/2]
    let y : Fin 4 → ℚ := ![0,1/2,1/2,0]
    (∀ i, 0≤x i ∧ 0≤y i) ∧ (∑ i,x i)=1 ∧ (∑ i,y i)=1 ∧
    x 0+x 1=y 0+y 1 ∧ x 0+x 2=y 0+y 2 ∧ x 0≠y 0 := by
  dsimp only
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro i
    fin_cases i <;> norm_num
  all_goals norm_num [Fin.sum_univ_succ]

-- L42 / L18: external work/fuel must cover specified downhill steps.
theorem driven_cycle_budget (a b c f δ : ℝ) (hd : 0<δ)
    (h1 : b-a ≤ -δ) (h2 : c-b ≤ -δ) (h3 : a-c-f ≤ -δ) :
    3*δ ≤ f := by linarith

-- L43 / L19: uniqueness of normalized stationary solution, including zero forward rates.
theorem wound_unique (a b r pB pH pT : ℚ) (ha : 0≤a) (hb : 0≤b) (hr : 0<r)
    (hs : pB+pH+pT=1) (hH : a*pB=r*pH) (hT : b*pB=r*pT) :
    pB=r/(r+a+b) ∧ pH=a/(r+a+b) ∧ pT=b/(r+a+b) := by
  have hd : 0 < r+a+b := by linarith
  have hd0 := ne_of_gt hd
  have e : pB*(r+a+b)=r := by nlinarith [congrArg (fun x : ℚ => r*x) hs]
  have ep : pB=r/(r+a+b) := (eq_div_iff hd0).2 e
  refine ⟨ep, ?_, ?_⟩
  · apply (eq_div_iff hd0).2
    have hh : r*(pH*(r+a+b)-a)=0 := by nlinarith [congrArg (fun x : ℚ => x*(r+a+b)) hH, congrArg (fun x : ℚ => a*x) e]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hh).resolve_left (ne_of_gt hr))
  · apply (eq_div_iff hd0).2
    have hh : r*(pT*(r+a+b)-b)=0 := by nlinarith [congrArg (fun x : ℚ => x*(r+a+b)) hT, congrArg (fun x : ℚ => b*x) e]
    exact sub_eq_zero.mp ((mul_eq_zero.mp hh).resolve_left (ne_of_gt hr))

-- L44 / L20: zero-error equilibrium alone cannot certify stable feedback.
-- Lyapunov derivative identity for the shifted, correctly signed integral fixture.
theorem feedback_energy_identity (y z : ℝ) :
    y*(-2*y+z)+z*(-y) = -2*y^2 := by ring

-- L45 / L21: existence of the positive symmetric equilibrium, converse direction.
theorem positive_equilibrium_exists (k d : ℝ) (hd : 0<d) (hk : d<k) :
    ∃ z : ℝ, 0<z ∧ k*z/(1+z)-d*z=0 := by
  have hk0 : 0<k := lt_trans hd hk
  have hd0 := ne_of_gt hd
  have hkne := ne_of_gt hk0
  refine ⟨k/d-1, ?_, ?_⟩
  · have h : (1:ℝ)<k/d := (lt_div_iff₀ hd).2 (by simpa using hk)
    linarith
  · have he : 1+(k/d-1)=k/d := by ring
    rw [he]; field_simp [hd0,hkne] <;> ring

-- L46 / L22: an independent calibrated observation removes the product symmetry.
theorem calibrated_product_identifies (k c k' c' u : ℚ)
    (hu : u≠0) (hk : k≠0) (h1 : k*c*u=k'*c'*u) (h2 : k*u=k'*u) :
    k=k' ∧ c=c' := by
  have e : k=k' := mul_right_cancel₀ hu h2
  subst k'
  have h : k*c=k*c' := mul_right_cancel₀ hu h1
  exact ⟨rfl,mul_left_cancel₀ hk h⟩

-- L47 / L23: independent Boolean characterization on bounded masks.
-- Food generation ignores catalysts; 0,1 are required for every nonempty RAF.





theorem raf_characterization_bounded :
    (List.range 16).all (fun m => (List.range 16).all (fun a => raf m a == rafFormula m a)) = true := by decide

-- L48 / L24: mandatory-catalysis first step exactly when c or d seeded (food a,b fixed).


theorem startup_seed_characterization (c d e : Bool) : seedEnables c d e = (c || d) := by
  cases c <;> cases d <;> cases e <;> decide

#print axioms factorization_image_unique
#print axioms normalized_row_transport
#print axioms absolute_minimax_lower
#print axioms midpoint_unique
#print axioms separated_interval_lower
#print axioms productive_positive_consumes
#print axioms conservation_weights
#print axioms step_conserves
#print axioms null_cone_complete
#print axioms zero_trap
#print axioms min_trace_discriminator
#print axioms atwood_sufficient
#print axioms log_reciprocal_bridge
#print axioms efficiency_has_derivative
#print axioms observation_not_intervention
#print axioms joint_bounds_sufficient
#print axioms distinct_joint_tables
#print axioms driven_cycle_budget
#print axioms wound_unique
#print axioms feedback_energy_identity
#print axioms positive_equilibrium_exists
#print axioms calibrated_product_identifies
#print axioms raf_characterization_bounded
#print axioms startup_seed_characterization
end SweetBrashAdversarial


/-! Candidate formalization, authored without access to a Lean executable.
    DO NOT mark as kernel-checked until `lake env lean Proofs.lean` succeeds,
    statements are reviewed against the paper, and axioms are audited.
    No admits or custom axioms. These are mathematical claims about specified models. -/
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000

namespace SweetBrash

-- L01: forward meshing, arbitrary state spaces, H surjective onto the observed space.
theorem forward_factorization {α β : Type*} (H : α → β) (F : α → α)
    (hs : Function.Surjective H) :
    (∃ T : β → β, ∀ x, T (H x) = H (F x)) ↔
    (∀ x y, H x = H y → H (F x) = H (F y)) := by
  constructor
  · rintro ⟨T, hT⟩ x y h
    calc
      H (F x) = T (H x) := (hT x).symm
      _ = T (H y) := congrArg T h
      _ = H (F y) := hT y
  · intro h
    classical
    let rep : β → α := fun y => Classical.choose (hs y)
    have hr : ∀ y, H (rep y) = y := fun y => Classical.choose_spec (hs y)
    refine ⟨fun y => H (F (rep y)), ?_⟩
    intro x
    exact h (rep (H x)) x (hr (H x))

-- L02: same necessary/sufficient condition for already-aggregated outcome rows.
-- Nonnegativity and normalization are separate obligations for a probability kernel.
theorem stochastic_row_factorization {α β γ : Type*} (H : α → β)
    (P : α → γ → ℚ) (hs : Function.Surjective H) :
    (∃ K : β → γ → ℚ, ∀ x, K (H x) = P x) ↔
    (∀ x y, H x = H y → P x = P y) := by
  constructor
  · rintro ⟨K, hk⟩ x y h
    calc
      P x = K (H x) := (hk x).symm
      _ = K (H y) := congrArg K h
      _ = P y := hk y
  · intro h
    classical
    let rep : β → α := fun y => Classical.choose (hs y)
    have hr : ∀ y, H (rep y) = y := fun y => Classical.choose_spec (hs y)
    refine ⟨fun y => P (rep y), ?_⟩
    intro x
    exact h (rep (H x)) x (hr (H x))

-- L03/L04: sharp worst-case error for aggregating two scalar probabilities.
theorem minimax_lower (a b q : ℝ) : (b-a)/2 ≤ max |q-a| |q-b| := by
  have h₁ : q-a ≤ max |q-a| |q-b| := (le_abs_self (q-a)).trans (le_max_left _ _)
  have h₂ : b-q ≤ max |q-a| |q-b| := by
    calc
      b-q ≤ |b-q| := le_abs_self _
      _ = |q-b| := abs_sub_comm _ _
      _ ≤ max |q-a| |q-b| := le_max_right _ _
  linarith

theorem minimax_midpoint (a b : ℝ) (h : a ≤ b) :
    max |(a+b)/2-a| |(a+b)/2-b| = (b-a)/2 := by
  have h₁ : 0 ≤ (a+b)/2-a := by linarith
  have h₂ : (a+b)/2-b ≤ 0 := by linarith
  rw [abs_of_nonneg h₁, abs_of_nonpos h₂]
  have e₁ : (a+b)/2-a = (b-a)/2 := by ring
  have e₂ : -((a+b)/2-b) = (b-a)/2 := by ring
  rw [e₁,e₂,max_self]

theorem durant_model_bound (q : ℝ) : (1/8 : ℝ) ≤ max |q| |q-1/4| := by
  have h := minimax_lower 0 (1/4 : ℝ) q
  norm_num at h ⊢
  exact h

-- L05-L08: stoichiometry and kinetic versus endpoint constraints.
theorem productive_cone (v₁ v₂ : ℝ) :
    (0 < -v₁+2*v₂ ∧ 0 < v₁-v₂) ↔ (v₁/2 < v₂ ∧ v₂ < v₁) := by
  constructor <;> rintro ⟨h₁,h₂⟩ <;> constructor <;> linarith

theorem conservation_three (v₁ v₂ : ℤ) :
    (-v₁+2*v₂) + (-v₁) + 2*(v₁-v₂) = 0 := by ring

theorem conservation_two (v₁ v₂ v₃ : ℤ) :
    (v₁-v₂-v₃)+(-v₁+v₂+v₃)=0 := by ring

theorem null_flows :
    (1-1-0 : ℤ) = 0 ∧ (1-0-1 : ℤ) = 0 := by norm_num



theorem endpoint_not_enabled :
    ¬ enabled1 0 1 ∧ (0+1 : ℤ) ≥ 0 ∧ (1-1 : ℤ) ≥ 0 := by
  norm_num [enabled1]

-- L09: repeated r1 reveals the limiting B count, except when A = 0.




theorem repeated_r1 (n a b : Nat) (ha : 0 < a) :
    run1 n (a,b) = (a+min n b,b-n) := by
  induction n generalizing a b with
  | zero => simp [run1]
  | succ n ih =>
    by_cases hb : b = 0
    · subst b
      have hane : a ≠ 0 := by omega
      simp [run1, fire1, hane, ih a 0 ha]
    · have hane : a ≠ 0 := by omega
      have ha' : 0 < a+1 := by omega
      simp only [run1, fire1, hane, hb, false_or, if_false]
      rw [ih (a+1) (b-1) ha']
      congr 1 <;> omega

-- L10: source mechanics, Newtonian and reduced equations agree for nonzero total mass.
theorem half_atwood (m₁ m₂ g a T : ℝ) (hm₁ : 0 < m₁) (hm₂ : 0 < m₂)
    (h₁ : T = m₁*a) (h₂ : T = m₂*(g-a)) :
    a = m₂*g/(m₁+m₂) ∧ T = m₁*m₂*g/(m₁+m₂) := by
  have hn : m₁+m₂ ≠ 0 := by positivity
  have he : a*(m₁+m₂)=m₂*g := by nlinarith [h₁,h₂]
  have ha : a = m₂*g/(m₁+m₂) := (eq_div_iff hn).2 he
  refine ⟨ha, ?_⟩
  rw [h₁,ha]
  ring

-- L11: Schneider derivative numerator strictly negative; derivative and monotonicity
-- must also be formalized independently, not assumed from this lemma alone.
theorem schneider_numerator (x : ℝ) (hx : 0 < x) :
    x/(1+x)-Real.log (1+x) < 0 := by
  have h₁ : x/(1+x) < 2*x/(x+2) := by
    apply (div_lt_div_iff₀ (by positivity : 0 < 1+x) (by positivity : 0 < x+2)).2
    nlinarith [sq_pos_of_pos hx]
  have h₂ := Real.lt_log_one_add_of_pos hx
  linarith

theorem schneider_derivative_expression (x : ℝ) (hx : 0 < x) :
    (x/(1+x)-Real.log (1+x))/x^2 < 0 :=
  div_neg_of_neg_of_pos (schneider_numerator x hx) (by positivity)

-- L12: equal conditional likelihood factors imply equal product likelihoods.
theorem equal_likelihood {α : Type*} (p q : α → ℝ) (xs : List α)
    (h : ∀ x, p x = q x) : (xs.map p).prod = (xs.map q).prod := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [h x, ih]

-- L13: joint head outcomes do not follow from marginals alone.
theorem joint_bounds (p q j : ℝ) (h₁ : 0 ≤ j) (h₂ : 0 ≤ p-j)
    (h₃ : 0 ≤ q-j) (h₄ : 0 ≤ 1-p-q+j) :
    max 0 (p+q-1) ≤ j ∧ j ≤ min p q := by
  constructor
  · exact max_le h₁ (by linarith)
  · exact le_min (by linarith) (by linarith)

theorem same_marginals_distinct_joint :
    (0 : ℚ) + 1/2 = 1/2 ∧ (1/2 : ℚ) + 0 = 1/2 ∧ (0 : ℚ) ≠ 1/2 := by norm_num

-- L14: closed isothermal cycle cannot have every directed step downhill.
theorem closed_cycle (a b c : ℝ) : ¬ (b-a < 0 ∧ c-b < 0 ∧ a-c < 0) := by
  rintro ⟨h₁,h₂,h₃⟩
  linarith

-- L15: source-derived Pietak fixed-input Markov stationary equations.
theorem wound_stationary (a b r : ℚ) (ha : 0 ≤ a) (hb : 0 ≤ b) (hr : 0 < r) :
    let pB := r/(r+a+b)
    let pH := a/(r+a+b)
    let pT := b/(r+a+b)
    pB+pH+pT=1 ∧ a*pB=r*pH ∧ b*pB=r*pT := by
  dsimp
  have hn : r+a+b ≠ 0 := by positivity
  constructor
  · field_simp [hn] <;> ring
  · constructor <;> ring

-- L16: integral control equilibrium under explicitly stated equations.
theorem integral_equilibrium (y z d : ℝ) (h₁ : -2*y+z+d=0) (h₂ : -y=0) :
    y=0 ∧ z= -d := by constructor <;> linarith

-- L17: topology is compatible with differing positive equilibria/kinetic outcomes.
theorem symmetric_equilibrium (k d z : ℝ) (hd : 0 < d) (hz : 0 < z)
    (h : k*z/(1+z)-d*z=0) : z=k/d-1 := by
  have hden : 1+z ≠ 0 := by positivity
  have hz0 : z ≠ 0 := ne_of_gt hz
  have h' : k*z = d*z*(1+z) := by
    have hh : k*z/(1+z)=d*z := by linarith
    exact (div_eq_iff hden).mp hh
  have hh : z*(k-d*(1+z))=0 := by nlinarith
  have hk : k-d*(1+z)=0 := (mul_eq_zero.mp hh).resolve_left hz0
  apply (eq_sub_iff_add_eq).2
  apply (eq_div_iff (ne_of_gt hd)).2
  nlinarith

-- L18: identifiability witness, product cannot determine k and c independently.
theorem product_rescale (k c t : ℚ) (ht : t ≠ 0) : (t*k)*(c/t)=k*c := by
  field_simp [ht]
  <;> ring

-- L19: finite RAF certificate derived from Loutchko Fig.2. Species indices a=0,b=1,c=2,d=3,e=4.


















theorem all_original_knockouts : (List.range 16).all verifyMax = true := by decide

theorem startup_blocked : ((List.range 4).any (fun i =>
    (reactants i).all (fun x => ([0,1] : List Nat).contains x) &&
      ([0,1] : List Nat).contains (catalyst i))) = false := by decide

#print axioms forward_factorization
#print axioms stochastic_row_factorization
#print axioms minimax_lower
#print axioms minimax_midpoint
#print axioms durant_model_bound
#print axioms productive_cone
#print axioms conservation_three
#print axioms conservation_two
#print axioms null_flows
#print axioms endpoint_not_enabled
#print axioms repeated_r1
#print axioms half_atwood
#print axioms schneider_numerator
#print axioms schneider_derivative_expression
#print axioms equal_likelihood
#print axioms joint_bounds
#print axioms same_marginals_distinct_joint
#print axioms closed_cycle
#print axioms wound_stationary
#print axioms integral_equilibrium
#print axioms symmetric_equilibrium
#print axioms product_rescale
#print axioms all_original_knockouts
#print axioms startup_blocked
end SweetBrash


/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.
theorem compose_quotients {α β : Type*} (H : α → β) (F G : α → α)
    (T U : β → β) (hF : ∀ x, H (F x) = T (H x))
    (hG : ∀ x, H (G x) = U (H x)) (x : α) :
    H (G (F x)) = U (T (H x)) := by rw [hG, hF]

-- L50: mixture invariance for equal scalar conditional rows.
theorem equal_rows_mixture (p q w : ℚ) (h : p = q) :
    w*p+(1-w)*q=p := by rw [← h]; ring

-- L51: two errors bound the concealed difference, no order assumption.
theorem error_triangle (a b q r : ℝ) (ha : |q-a| ≤ r) (hb : |q-b| ≤ r) :
    |a-b| ≤ 2*r := by
  have ha' := abs_le.mp ha
  have hb' := abs_le.mp hb
  exact abs_le.mpr ⟨by linarith [ha'.1,hb'.2], by linarith [ha'.2,hb'.1]⟩

-- L52: exact feasible prediction interval for ordered endpoints.
theorem radius_interval (a b q r : ℝ) (hab : a ≤ b) :
    (|q-a| ≤ r ∧ |q-b| ≤ r) ↔ (b-r ≤ q ∧ q ≤ a+r) := by
  constructor
  · rintro ⟨ha,hb⟩
    exact ⟨by linarith [(abs_le.mp hb).1], by linarith [(abs_le.mp ha).2]⟩
  · rintro ⟨hl,hu⟩
    exact ⟨abs_le.mpr ⟨by linarith,by linarith⟩,
      abs_le.mpr ⟨by linarith,by linarith⟩⟩

-- L53: measurement uncertainty subtracts from guaranteed separation.
theorem measurement_gap (a b A B e f q r : ℝ)
    (ha : |a-A| ≤ e) (hb : |b-B| ≤ f)
    (hqa : |q-a| ≤ r) (hqb : |q-b| ≤ r) : B-A-e-f ≤ 2*r := by
  linarith [(abs_le.mp ha).2,(abs_le.mp hb).1,(abs_le.mp hqa).2,(abs_le.mp hqb).1]

-- L54: productivity region in dimensionless flow ratio.
theorem productivity_ratio (u v : ℝ) (hu : 0<u) :
    (0 < -u+2*v ∧ 0 < u-v) ↔ (1/2 < v/u ∧ v/u < 1) := by
  constructor
  · rintro ⟨h1,h2⟩
    exact ⟨(lt_div_iff₀ hu).2 (by linarith), (div_lt_iff₀ hu).2 (by linarith)⟩
  · rintro ⟨h1,h2⟩
    have h3 := (lt_div_iff₀ hu).1 h1
    have h4 := (div_lt_iff₀ hu).1 h2
    exact ⟨by linarith,by linarith⟩

-- L55: a positive conservation weight excludes strictly positive change in every coordinate.
theorem no_all_positive_change (a b c : ℝ) (h : a+b+2*c=0) :
    ¬ (0<a ∧ 0<b ∧ 0<c) := by rintro ⟨ha,hb,hc⟩; linarith

-- L56: any preserved scalar observable remains preserved under a finite intervention word.
theorem conserved_word {S I V : Type*} (F : S → I → S) (C : S → V)
    (h : ∀ s i, C (F s i)=C s) (s : S) (w : List I) :
    C (w.foldl F s)=C s := by
  induction w generalizing s with
  | nil => rfl
  | cons i w ih => simpa only [List.foldl_cons, ih, h]

-- L57: nonnegative null flows split a fixed total without exceeding it.
theorem null_flow_split (u v w : ℝ) (h : u=v+w) (hv : 0≤v) (hw : 0≤w) :
    0≤u ∧ v≤u ∧ w≤u := by exact ⟨by linarith,by linarith,by linarith⟩

-- L58: local invariance implies global finite-word invariance.
theorem invariant_word {S I : Type*} (F : S → I → S) (P : S → Prop)
    (h : ∀ s i, P s → P (F s i)) (s : S) (hs : P s) (w : List I) :
    P (w.foldl F s) := by
  induction w generalizing s with
  | nil => exact hs
  | cons i w ih => exact ih (F s i) (h s i hs)

-- L59: sufficiently long observation plateau identifies the hidden population.
theorem plateau_identifies (a b c n : Nat) (hb : b≤n) (hc : c≤n)
    (h : a+min n b=a+min n c) : b=c := by
  rw [min_eq_right hb,min_eq_right hc] at h
  omega

-- L60: reduced force balance with measured friction/load included.
theorem loaded_atwood_balance (m n g a T f : ℝ)
    (h1 : T-f=m*a) (h2 : n*g-T=n*a) : (m+n)*a=n*g-f := by nlinarith

-- L61: the strict logarithmic inequality follows from the tangent bound at reciprocal.
theorem reciprocal_log_bound (x : ℝ) (hx : 0<x) :
    x/(1+x) < Real.log (1+x) := by
  have hp : 0 < 1+x := by positivity
  have he : 1/(1+x) < (1:ℝ) := (div_lt_iff₀ hp).2 (by linarith)
  have h := Real.log_lt_sub_one_of_pos (by positivity : 0 < 1/(1+x)) (ne_of_lt he)
  rw [Real.log_div (by norm_num : (1:ℝ) ≠ 0) (ne_of_gt hp), Real.log_one, zero_sub] at h
  have ht : 1/(1+x)-1 = -(x/(1+x)) := by field_simp [ne_of_gt hp] <;> ring
  rw [ht] at h
  linarith

-- L62: if a strict logarithmic lower bound holds, the specified efficiency expression is negative.
-- Separates sign from actual derivative and global monotonicity.
theorem efficiency_sign_bridge (x l : ℝ) (hx : 0<x) (hl : x/(1+x)<l) :
    (x/(1+x)-l)/x^2 < 0 := by
  exact div_neg_of_neg_of_pos (sub_neg.mpr hl) (by positivity)

-- L63: distinct likelihood factors distinguish products only if remaining factor is nonzero.
theorem likelihood_factor_discriminator (p q k : ℚ) (hk : k≠0) (h : p≠q) :
    p*k≠q*k := by intro e; exact h (mul_right_cancel₀ hk e)

-- L64: independence is one feasible coupling, conditional on valid marginals.
theorem independence_feasible (p q : ℝ) (hp0 : 0≤p) (hp1 : p≤1)
    (hq0 : 0≤q) (hq1 : q≤1) : max 0 (p+q-1) ≤ p*q ∧ p*q ≤ min p q := by
  constructor
  · exact max_le (mul_nonneg hp0 hq0) (by nlinarith [mul_nonneg (sub_nonneg.mpr hp1) (sub_nonneg.mpr hq1)])
  · exact le_min (by nlinarith [mul_nonneg hp0 (sub_nonneg.mpr hq1)])
      (by nlinarith [mul_nonneg hq0 (sub_nonneg.mpr hp1)])

-- L65: sharp lower radius for the three distinct deterministic categorical outcomes.
theorem three_point_radius (p q s r : ℝ) (h : p+q+s=1)
    (hp : 1-p≤r) (hq : 1-q≤r) (hs : 1-s≤r) : (2/3 : ℝ)≤r := by linarith

-- L66: cycle telescoping exposes external budget, not physical sufficiency.
theorem cycle_telescope (a b c f : ℝ) : (b-a)+(c-b)+(a-c-f)= -f := by ring

-- L67: positive reverse rate fixes nonnegative, normalized stationary masses.
theorem stationary_mass_signs (a b r : ℚ) (ha : 0≤a) (hb : 0≤b) (hr : 0<r) :
    let d := r+a+b
    0<r/d ∧ 0≤a/d ∧ 0≤b/d := by
  dsimp
  have hd : 0<r+a+b := by linarith
  exact ⟨div_pos hr hd,div_nonneg ha (le_of_lt hd),div_nonneg hb (le_of_lt hd)⟩

-- L68: the zero-dissipation set contains only one stationary point.
-- The dynamical invariance argument and global convergence require further analysis.
theorem zero_dissipation_stationary (y z : ℝ) (h : -2*y^2=0) (hd : -2*y+z=0) :
    y=0 ∧ z=0 := by
  have hsq : y*y=0 := by nlinarith
  have hy : y=0 := (mul_eq_zero.mp hsq).elim id id
  exact ⟨hy,by linarith⟩

-- L69: a positive equilibrium's balance necessarily exceeds loss (reduced equation).
theorem positive_requires_gain (k d z : ℝ) (hd : 0<d) (hz : 0<z)
    (h : k=d*(1+z)) : d<k := by nlinarith [mul_pos hd hz]

-- L70: concrete distinct positive parameter pair with identical product observation.
theorem positive_product_ambiguity (k c : ℚ) (hk : 0<k) :
    (2*k)*(c/2)=k*c ∧ 2*k≠k := by
  exact ⟨by ring,by intro h; linarith⟩

-- L71: when the required-reactions characterization applies, adding permissions preserves admissibility.
-- The characterization must first be shown to match the physical catalyst network.
theorem required_pair_monotone {R : Type*} (req m a b : Set R)
    (h : req ⊆ m ∧ m ⊆ a) (hab : a ⊆ b) : req ⊆ m ∧ m ⊆ b := by
  exact ⟨h.1, h.2.trans hab⟩

-- L72: two synchronous rounds of presence-only mandatory-catalyst expansion.
-- Food a,b always present, all catalyst assignments allowed, no depletion.

theorem two_round_seed_closure (c d e : Bool) :
    seedRound (seedRound (c,d,e)) = (true,true,true) ↔ (c || d)=true := by
  cases c <;> cases d <;> cases e <;> decide

#print axioms compose_quotients
#print axioms equal_rows_mixture
#print axioms error_triangle
#print axioms radius_interval
#print axioms measurement_gap
#print axioms productivity_ratio
#print axioms no_all_positive_change
#print axioms conserved_word
#print axioms null_flow_split
#print axioms invariant_word
#print axioms plateau_identifies
#print axioms loaded_atwood_balance
#print axioms reciprocal_log_bound
#print axioms efficiency_sign_bridge
#print axioms likelihood_factor_discriminator
#print axioms independence_feasible
#print axioms three_point_radius
#print axioms cycle_telescope
#print axioms stationary_mass_signs
#print axioms zero_dissipation_stationary
#print axioms positive_requires_gain
#print axioms positive_product_ambiguity
#print axioms required_pair_monotone
#print axioms two_round_seed_closure
end SweetBrashReadable
