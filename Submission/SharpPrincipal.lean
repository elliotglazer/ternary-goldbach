-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.UniformPrincipal
public import Submission.SharpCutoff

set_option autoImplicit true

/-!
# Lower bound for the truncated principal model at 132 trillion
-/

public section


open Real Finset GoldbachEnergy

namespace GoldbachRoute

/-- The same lower constant works from the new endpoint. -/
theorem restricted_model_lower_sharp {N : ℕ} (ho : Odd N) (hn : 132000000000000 ≤ N) :
    0.2287*(N:ℝ)^2 < (restrictedModel N).re := by
  have hn' : (132000000000000 : ℝ) ≤ N := by exact_mod_cast hn
  have hp : 0<(N:ℝ) := lt_of_lt_of_le (by norm_num) hn'
  have hQ : 400 ≤ ⌊modulusCutoff N⌋₊ := by
    apply Nat.le_floor
    norm_num
    exact four_hundred_below_sharp_cutoff hn'
  let S := ∑ q ∈ Icc 1 ⌊modulusCutoff N⌋₊, GoldbachSingular.fourierCoefficient N q
  have hS : 1.25 ≤ S.re := GoldbachSingular.truncated_ramanujan_lower ho hQ
  have he : 0.22983 < S.re/(2*exp 1) := by
    rw [lt_div_iff₀ (by positivity)]
    linarith [exp_one_lt_d9]
  have herr := neg_le_of_abs_le ((Complex.abs_re_le_norm _).trans (restrictedModel_error_of_one_lt (by omega : 1 < N)))
  change -(0.00112*(N:ℝ)^2) ≤ (restrictedModel N-S*(((N:ℝ)^2/(2*exp 1):ℝ):ℂ)).re at herr
  rw [Complex.sub_re,Complex.mul_re] at herr
  simp only [Complex.ofReal_re,Complex.ofReal_im,mul_zero,sub_zero] at herr
  rw [show S.re*((N:ℝ)^2/(2*exp 1)) = (S.re/(2*exp 1))*(N:ℝ)^2 by ring] at herr
  linarith only [herr,mul_lt_mul_of_pos_right he (sq_pos_of_pos hp),sq_pos_of_pos hp]

end GoldbachRoute
