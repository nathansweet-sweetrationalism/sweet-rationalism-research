import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem conserved_word {S I V : Type*} (F : S → I → S) (C : S → V)
    (h : ∀ s i, C (F s i)=C s) (s : S) (w : List I) :
    C (w.foldl F s)=C s := by
  induction w generalizing s with
  | nil => rfl
  | cons i w ih => simpa only [List.foldl_cons, ih, h]

-- L57: nonnegative null flows split a fixed total without exceeding it.

#print axioms conserved_word
end SweetBrashReadable
