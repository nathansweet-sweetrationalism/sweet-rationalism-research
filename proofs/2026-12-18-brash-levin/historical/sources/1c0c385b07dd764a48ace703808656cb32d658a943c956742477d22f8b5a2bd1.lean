import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem invariant_word {S I : Type*} (F : S → I → S) (P : S → Prop)
    (h : ∀ s i, P s → P (F s i)) (s : S) (hs : P s) (w : List I) :
    P (w.foldl F s) := by
  induction w generalizing s with
  | nil => exact hs
  | cons i w ih => exact ih (F s i) (h s i hs)

-- L59: sufficiently long observation plateau identifies the hidden population.

#print axioms invariant_word
end SweetBrashReadable
