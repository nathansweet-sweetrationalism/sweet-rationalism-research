import Mathlib

/- L49–L72: independent compact bridges, not compiled in author environment.
   Each is a named, narrowly scoped proposition with a human proof in the audit.
   Preserve exact statements; changes must be logged and justified. -/
set_option autoImplicit false
namespace SweetBrashReadable

-- L49: compositional exact prediction; no surjectivity needed.


theorem likelihood_factor_discriminator (p q k : ℚ) (hk : k≠0) (h : p≠q) :
    p*k≠q*k := by intro e; exact h (mul_right_cancel₀ hk e)

-- L64: independence is one feasible coupling, conditional on valid marginals.

#print axioms likelihood_factor_discriminator
end SweetBrashReadable
