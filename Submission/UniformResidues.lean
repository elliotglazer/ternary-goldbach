-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonEstimate
public import Submission.LeftWeight
public import Submission.ZeroWindow
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds

set_option autoImplicit true

@[expose] public section

/-!
# Size of a single critical residue
-/

open Real Complex Finset TernaryGoldbach.Explicit
noncomputable section
namespace GoldbachEnergy.PoissonWave

theorem one_le_rate (δ : ℝ) : 1 ≤ ‖twistRate δ‖ := by
  simpa [twistRate] using Complex.abs_re_le_norm (twistRate δ)

/-- Uniform on the full twist line, including arbitrarily small angular gaps. -/
theorem inverse_norm_le_gap (δ : ℝ) : 1/‖twistRate δ‖ ≤ gapAngle (twistRate δ) := by
  have hre : 0 < (twistRate δ).re := by simp [twistRate]
  have hz : twistRate δ ≠ 0 := by intro h; rw [h] at hre; simp at hre
  have hd : 0 ≤ gapAngle (twistRate δ) := (sub_pos.mpr (Complex.abs_arg_lt_pi_div_two_iff.mpr (Or.inl hre))).le
  have hh := Real.sin_le hd
  unfold gapAngle at hh; rw [Real.sin_pi_div_two_sub,Real.cos_abs,Complex.cos_arg hz] at hh
  simpa only [gapAngle,twistRate,Complex.sub_re,Complex.one_re,Complex.mul_re,Complex.I_re,Complex.ofReal_im,
    mul_zero,zero_mul,sub_zero] using hh

theorem critical_residue {N : ℝ} (hn : 1 ≤ N) (δ : ℝ) {s : ℂ} (hs : s.re=1/2) :
    ‖mellin (cancelledWeight N δ) s*(N:ℂ)^s‖ ≤
      Real.sqrt N*‖Complex.Gamma s*twistRate δ^(-s)‖+‖Complex.Gamma s‖ := by
  have hn0 : 0<N := by linarith
  have hnz : (N:ℂ)≠0 := by exact_mod_cast hn0.ne'
  have hpow : (N:ℂ)^s ≠ 0 := Complex.cpow_ne_zero_iff.mpr (Or.inl hnz)
  rw [cancelled_mellin_right hn δ (by rw [hs]; norm_num),Complex.cpow_neg (N:ℂ) s]
  have hid : (twistRate δ^(-s)-((N:ℂ)^s)⁻¹)*Complex.Gamma s*(N:ℂ)^s =
      Complex.Gamma s*twistRate δ^(-s)*(N:ℂ)^s-Complex.Gamma s  := by field_simp [hpow]
  rw [hid]
  apply (norm_sub_le _ _).trans_eq
  rw [norm_mul (Complex.Gamma s*_), norm_cpow_x hn0, hs, ← Real.sqrt_eq_rpow, mul_comm]

end GoldbachEnergy.PoissonWave
