import Mathlib
import Submission.Helpers

namespace Submission

theorem weak_goldbach (n : ℕ) (hn : 5 < n) (hodd : Odd n) :
    ∃ p q r : ℕ, p.Prime ∧ q.Prime ∧ r.Prime ∧ n = p + q + r := by
  obtain ⟨p, q, r, hp, hq, hr, hsum⟩ :=
    PalomarTernaryGoldbach.ternary_goldbach n hodd hn
  exact ⟨p, q, r, hp, hq, hr, hsum.symm⟩

end Submission
