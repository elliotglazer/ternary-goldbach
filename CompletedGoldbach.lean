module

public import TernaryGoldbach.Statement
import FromGRH
import GoldbachOpenAI

namespace CompletedGoldbach

/-- Every odd integer greater than five is a sum of three primes. -/
public theorem ternary_goldbach : TernaryGoldbach.Statement :=
  GoldbachFinite.ternary_of_grh GoldbachOpenAI.rh GoldbachOpenAI.grh

end CompletedGoldbach
