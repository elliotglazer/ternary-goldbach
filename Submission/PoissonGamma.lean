-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonCompleted

set_option autoImplicit true

@[expose] public section

open Complex Set Filter TernaryGoldbach.Explicit
open scoped Real Topology

noncomputable section
namespace GoldbachEnergy.Poisson

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

/-- Shift the archimedean argument two units to the right before evaluating
the logarithmic derivative. This avoids every gamma pole on the contour. -/
private theorem completed_shift_eq (hχ : χ ≠ 1) {a : ℝ}
    (hpar : ∀ s : ℂ, χ.gammaFactor s = Gammaℝ (s+a))
    {s : ℂ} (hw : s+a ≠ 0) (hw' : 0 < (s+a+2).re) :
    χ.completedLFunction s * (s+a) = (2 * π) * (Gammaℝ (s+a+2) * χ.LFunction s) := by
  have hg : χ.gammaFactor s ≠ 0 := by
    rw [hpar]
    intro he
    have hh := Gammaℝ_ne_zero_of_re_pos hw'
    rw [Gammaℝ_add_two hw, he] at hh
    simp at hh
  have hpi : (π:ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  rw [completed_eq hχ hg, hpar, Gammaℝ_add_two hw]
  field_simp

theorem completed_shift_logDeriv (hχ : χ ≠ 1) {a : ℝ}
    (hpar : ∀ s : ℂ, χ.gammaFactor s = Gammaℝ (s+a))
    {s : ℂ} (hw : s+a ≠ 0) (hw' : 0 < (s+a+2).re) (hL : χ.LFunction s ≠ 0) :
    χ.completedLFunction s ≠ 0 ∧
    logDeriv χ.completedLFunction s =
      logDeriv Gammaℝ (s+a+2) +
      logDeriv χ.LFunction s - 1/(s+a) := by
  have hpi : (π:ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hΓ := Gammaℝ_ne_zero_of_re_pos hw'
  have hcp : (2:ℂ) * π ≠ 0 := mul_ne_zero two_ne_zero hpi
  have hz : χ.completedLFunction s ≠ 0 := by
    have hh := completed_shift_eq hχ hpar hw hw'
    intro h
    rw [h,zero_mul] at hh
    exact (mul_ne_zero hcp (mul_ne_zero hΓ hL)) hh.symm
  refine ⟨hz, ?_⟩
  let w := fun t : ℂ => t+a
  let GammaShift := fun t : ℂ => Gammaℝ (t+a+2)
  have hshift : χ.completedLFunction * w =ᶠ[𝓝 s]
      fun t : ℂ => (2 * π) * ((GammaShift * χ.LFunction) t) := by
    have hU : {t : ℂ | t+a ≠ 0} ∈ 𝓝 s :=
      (isOpen_ne_fun (by fun_prop) continuous_const).mem_nhds hw
    have hV : {t : ℂ | 0 < (t+a+2).re} ∈ 𝓝 s :=
      (isOpen_lt continuous_const (by fun_prop)).mem_nhds hw'
    filter_upwards [hU,hV] with t ht ht'
    exact completed_shift_eq hχ hpar ht ht'
  have dw : HasDerivAt w 1 s := (hasDerivAt_id s).add_const (a : ℂ)
  have dv : HasDerivAt (fun t : ℂ => t+a+2) 1 s := dw.add_const 2
  have dg := gamma_differentiable hw'
  have dΓ : DifferentiableAt ℂ GammaShift s := by
    change DifferentiableAt ℂ (Gammaℝ ∘ (fun t : ℂ => t+a+2)) s
    exact DifferentiableAt.comp s dg dv.differentiableAt
  have hlog : logDeriv GammaShift s = logDeriv Gammaℝ (s+a+2) := by
    change logDeriv (Gammaℝ ∘ (fun t : ℂ => t+a+2)) s = _
    rw [logDeriv_comp (f := Gammaℝ) (g := fun t : ℂ => t+a+2)
      (x := s) dg dv.differentiableAt,dv.deriv,mul_one]
  have hwlog : logDeriv w s = 1/(s+a) := by rw [logDeriv_apply, dw.deriv]
  have eq := (logDeriv_congr_nhds hshift).eq_of_nhds
  rw [logDeriv_mul (f := χ.completedLFunction) (g := w) s hz hw
      (DirichletCharacter.differentiable_completedLFunction hχ s) dw.differentiableAt,
    logDeriv_const_mul (f := GammaShift * χ.LFunction) s _ hcp,
    logDeriv_mul (f := GammaShift) (g := χ.LFunction) s hΓ hL dΓ
      (DirichletCharacter.differentiable_LFunction hχ s),
    hlog, hwlog] at eq
  exact eq_sub_of_add_eq eq

end GoldbachEnergy.Poisson
