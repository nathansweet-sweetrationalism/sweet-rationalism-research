import Std

/-!
A finite, two-stage measurement certificate.
The policy cannot see the world: it sees the first image, then the chosen
follow-up and its returned observation. Unreadability is an observation.
Utilities, baseline values and costs are exact integers in a common unit.
This file checks declared scenarios and deterministic policies, not the
adequacy of a biological model, a missingness law or the costs.
-/

namespace SweetBrash.MeasurementValue

set_option autoImplicit false

structure Policy (O A R D : Type) where
  next : O → A
  finish : O → A → R → D

structure Study (W O A R D : Type) where
  image : W → O
  follow : W → A → R
  available : W → O → A → Bool
  terminalAllowed : W → O → A → R → D → Bool
  initialCost : W → Int
  followCost : W → A → Int
  payoff : W → D → Int
  baseline : W → Int

variable {W O A R D : Type}

def decision (s : Study W O A R D) (p : Policy O A R D) (w : W) : D :=
  let o := s.image w
  let a := p.next o
  p.finish o a (s.follow w a)

def legal (s : Study W O A R D) (p : Policy O A R D) (w : W) : Bool :=
  let o := s.image w
  let a := p.next o
  let r := s.follow w a
  s.available w o a && s.terminalAllowed w o a r (p.finish o a r)

def net (s : Study W O A R D) (p : Policy O A R D) (w : W) : Int :=
  s.payoff w (decision s p w) - s.initialCost w -
    s.followCost w (p.next (s.image w)) - s.baseline w

def Wins (s : Study W O A R D) (p : Policy O A R D) (w : W) : Prop :=
  legal s p w = true ∧ 0 < net s p w

def winsb (s : Study W O A R D) (p : Policy O A R D) (w : W) : Bool :=
  legal s p w && decide (0 < net s p w)

theorem winsb_spec (s : Study W O A R D) (p : Policy O A R D) (w : W) :
    winsb s p w = true ↔ Wins s p w := by
  simp [winsb, Wins, Bool.and_eq_true]

def firstPassing {α : Type} (f : α → Bool) : List α → Option α
  | [] => none
  | a :: as => if f a then some a else firstPassing f as

theorem firstPassing_some {α : Type} (f : α → Bool) (xs : List α) (p : α)
    (h : firstPassing f xs = some p) : p ∈ xs ∧ f p = true := by
  induction xs with
  | nil => simp [firstPassing] at h
  | cons a as ih =>
    cases ha : f a with
    | false =>
      have h' : firstPassing f as = some p := by simpa [firstPassing, ha] using h
      obtain ⟨hm, hf⟩ := ih h'
      exact ⟨List.mem_cons_of_mem _ hm, hf⟩
    | true =>
      have he : a = p := by simpa [firstPassing, ha] using h
      subst p
      exact ⟨List.mem_cons_self, ha⟩

theorem firstPassing_none {α : Type} (f : α → Bool) (xs : List α) :
    firstPassing f xs = none ↔ ∀ p ∈ xs, f p = false := by
  induction xs with
  | nil => simp [firstPassing]
  | cons a as ih =>
    cases ha : f a <;> simp [firstPassing, ha, ih]

/-- The search inspects one candidate policy across every admitted world. -/
def search (s : Study W O A R D) (worlds : List W)
    (policies : List (Policy O A R D)) : Option (Policy O A R D) :=
  firstPassing (fun p => worlds.all (winsb s p)) policies

theorem search_go (s : Study W O A R D) (ws : List W)
    (ps : List (Policy O A R D)) (p : Policy O A R D)
    (h : search s ws ps = some p) : p ∈ ps ∧ ∀ w ∈ ws, Wins s p w := by
  obtain ⟨hm, hb⟩ := firstPassing_some (fun p => ws.all (winsb s p)) ps p h
  exact ⟨hm, fun w hw => (winsb_spec s p w).mp ((List.all_eq_true.mp hb) w hw)⟩

theorem search_noGo_iff (s : Study W O A R D) (ws : List W)
    (ps : List (Policy O A R D)) :
    search s ws ps = none ↔ ¬ ∃ p ∈ ps, ∀ w ∈ ws, Wins s p w := by
  rw [search, firstPassing_none]
  constructor
  · intro h ⟨p, hp, hw⟩
    have ha : ws.all (winsb s p) = true :=
      List.all_eq_true.mpr (fun w hx => (winsb_spec s p w).mpr (hw w hx))
    rw [h p hp] at ha
    cases ha
  · intro h p hp
    cases hval : ws.all (winsb s p) with
    | false => rfl
    | true =>
      exact False.elim (h ⟨p, hp, fun w hw =>
        (winsb_spec s p w).mp ((List.all_eq_true.mp hval) w hw)⟩)

/-- Produce a concrete rejecting world when the policy fails the listed scenarios. -/
def rejectingWorld (s : Study W O A R D) (ws : List W)
    (p : Policy O A R D) : Option W :=
  firstPassing (fun w => !(winsb s p w)) ws

theorem rejectingWorld_sound (s : Study W O A R D) (ws : List W)
    (p : Policy O A R D) (w : W) (h : rejectingWorld s ws p = some w) :
    w ∈ ws ∧ ¬ Wins s p w := by
  obtain ⟨hm, hf⟩ := firstPassing_some (fun w => !(winsb s p w)) ws w h
  refine ⟨hm, fun hwin => ?_⟩
  have ht := (winsb_spec s p w).mpr hwin
  simp [ht] at hf

theorem search_rejected_policy_has_counterexample
    (s : Study W O A R D) (ws : List W) (ps : List (Policy O A R D))
    (h : search s ws ps = none) (p : Policy O A R D) (hp : p ∈ ps) :
    ∃ w ∈ ws, rejectingWorld s ws p = some w ∧ ¬ Wins s p w := by
  cases hw : rejectingWorld s ws p with
  | none =>
    have hf := (firstPassing_none (fun w => !(winsb s p w)) ws).mp hw
    have hall : ∀ w ∈ ws, Wins s p w := by
      intro w hm
      have hh := hf w hm
      apply (winsb_spec s p w).mp
      cases hb : winsb s p w with
      | true => rfl
      | false => simp [hb] at hh
    exact False.elim ((search_noGo_iff s ws ps).mp h ⟨p, hp, hall⟩)
  | some w =>
    obtain ⟨hm, hn⟩ := rejectingWorld_sound s ws p w hw
    exact ⟨w, hm, rfl, hn⟩

inductive Verdict where
  | go | noGo | undetermined
  deriving DecidableEq, Repr

/-- scopeOK is an external qualification gate, not a data-quality theorem.
    An empty world or policy list never yields a certificate. -/
def certify (scopeOK : Bool) (s : Study W O A R D) (ws : List W)
    (ps : List (Policy O A R D)) : Verdict :=
  match scopeOK, ws, ps with
  | true, w :: wt, p :: pt =>
    match search s (w :: wt) (p :: pt) with
    | some _ => .go
    | none => .noGo
  | _, _, _ => .undetermined

theorem unqualified_abstains (s : Study W O A R D) (ws : List W)
    (ps : List (Policy O A R D)) :
    certify false s ws ps = .undetermined := by
  cases ws <;> cases ps <;> rfl

theorem go_iff (s : Study W O A R D) (w : W) (ws : List W)
    (p : Policy O A R D) (ps : List (Policy O A R D)) :
    certify true s (w :: ws) (p :: ps) = .go ↔
      ∃ q ∈ p :: ps, ∀ u ∈ w :: ws, Wins s q u := by
  cases h : search s (w :: ws) (p :: ps) with
  | none =>
    have hn := (search_noGo_iff s (w :: ws) (p :: ps)).mp h
    constructor
    · intro bad
      simp [certify, h] at bad
    · intro yes
      exact False.elim (hn yes)
  | some q =>
    obtain ⟨hq, hw⟩ := search_go s (w :: ws) (p :: ps) q h
    constructor
    · intro _
      exact ⟨q, hq, hw⟩
    · intro _
      simp [certify, h]

theorem noGo_iff (s : Study W O A R D) (w : W) (ws : List W)
    (p : Policy O A R D) (ps : List (Policy O A R D)) :
    certify true s (w :: ws) (p :: ps) = .noGo ↔
      ¬ ∃ q ∈ p :: ps, ∀ u ∈ w :: ws, Wins s q u := by
  cases h : search s (w :: ws) (p :: ps) with
  | none =>
    constructor
    · intro _
      exact (search_noGo_iff s (w :: ws) (p :: ps)).mp h
    · intro _
      simp [certify, h]
  | some q =>
    obtain ⟨hq, hw⟩ := search_go s (w :: ws) (p :: ps) q h
    constructor
    · intro bad
      simp [certify, h] at bad
    · intro hn
      exact False.elim (hn ⟨q, hq, hw⟩)

/-- Equal actual histories force equal decisions; there is no oracle world input. -/
theorem decision_same_visible_history (s : Study W O A R D) (p : Policy O A R D)
    (w₁ w₂ : W) (h₁ : s.image w₁ = s.image w₂)
    (h₂ : s.follow w₁ (p.next (s.image w₁)) = s.follow w₂ (p.next (s.image w₂))) :
    decision s p w₁ = decision s p w₂ := by
  change p.finish (s.image w₁) (p.next (s.image w₁)) (s.follow w₁ (p.next (s.image w₁))) =
    p.finish (s.image w₂) (p.next (s.image w₂)) (s.follow w₂ (p.next (s.image w₂)))
  rw [h₂, h₁]

namespace Fixtures

def bitWorlds : List Bool := [false, true]
def constant (b : Bool) : Policy Unit Unit Unit Bool := ⟨fun _ => (), fun _ _ _ => b⟩
def opposite : Study Bool Unit Unit Unit Bool where
  image _ := ()
  follow _ _ := ()
  available _ _ _ := true
  terminalAllowed _ _ _ _ _ := true
  initialCost _ := 1
  followCost _ _ := 0
  payoff w d := if w = d then 4 else -4
  baseline _ := 0

theorem opposite_oracles_each_pass : ∀ w : Bool, Wins opposite (constant w) w := by
  intro w
  cases w <;> apply (winsb_spec _ _ _).mp <;> decide

theorem opposite_no_common_policy : ¬ ∃ p : Policy Unit Unit Unit Bool,
    ∀ w : Bool, Wins opposite p w := by
  rintro ⟨p, h⟩
  have ha : p.next () = () := Subsingleton.elim _ _
  cases hp : p.finish () () () with
  | false => have hf := h true; simp [Wins, legal, net, decision, opposite, ha, hp] at hf
  | true => have hf := h false; simp [Wins, legal, net, decision, opposite, ha, hp] at hf

theorem opposite_noGo : certify true opposite bitWorlds [constant false, constant true] =
    .noGo := by decide

def pairs : List (Bool × Bool) := [(false,false), (false,true), (true,false), (true,true)]
def parity (w : Bool × Bool) : Bool := w.1 != w.2
def lone (pickFirst : Bool) : Study (Bool × Bool) Bool Unit Unit Bool where
  image w := if pickFirst then w.1 else w.2
  follow _ _ := ()
  available _ _ _ := true
  terminalAllowed _ _ _ _ _ := true
  initialCost _ := 1
  followCost _ _ := 0
  payoff w d := if parity w = d then 4 else -4
  baseline _ := 0

def oneBit (lo hi : Bool) : Policy Bool Unit Unit Bool :=
  ⟨fun _ => (), fun o _ _ => if o then hi else lo⟩
def oneBitPolicies : List (Policy Bool Unit Unit Bool) :=
  [oneBit false false, oneBit false true, oneBit true false, oneBit true true]

theorem either_measurement_alone_loses :
    certify true (lone true) pairs oneBitPolicies = .noGo ∧
    certify true (lone false) pairs oneBitPolicies = .noGo := by decide

def paired : Study (Bool × Bool) Bool Bool (Option Bool) Bool where
  image w := w.1
  follow w buy := if buy then some w.2 else none
  available _ _ _ := true
  terminalAllowed _ _ _ _ _ := true
  initialCost _ := 1
  followCost _ buy := if buy then 1 else 0
  payoff w d := if parity w = d then 4 else -4
  baseline _ := 0

def combine : Policy Bool Bool (Option Bool) Bool :=
  ⟨fun _ => true, fun first _ second => first != second.getD false⟩

theorem paired_go : certify true paired pairs [combine] = .go := by decide
theorem paired_positive_margin : ∀ w ∈ pairs, net paired combine w = 2 := by
  intro w hw
  rcases w with ⟨a,b⟩
  cases a <;> cases b <;> decide

inductive Step where
  | stop | clearerStill | movie
  deriving DecidableEq, Repr

def visibility : Study Bool Bool Step Bool Step where
  image w := w   -- false means unreadable, not an absent boundary
  follow _ a := a != .stop
  available _ visible a := visible || a != .movie
  terminalAllowed _ _ a _ d := decide (a = d)
  initialCost _ := 1
  followCost _ a := match a with | .stop => 0 | .clearerStill => 1 | .movie => 3
  payoff w d := match d with | .stop => 0 | .clearerStill => if w then 1 else 3 | .movie => if w then 7 else 0
  baseline _ := 0

def fixed (a : Step) : Policy Bool Step Bool Step := ⟨fun _ => a, fun _ a _ => a⟩
def adaptive : Policy Bool Step Bool Step :=
  ⟨fun v => if v then .movie else .clearerStill, fun _ a _ => a⟩

theorem unreadable_movie_illegal : legal visibility (fixed .movie) false = false := by decide
theorem stop_policy_cost_not_ignored : net visibility (fixed .stop) false = -1 := by decide
theorem adaptive_go : certify true visibility bitWorlds [fixed .movie, adaptive] = .go := by decide
theorem all_fixed_actions_noGo :
    certify true visibility bitWorlds [fixed .stop, fixed .clearerStill, fixed .movie] =
      .noGo := by decide
theorem visible_policy_margins : net visibility adaptive false = 1 ∧
    net visibility adaptive true = 3 := by decide
theorem unreadable_is_counterexample :
    rejectingWorld visibility bitWorlds (fixed .movie) = some false := by decide
theorem image_undetermined : certify false visibility bitWorlds [adaptive] = .undetermined := by decide
theorem empty_worlds_undetermined : certify true visibility [] [adaptive] = .undetermined := by decide
theorem empty_policies_undetermined : certify true visibility bitWorlds [] = .undetermined := by decide

#print axioms search_go
#print axioms search_noGo_iff
#print axioms rejectingWorld_sound
#print axioms search_rejected_policy_has_counterexample
#print axioms go_iff
#print axioms noGo_iff
#print axioms decision_same_visible_history
#print axioms opposite_no_common_policy
#print axioms either_measurement_alone_loses
#print axioms paired_go
#print axioms adaptive_go
#print axioms all_fixed_actions_noGo
#print axioms visible_policy_margins

end Fixtures
end SweetBrash.MeasurementValue
