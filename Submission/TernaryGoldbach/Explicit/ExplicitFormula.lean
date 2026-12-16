-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.Datum

set_option autoImplicit true

@[expose] public section


/-!
# The explicit formula for a primitive nonprincipal character

Specialize the contour identity of the abstract L-datum. Mellin inversion
evaluates the right vertical line in terms of the weighted prime sum.
-/

open Complex MeasureTheory Set Filter Asymptotics
open scoped Real Topology ArithmeticFunction.vonMangoldt Interval

namespace TernaryGoldbach.Explicit

/-- **`L'/L` on the line `ℜs = −1/2`**: `|L'/L(−1/2 + iy)| ≤ (2/log 2 + 4.8) log(B_y/0.355)`. -/
theorem norm_logDeriv_L_left {N : ℕ} [NeZero N] {χ : DirichletCharacter ℂ N} (hχ : χ.IsPrimitive)
    (hχ1 : χ ≠ 1) (y : ℝ) :
    ‖logDeriv χ.LFunction (((-1 / 2 : ℝ) : ℂ) + y * I)‖ ≤
      Real.log (BT N y / 0.355) / Real.log 2 / (1 / 2) + 4.8 * Real.log (BT N y / 0.355) := by
  exact norm_logDeriv_leftD (ldatum_L hχ hχ1) y

/-- Sum over the zeros of the primitive character and pass to the limit along good heights. -/
theorem explicit_formula_gen {N : ℕ} [NeZero N] {χ : DirichletCharacter ℂ N} (hχ : χ.IsPrimitive)
    (hχ1 : χ ≠ 1) {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {x : ℝ} (hx : 0 < x) :
    ∃ T : ℕ → ℝ, (∀ k : ℕ, T k ∈ Icc ((k : ℝ) + 1) ((k : ℝ) + 2)) ∧
      Tendsto (fun k => ∑ u ∈ zerosRect χ (T k), (multRect χ (T k) u : ℂ) * (mellin φ u * (x : ℂ) ^ u))
        atTop (𝓝 (-SsumG χ φ x - (1 / (2 * π) : ℂ) *
          ∫ y : ℝ, hIntG χ φ x (((-1 / 2 : ℝ) : ℂ) + y * I))) := by
  obtain ⟨T,hT,h⟩ := explicit_formulaD (ldatum_L hχ hχ1) hφ hx
  refine ⟨T,hT,?_⟩
  have hR : (∫ y : ℝ, hIntD χ.LFunction φ x (((3 / 2 : ℝ) : ℂ) + y * I)) =
      -∫ y : ℝ, Fline χ φ x (((3 / 2 : ℝ) : ℂ) + y * I) := by
    rw [← integral_neg]
    exact integral_congr_ae (Eventually.of_forall fun y =>
      hIntG_eq_neg_Fline χ φ x (((3 / 2 : ℝ) : ℂ) + y * I))
  rw [hR, mul_sub, mul_neg, ← SsumG_eq_line χ hφ hx] at h
  exact h

end TernaryGoldbach.Explicit
