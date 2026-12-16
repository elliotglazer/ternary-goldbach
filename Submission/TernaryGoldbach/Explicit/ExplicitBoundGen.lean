-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.ZetaPoly
public import Submission.TernaryGoldbach.Explicit.ZeroSumGen

set_option autoImplicit true

@[expose] public section

open Complex MeasureTheory Set Filter Metric
open scoped Real Topology ArithmeticFunction.vonMangoldt

namespace TernaryGoldbach.Explicit

theorem polyDatum_L {N : ℕ} [NeZero N] {χ : DirichletCharacter ℂ N} (hχ : χ.IsPrimitive)
    (hχ1 : χ ≠ 1) : PolyDatum χ.LFunction (BP N) 11 where
  diff := DirichletCharacter.differentiable_LFunction hχ1
  center_ge := norm_L_center_ge χ
  bound := fun T w hw => norm_L_le_BP hχ hχ1 hw
  B_ge := fun T => le_trans (by norm_num) (one_le_BP (N := N) T)
  B_mono := fun T T' h => BP_mono N h
  growth := fun T0 m hT0 hm => log_BP_growth N hT0 hm
  κ_nonneg := by norm_num

theorem integral_exp_neg_mul_abs {θ : ℝ} (hθ : 0 < θ) :
    ∫ y : ℝ, Real.exp (-(θ * |y|)) = 2 / θ := by
  have := integral_comp_abs (f := fun t => Real.exp (-(θ * t)))
  rw [this]
  have h := Real.integral_rpow_mul_exp_neg_mul_Ioi (a := 1) (r := θ) one_pos hθ
  simp only [sub_self, Real.rpow_zero, one_mul, Real.rpow_one, Real.Gamma_one, mul_one] at h
  rw [h]; ring

end TernaryGoldbach.Explicit
