-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Statement
import Submission.FromGRH
import Submission.GoldbachOpenAI

set_option autoImplicit true

namespace CompletedGoldbach

/-- Every odd integer greater than five is a sum of three primes. -/
public theorem ternary_goldbach : TernaryGoldbach.Statement :=
  GoldbachFinite.ternary_of_grh GoldbachOpenAI.rh GoldbachOpenAI.grh

end CompletedGoldbach
