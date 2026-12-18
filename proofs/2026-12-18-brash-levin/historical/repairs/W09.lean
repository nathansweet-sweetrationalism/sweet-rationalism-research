import Mathlib
open scoped BigOperators
namespace Worldview

-- W01: metric preservation, 1+1-dimensional flat spacetime.
theorem lorentz_interval (a b t x : ℝ) (h : a^2-b^2=1) :
    (a*t-b*x)^2-(a*x-b*t)^2=t^2-x^2 := by
  calc
    _ = (a^2-b^2)*(t^2-x^2) := by ring
    _ = _ := by rw [h, one_mul]

-- W02: no one simultaneity relation can equal both specified frame relations.
theorem no_common_frame_simultaneity :
    ¬ ∃ S : ℚ → ℚ → Prop,
      (∀ t x, S t x ↔ t=0) ∧ (∀ t x, S t x ↔ (5/4)*t-(3/4)*x=0) := by
  rintro ⟨S,h0,h1⟩
  have hs : S 0 1 := (h0 0 1).2 rfl
  have hbad := (h1 0 1).1 hs
  norm_num at hbad

-- W03: causal time order survives the specific proper, orthochronous boost.
theorem future_order (t x : ℝ) (ht : 0<t) (hx : x≤t) :
    0 < (5/4)*t-(3/4)*x := by linarith

-- W04: reduced flat dust FLRW equations in c=8πG=1 units, Λ=0.
-- H=2/(3t), ρ=4/(3t²), acceleration/a=-2/(9t²).
-- Derivative and tensor interpretation is a separate symbolic check.
theorem dust_friedmann (t : ℝ) (ht : 0<t) :
    3*(2/(3*t))^2=4/(3*t^2) ∧
    -2/(9*t^2)=-(4/(3*t^2))/6 := by
  have hn : t ≠ 0 := ne_of_gt ht
  constructor <;> field_simp [hn] <;> ring

-- W05: continuity-equation substitution for the same solution.
theorem dust_continuity (t : ℝ) (ht : 0<t) :
    -8/(3*t^3)+3*(2/(3*t))*(4/(3*t^2))=0 := by
  have hn : t ≠ 0 := ne_of_gt ht
  field_simp [hn] <;> ring

-- W06: invariant curvature differs between two positive proper times in this solution.
theorem dust_curvature_changes : (4/(3*(1:ℚ)^2)) ≠ 4/(3*(2:ℚ)^2) := by norm_num

-- W07: complete histories as mathematical objects do not entail unique continuation.
theorem same_initial_different_future :
    ∃ f g : ℕ → Bool, f 0=g 0 ∧ f 1≠g 1 := by
  refine ⟨fun _ => false, fun n => decide (0<n), ?_, ?_⟩ <;> decide

-- W08: deterministic response and counterfactual sensitivity can coexist.
theorem deterministic_control_witness :
    ∃ f : Bool → Bool, (∀ r, ∃! a, a=f r) ∧ f false≠f true := by
  refine ⟨id, ?_, ?_⟩
  · intro r
    exact ⟨r,rfl,fun y hy => hy⟩
  · decide

-- W09: alternatives under a fixed observed reason need not entail reason sensitivity.
theorem alternatives_without_reason_control :
    ∃ f : Bool → Bool → Bool,
      (∀ r, f r false≠f r true) ∧ (∀ u, f false u=f true u) := by
  refine ⟨fun _ u => u, ?_, ?_⟩
  · intro r
    decide +revert
  · intro u
    rfl

-- W10: same observation, different intervention in two specified response mechanisms.
def response1 (r _u : Bool) : Bool := r
def response2 (_r u : Bool) : Bool := u
theorem observation_not_intervention :
    (∀ u, response1 u u=response2 u u) ∧ response1 true false≠response2 true false := by
  constructor
  · intro u
    rfl
  · decide

-- W11: deterministic CHSH vertex bound; finite nonnegative mixtures in W12.
def spin (b : Bool) : ℚ := if b then 1 else -1
def chsh (a a' b b' : Bool) : ℚ :=
    spin a*spin b + spin a*spin b' + spin a'*spin b - spin a'*spin b'
theorem chsh_vertex (a a' b b' : Bool) : -2 ≤ chsh a a' b b' ∧ chsh a a' b b' ≤ 2 := by
  cases a <;> cases a' <;> cases b <;> cases b' <;> norm_num [chsh,spin]

-- W12: common nonnegative mixture bound.
theorem chsh_mixture {n : ℕ} (w : Fin n → ℚ) (a a' b b' : Fin n → Bool)
    (hw : ∀ i, 0≤w i) (hs : ∑ i, w i=1) :
    -2 ≤ (∑ i, w i*chsh (a i) (a' i) (b i) (b' i)) ∧
    (∑ i, w i*chsh (a i) (a' i) (b i) (b' i)) ≤ 2 := by
  have hlo : (∑ i, w i*(-2)) ≤ ∑ i, w i*chsh (a i) (a' i) (b i) (b' i) :=
    Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (chsh_vertex (a i) (a' i) (b i) (b' i)).1 (hw i))
  have hhi : (∑ i, w i*chsh (a i) (a' i) (b i) (b' i)) ≤ ∑ i, w i*2 :=
    Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (chsh_vertex (a i) (a' i) (b i) (b' i)).2 (hw i))
  rw [← Finset.sum_mul, hs, one_mul] at hlo
  rw [← Finset.sum_mul, hs, one_mul] at hhi
  exact ⟨hlo,hhi⟩

-- W13: rational singlet correlations, with quantum derivation checked separately.
theorem rational_bell_violation :
    (-(3:ℚ)/5)-(3/5)-(4/5)-(4/5) = -14/5 ∧
    2 < |(-(3:ℚ)/5)-(3/5)-(4/5)-(4/5)| := by norm_num

-- W14: a conditional age contradiction, independent of a particular decay parametrization.
theorem young_age_incompatible (p : ℝ → ℝ) (t h cap : ℝ)
    (hm : StrictAnti p) (hhalf : p h=1/2) (hy : t≤cap) (hc : cap<h)
    (hobs : p t≤1/2) : False := by
  have hlt := hm (lt_of_le_of_lt hy hc)
  rw [hhalf] at hlt
  linarith

-- W15: equal positive likelihoods leave prior probability unchanged.
theorem equal_likelihood_no_update (p l : ℝ) (hl : 0<l) :
    p*l/(p*l+(1-p)*l)=p := by
  rw [show p*l+(1-p)*l=l by ring]
  field_simp [ne_of_gt hl]

-- W16: differential reproduction increases the frequency under explicit assumptions.
theorem selection_frequency (p a b : ℝ) (hp : 0<p) (hp1 : p<1)
    (hb : 0<b) (hab : b<a) : p < p*a/(p*a+(1-p)*b) := by
  have hd : 0 < p*a+(1-p)*b :=
    add_pos (mul_pos hp (lt_trans hb hab)) (mul_pos (sub_pos.mpr hp1) hb)
  apply (lt_div_iff₀ hd).2
  have h := mul_pos (mul_pos hp (sub_pos.mpr hp1)) (sub_pos.mpr hab)
  calc
    p*(p*a+(1-p)*b) < p*(p*a+(1-p)*b)+p*(1-p)*(a-b) := by
      exact lt_add_of_pos_right _ h
    _ = p*a := by ring

-- W17: literal self-origination violates strictly prior existence.
theorem no_strict_self_creation {E : Type*} (birth : E → ℝ) (C : E → E → Prop)
    (prior : ∀ x y, C x y → birth x < birth y) (g : E) : ¬ C g g := by
  intro h
  exact (lt_irrefl (birth g)) (prior g g h)

-- W18: a universal cause requirement conflicts with a literal exception.
theorem universal_cause_no_exception {E : Type*} (C : E → E → Prop) (g : E)
    (all : ∀ x, ∃ y, C y x) (none : ¬ ∃ y, C y g) : False := by
  exact none (all g)

-- W19: a restricted principle of causation admits an uncaused ground of a begun entity.
-- false = ground; true = begun entity. The labels do not identify real entities.
def begins (x : Bool) : Prop := x = true
def groundCause (x y : Bool) : Prop := x = false ∧ y = true
theorem restricted_cause_model :
    (∀ x : Bool, begins x → ∃ y, groundCause y x) ∧
    (¬ ∃ y, groundCause y false) ∧ groundCause false true := by
  constructor
  · intro x hx
    exact ⟨false, rfl, hx⟩
  · constructor
    · rintro ⟨y, hy⟩
      exact (by decide : ¬ (false = true)) hy.2
    · exact ⟨rfl, rfl⟩

-- W20: a cause requirement for begun entities does not identify a named cause.
-- Fin 3: 0 = named deity; 1 = universe; 2 = alternative ground.
def alternativeCause (x y : Fin 3) : Prop := x = 2 ∧ y = 1
theorem restricted_cause_not_named :
    (∀ x : Fin 3, x = 1 → ∃ y, alternativeCause y x) ∧
    ¬ alternativeCause 0 1 := by
  constructor
  · intro x hx
    exact ⟨2, rfl, hx⟩
  · simp [alternativeCause]

-- W21: necessity of the act transfers to its consequence under a worldwise bridge.
-- Universal quantification over specified admissible worlds; not proof of metaphysical accessibility.
theorem necessary_act_consequence {W : Type*} (create existsU : W → Prop)
    (hn : ∀ w, create w) (hb : ∀ w, create w → existsU w) : ∀ w, existsU w := by
  intro w
  exact hb w (hn w)

-- W22: necessary existence of a creator does not entail a necessary creation act.
theorem necessary_creator_contingent_act :
    ∃ G C U : Bool → Prop, (∀ w, G w) ∧ (∀ w, C w → G w ∧ U w) ∧
      C true ∧ ¬ C false ∧ U true ∧ ¬ U false := by
  refine ⟨fun _ => True, fun w => w = true, fun w => w = true, ?_⟩
  constructor
  · intro w
    trivial
  · constructor
    · intro w h
      exact ⟨True.intro,h⟩
    · decide

-- W23: self-cause exception is consistent in an unrestricted relation, but does not follow from symmetry-neutral rules.
def exceptionalCause (x y : Bool) : Prop := x = false
theorem self_exception_model :
    exceptionalCause false false ∧ exceptionalCause false true ∧
    ¬ exceptionalCause true true ∧ ¬ exceptionalCause true false := by simp [exceptionalCause]

-- W24: if all test distributions ignore an ontology label, adding it cannot alter test predictions.
theorem label_observational_equivalence {X Q : Type*} (predict : X → Q → ℚ)
    (x : X) : ∀ q, (fun (_ : Bool) => predict x q) false =
      (fun (_ : Bool) => predict x q) true := by
  intro q
  rfl

-- W25: finite process pattern can persist while component identity changes.
theorem process_invariance_witness : ∃ x y : Bool × Bool,
    x ≠ y ∧ (x.1 = x.2 ↔ y.1 = y.2) := by
  exact ⟨(false,false),(true,true),by decide,by decide⟩

-- W26: symmetry-neutral self-cause rules cannot yield a named exception.
theorem self_cause_symmetry (C : Bool → Bool → Prop)
    (hs : ∀ x y, C (!x) (!y) ↔ C x y) (hg : C false false) : C true true := by
  exact (hs false false).2 hg

-- W27: uniqueness under a complete fixed state excludes two different allowed continuations.
theorem unique_continuation_no_alternatives {A : Type*} (allowed : A → Prop)
    (hd : ∀ x y, allowed x → allowed y → x = y) :
    ¬ ∃ x y, allowed x ∧ allowed y ∧ x ≠ y := by
  rintro ⟨x,y,hx,hy,hn⟩
  exact hn (hd x y hx hy)

end Worldview
