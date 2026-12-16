-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.SharpArcs
public import Submission.SharpModel
public import Submission.SharpMass

set_option autoImplicit true

/-!
# Uniform Fourier criterion for ternary Goldbach

We approximate the von Mangoldt wave at every scale from 6.6 × 10¹³ onward.
At each integer N we use the half scale only at frequency zero.
-/

@[expose] public section

open MeasureTheory TernaryGoldbach
noncomputable section
namespace GoldbachEnergy

/-- The major arc integral includes the intervals on both sides of the origin. -/
theorem uniform_major_lower {N : ℕ} (ho : Odd N) (hn : 132000000000000 ≤ N)
    (hw : SharpWaveAt N) (hen : EnergyBound N) :
    0.22*(N:ℝ)^2 < (∫ x in Set.Ioc (0:ℝ) 1 \ minorArcs N, integrand N x).re := by
  let S := Set.Ioc (0:ℝ) 1 \ minorArcs N
  have hr : 132000000000000 ≤ (N:ℝ) := by exact_mod_cast hn
  have hn' : 1 < (N:ℝ) := by linarith
  have hc : Continuous (integrand N) := ((continuous_wave N (zero_lt_one.trans hn')).pow 3).mul
    (continuous_e.comp (continuous_const.mul continuous_id).neg)
  have hif : IntegrableOn (integrand N) S volume := hc.integrableOn_Ioc.mono_set Set.sdiff_subset
  have hp := patched_pointwise_sharp hn (sharper_major hn' (log_132e12 hr) hw)
  have he := uniform_major_integral hn' hen (measurableSet_Ioc.diff (measurable_minorArcs N))
    Set.sdiff_subset (major_length_sharp hr) hp
  simp only [sub_mul, neg_mul] at he
  change ‖∫ x in S, integrand N x - (patchedModel N x)^3*e (-(N*x))‖ ≤ _ at he
  rw [integral_sub hif (patched_model_integrable_sharp hn), patched_model_identity_sharp hn] at he
  have hv := neg_le_of_abs_le ((Complex.abs_re_le_norm _).trans he)
  rw [Complex.sub_re] at hv
  linarith only [hv, GoldbachRoute.restricted_model_lower_sharp ho hn, sq_nonneg (N:ℝ)]

theorem ternary_of_uniform_fourier
    (hall : ∀ {X : ℝ}, 1 ≤ X → 31 ≤ Real.log X → SharpWaveAt X) :
    TernaryGoldbachFrom 132000000000000 := by
  intro N ho hn
  have hr : 132000000000000 ≤ (N:ℝ) := by exact_mod_cast hn
  have hp : 1 < (N:ℝ) := by linarith
  have hl := log_132e12 hr
  have hl' : 31 ≤ Real.log ((N:ℝ)/2) := by
    rw [Real.log_div (by linarith) (by norm_num)]
    linarith [Real.log_two_lt_d9]
  have hw := hall hp.le (by linarith)
  have hen := energy_of_uniform hr hl hw (hall (by linarith) hl')
  exact primes_of_uniform_integrals hn hl hen (measurable_minorArcs N) Set.sdiff_subset
    (sharper_minor hp hl hw) (uniform_major_lower ho hn hw hen)

end GoldbachEnergy
