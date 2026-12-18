import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem equal_rows_mixture (p q w : ℚ) (h : p = q) :
    w*p+(1-w)*q=p := by rw [← h]; ring

-- L51: two errors bound the concealed difference, no order assumption.

#print axioms equal_rows_mixture
end SweetBrashReadable
