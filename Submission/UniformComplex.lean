-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.UniformScalar

set_option autoImplicit true

@[expose] public section

/-!
# The logarithmic term at the trivial zero
-/

open Real
noncomputable section
namespace GoldbachEnergy.UniformScalar

theorem log_difference {N : ℝ} (hn : 1 ≤ N) {z : ℂ}
    (hr : 1 ≤ ‖z‖) (ha : |z.arg| < π/2) (hz : Real.log ‖z‖ ≤ Real.log N) :
    ‖Complex.log (N:ℂ)-Complex.log z‖ ≤ Real.log N + 2 := by
  have h := Complex.norm_le_abs_re_add_abs_im (Complex.log (N:ℂ)-Complex.log z)
  rw [← Complex.ofReal_log (by linarith : 0 ≤ N)] at h ⊢
  rw [Complex.sub_re,Complex.sub_im,Complex.ofReal_re,Complex.ofReal_im,Complex.log_re,
    Complex.log_im,zero_sub,abs_neg,abs_of_nonneg (sub_nonneg.mpr hz)] at h
  linarith only [h,ha,Real.pi_lt_four,Real.log_nonneg hr]

end GoldbachEnergy.UniformScalar
