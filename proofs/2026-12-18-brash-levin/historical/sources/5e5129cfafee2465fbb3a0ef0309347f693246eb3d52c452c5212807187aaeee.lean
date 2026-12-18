import Mathlib

/- Candidate only. Not compiled in the authoring environment. The finite geometry
   is checked by two Python oracles; the rational statements here are separate. -/
namespace BrashPremiseLab

theorem no_exact_factor {X Y : Type} (h : X → Y) (p : X → ℚ)
    (x y : X) (heq : h x = h y) (hne : p x ≠ p y) :
    ¬ ∃ f : Y → ℚ, ∀ z, f (h z) = p z := by
  rintro ⟨f, hf⟩
  apply hne
  calc
    p x = f (h x) := (hf x).symm
    _ = f (h y) := congrArg f heq
    _ = p y := hf y

theorem bounded_shared_prediction (a b q e : ℚ)
    (ha : |a-q| ≤ e) (hb : |b-q| ≤ e) : b-a ≤ 2*e := by
  have ha' := (abs_le.mp ha).1
  have hb' := (abs_le.mp hb).2
  linarith

theorem robust_order (a b x y e f : ℚ)
    (hx : x ≤ a+e) (hy : b-f ≤ y) (hgap : a+e < b-f) : x < y := by
  exact lt_of_le_of_lt hx (lt_of_lt_of_le hgap hy)

def gain2 (h1 h2 h3 h4 h5 h6 : ℚ) : ℚ :=
    h1*(2/7)+h2*(1/2)+h3*(2/3)+h4*(4/5)+h5*(10/11)+h6

-- These explicit rational numbers are the grouped successor rates, not independent
-- biological observations. Geometry is independently checked in run.py.
def nextA : ℚ :=
    ((2/3)*gain2 8 4 2 0 0 0 + (4/3)*gain2 9 2 3 0 0 0 +
    (6/7)*gain2 9 4 3 0 0 0 + gain2 10 2 2 1 0 0 +
    (4/7)*gain2 10 2 4 0 0 0 + (8/7)*gain2 10 3 2 1 0 0)/(39/7)
def nextB : ℚ :=
    (2*gain2 8 4 2 0 0 0 + gain2 9 3 3 0 0 0 +
    (4/7)*gain2 9 4 3 0 0 0 + (4/7)*gain2 10 2 4 0 0 0 +
    (4/7)*gain2 10 3 2 1 0 0 + (4/7)*gain2 11 1 3 1 0 0 +
    (2/7)*gain2 11 2 1 2 0 0)/(39/7)

theorem static_gap : gain2 6 4 0 0 0 0 - gain2 7 2 1 0 0 0 = 1/21 := by
  norm_num [gain2]
theorem dynamic_gap : nextA = 14969/2457 ∧ nextB = 2381/390 ∧
    nextB-nextA = 313/24570 := by
  norm_num [nextA, nextB, gain2]

-- Four fixed non-neutral assays and exact P,E determine a signed difference
-- vector. The general arbitrary-ratio proof is in RESEARCH.md.
def assay (r a b c d e f : ℚ) : ℚ :=
  a*r/(5+r) + b*(2*r)/(4+2*r) + c*(3*r)/(3+3*r) +
  d*(4*r)/(2+4*r) + e*(5*r)/(1+5*r) + f

theorem fixed_assay_injective (a b c d e f : ℚ)
    (hP : a+b+c+d+e+f = 0)
    (hE : a+2*b+3*c+4*d+5*e+6*f = 0)
    (h1 : assay (1/16) a b c d e f = 0)
    (h2 : assay (1/8) a b c d e f = 0)
    (h3 : assay 2 a b c d e f = 0)
    (h4 : assay 16 a b c d e f = 0) :
    a=0 ∧ b=0 ∧ c=0 ∧ d=0 ∧ e=0 ∧ f=0 := by
  norm_num [assay] at h1 h2 h3 h4
  constructor
  · linarith only [hP,hE,h1,h2,h3,h4]
  constructor
  · linarith only [hP,hE,h1,h2,h3,h4]
  constructor
  · linarith only [hP,hE,h1,h2,h3,h4]
  constructor
  · linarith only [hP,hE,h1,h2,h3,h4]
  constructor <;> linarith only [hP,hE,h1,h2,h3,h4]

end BrashPremiseLab
