-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonGamma
public import Submission.TernaryGoldbach.Explicit.XiPartial

set_option autoImplicit true

@[expose] public section

open Complex Set Filter TernaryGoldbach.Explicit
open scoped Real Topology

noncomputable section
namespace GoldbachEnergy.Poisson

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

theorem completed_shift (hχ : χ ≠ 1) {a : ℝ}
    (hpar : ∀ s : ℂ, χ.gammaFactor s = Gammaℝ (s+a))
    {s : ℂ} (hw : s+a ≠ 0) (hw' : 0 < (s+a+2).re) (hL : χ.LFunction s ≠ 0) :
    χ.completedLFunction s ≠ 0 ∧
    logDeriv χ.completedLFunction s =
      -(1 / 2) * Complex.log π + 1 / 2 * Complex.digamma ((s+a+2)/2) +
      logDeriv χ.LFunction s - 1/(s+a) := by
  simpa only [logDeriv_Gammaℝ hw'] using completed_shift_logDeriv hχ hpar hw hw' hL

/-- A norm bound on the good horizontal strips and on the right half-plane. -/
theorem completed_norm (hχ : χ ≠ 1) {s : ℂ} (hs : -1/2 ≤ s.re) (hn : 12 ≤ ‖s‖)
    (hL : χ.LFunction s ≠ 0) :
    χ.completedLFunction s ≠ 0 ∧
    ‖logDeriv χ.completedLFunction s‖ ≤ 4 + 8*Real.log (5+‖s‖) + ‖logDeriv χ.LFunction s‖ := by
  obtain ⟨a,ha,hpar⟩ := parity_shift χ
  have han : ‖(a:ℂ)‖ ≤ 1 := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg ha.1]; exact ha.2
  have hw : 11 ≤ ‖s+a‖ := by
    have h := norm_sub_norm_le s (-(a:ℂ))
    rw [sub_neg_eq_add, norm_neg] at h
    linarith
  have hw' : 8 ≤ ‖s+a+2‖ := by
    have h := norm_sub_norm_le (s+a) (-(2:ℂ))
    rw [sub_neg_eq_add, norm_neg, Complex.norm_ofNat] at h
    linarith
  have hwre : 1/2 ≤ (s+a+2).re := by simp; linarith [ha.1]
  have he := completed_shift hχ hpar (norm_pos_iff.mp (by linarith : 0 < ‖s+a‖))
    (by linarith : 0 < (s+a+2).re) hL
  refine ⟨he.1, ?_⟩
  rw [he.2]
  have h1 : ‖1/(s+a)‖ ≤ 1 := by
    rw [norm_div, norm_one, div_le_one (by linarith)]; linarith
  have hl : ‖-(1 / 2) * Complex.log π‖ ≤ 0.6 := by
    rw [norm_mul, show (π : ℂ) = ((π : ℝ) : ℂ) from rfl, ← Complex.ofReal_log Real.pi_pos.le,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos (Real.log_pos (by linarith [Real.pi_gt_three]))]
    have := log_pi_le
    simp only [norm_neg, norm_div, norm_one, Complex.norm_ofNat]
    linarith
  have hd : ‖(1 / 2 : ℂ) * Complex.digamma ((s+a+2)/2)‖ =
      1 / 2 * ‖Complex.digamma ((s+a+2)/2)‖ := by rw [norm_mul]; simp
  have hbound := norm_add_le (s+a) (2:ℂ)
  rw [Complex.norm_ofNat] at hbound
  have hlog : Real.log (2 + ‖s+a+2‖) ≤ Real.log (5 + ‖s‖) :=
    Real.log_le_log (by positivity) (by linarith [norm_add_le s (a:ℂ)])
  have hψ := norm_digamma_half_le hwre hw'
  apply (norm_sub_le _ _).trans
  apply (add_le_add_left (norm_add_le _ _) _).trans
  apply (add_le_add_left (add_le_add_left (norm_add_le _ _) _) _).trans
  linarith

end GoldbachEnergy.Poisson
