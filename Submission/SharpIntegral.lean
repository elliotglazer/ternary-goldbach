-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.SharpEnergy
public import Submission.SharpNumerics
public import Submission.Coefficient

set_option autoImplicit true

/-!
# Integral estimates for the uniform route

One Parseval integral controls both the approximation on the major arcs
and the entire contribution of the complementary frequencies.
-/

@[expose] public section
open MeasureTheory Real TernaryGoldbach
noncomputable section
namespace GoldbachEnergy

def EnergyBound (N : ℝ) : Prop :=
  (∫ α in Set.Ioc (0:ℝ) 1, ‖wave N α‖^2) ≤ 0.505*N*Real.log N

/-- The minor-arc integral for the full infinite series, on the period [0,1]. -/
theorem uniform_minor_integral {N c : ℝ} (hc : 0 ≤ c) (hn : 1 < N) (hen : EnergyBound N) {E : Set ℝ}
    (hE : MeasurableSet E) (hsub : E ⊆ Set.Ioc 0 1)
    (hsup : ∀ α ∈ E, ‖wave N α‖ ≤ c*N/Real.log N) :
    ‖∫ α in E, (wave N α)^3 * e (-N*α)‖ ≤ (c*0.505)*N^2 := by
  have hn0 : 0<N := zero_lt_one.trans hn
  have hL : 0<Real.log N := Real.log_pos (by linarith)
  let B := c*N/Real.log N
  have hb : 0 ≤ B := by dsimp [B]; positivity
  have hw := continuous_wave N hn0
  let v := fun x : ℝ => (wave N x)^3 * e (-N*x)
  have hv : Continuous v := by
    apply (hw.pow 3).mul; exact continuous_e.comp (continuous_const.mul continuous_id)
  have hi : IntegrableOn (fun x => ‖wave N x‖^2) (Set.Ioc (0:ℝ) 1) volume := (hw.norm.pow 2).integrableOn_Ioc
  have him : ∫ x in E, ‖wave N x‖^2 ≤ ∫ x in Set.Ioc (0:ℝ) 1, ‖wave N x‖^2 :=
    setIntegral_mono_set hi (ae_of_all _ (fun x => sq_nonneg _)) (ae_of_all _ (fun _ hx => hsub hx))
  calc ‖∫ x in E, v x‖ ≤ ∫ x in E, ‖v x‖ := norm_integral_le_integral_norm _
       _ ≤ ∫ x in E, B*‖wave N x‖^2 := by
         apply setIntegral_mono_on (hv.norm.integrableOn_Ioc.mono_set hsub)
           ((continuous_const.mul (hw.norm.pow 2)).integrableOn_Ioc.mono_set hsub) hE
         intro x hx
         simp only [v, norm_mul, norm_pow, norm_e, mul_one]
         calc ‖wave N x‖^3 = ‖wave N x‖ * ‖wave N x‖^2 := by ring
              _ ≤ _ := mul_le_mul_of_nonneg_right (hsup x hx) (sq_nonneg _)
       _ = B*(∫ x in E, ‖wave N x‖^2) := integral_const_mul _ _
       _ ≤ B*(0.505*N*Real.log N) := mul_le_mul_of_nonneg_left (him.trans hen) hb
       _ = _ := by dsimp [B]; field_simp

theorem cube_difference {a b : ℂ} {E : ℝ} (h : ‖a-b‖ ≤ E) :
    ‖a^3-b^3‖ ≤ 4.5*E*‖a‖^2 + 2.5*E^3 := by
  have hE := (norm_nonneg _).trans h
  have hb : ‖b‖ ≤ ‖a‖+E := by
    have h' := norm_sub_le a (a-b)
    rw [sub_sub_cancel] at h'
    linarith
  rw [show a^3-b^3=(a-b)*(a^2+a*b+b^2) by ring,norm_mul]
  have ht : ‖a^2+a*b+b^2‖ ≤ ‖a‖^2+‖a‖*‖b‖+‖b‖^2 := by
    calc _ ≤ ‖a^2+a*b‖+‖b^2‖ := norm_add_le _ _
         _ ≤ (‖a^2‖+‖a*b‖)+‖b^2‖ := add_le_add (norm_add_le _ _) (le_refl _)
         _ = _ := by rw [norm_pow,norm_pow,norm_mul]
  calc _ ≤ E*(‖a‖^2+‖a‖*‖b‖+‖b‖^2) := mul_le_mul h ht (norm_nonneg _) hE
       _ ≤ E*(‖a‖^2+‖a‖*(‖a‖+E)+(‖a‖+E)^2) := by gcongr
       _ ≤ _ := by nlinarith only [mul_nonneg hE (sq_nonneg (‖a‖-E))]

/-- A pointwise error of 0.0031 N/log N on major arcs consumes under 0.0071 N²
of the integrated budget. The total arc length is bounded in the premise. -/
theorem uniform_major_integral {N : ℝ} (hn : 1 < N) (hen : EnergyBound N) {S : Set ℝ}
    (hS : MeasurableSet S) (hsub : S ⊆ Set.Ioc 0 1)
    (hlen : volume.real S ≤ 4.4*(Real.log N)^3/N) {P : ℝ → ℂ}
    (hp : ∀ x ∈ S, ‖wave N x-P x‖ ≤ 0.0031*N/Real.log N) :
    ‖∫ x in S, ((wave N x)^3-(P x)^3)*e (-N*x)‖ ≤ 0.0071*N^2 := by
  have hn0 : 0<N := zero_lt_one.trans hn
  have hL : 0<Real.log N := Real.log_pos (by linarith)
  let E := 0.0031*N/Real.log N
  have hE : 0≤E := by dsimp [E]; positivity
  have hw := continuous_wave N hn0
  have hi : IntegrableOn (fun x => ‖wave N x‖^2) (Set.Ioc (0:ℝ) 1) volume := (hw.norm.pow 2).integrableOn_Ioc
  have hei := setIntegral_mono_set hi (ae_of_all _ (fun x => sq_nonneg _)) (ae_of_all _ (fun _ hx => hsub hx))
  have hbound := hei.trans hen
  have hsfin : volume S ≠ ⊤ := (measure_mono hsub).trans_lt (by simp) |>.ne
  have hk : IntegrableOn (fun _ : ℝ => 2.5*E^3) S volume := integrableOn_const hsfin
  have hi' := (hi.mono_set hsub).const_mul (4.5*E)
  apply (norm_integral_le_of_norm_le (hi'.add hk) ((ae_restrict_mem hS).mono (fun x hx => ?_))).trans
  · simp only [Pi.add_apply]
    rw [integral_add hi' hk, integral_const_mul, setIntegral_const, smul_eq_mul]
    calc _ ≤ 4.5*E*(0.505*N*Real.log N) + (4.4*(Real.log N)^3/N)*(2.5*E^3) := by gcongr
         _ ≤ _ := by
           dsimp [E]
           rw [show 4.5*(0.0031*N/Real.log N)*(0.505*N*Real.log N)+(4.4*(Real.log N)^3/N)*(2.5*(0.0031*N/Real.log N)^3) = 0.007045077701*N^2 by field_simp; ring]
           exact mul_le_mul_of_nonneg_right (by norm_num) (sq_nonneg _)
  · rw [norm_mul,norm_e,mul_one]
    exact cube_difference (hp x hx)

/-- The positive margin is uniform, including the loss to prime powers. -/
theorem primes_of_uniform_integrals {N : ℕ} (hn : 132000000000000 ≤ N)
    (hl : 32.5 ≤ Real.log N) (hen : EnergyBound N) {E : Set ℝ}
    (hE : MeasurableSet E) (hsub : E ⊆ Set.Ioc 0 1)
    (hminor : ∀ α ∈ E, ‖wave N α‖ ≤ 0.43*N/Real.log N)
    (hmajor : 0.22*(N:ℝ)^2 < (∫ x in Set.Ioc (0:ℝ) 1 \ E, integrand N x).re) :
    IsSumOfThreePrimes N := by
  by_contra h
  have hn0 : 0 < N := by omega
  have hr0 : 0 < (N:ℝ) := by exact_mod_cast hn0
  have hr : 1 < (N:ℝ) := by exact_mod_cast (show 1 < N by omega)
  have hu := small_nonprime_sharp hn h
  rw [← coefficient N hn0] at hu
  have hsq : 12*Real.log N^2 ≤ 0.0012*√(N:ℝ) := by
    have h1 := sharper_log_fourth hr hl
    have h2 : (32.5:ℝ)^2 ≤ (Real.log N)^2 := pow_le_pow_left₀ (by norm_num) hl _
    have h3 := mul_le_mul_of_nonneg_left h2 (sq_nonneg (Real.log N))
    nlinarith only [h1,h3,sq_nonneg (Real.log N)]
  have hbound : 12 * (N:ℝ) * √(N:ℝ) * Real.log N^2 ≤ 0.0012 * (N:ℝ)^2 := by
    have tmp := mul_le_mul_of_nonneg_left hsq (mul_nonneg hr0.le (Real.sqrt_nonneg (N:ℝ)))
    calc _ = ((N:ℝ)*√(N:ℝ))*(12*Real.log N^2) := by ring
         _ ≤ _ := tmp
         _ = _ := by nlinarith only [congrArg (fun y : ℝ => (N:ℝ) * y) (Real.sq_sqrt hr0.le)]
  have hcint : Continuous (integrand N) :=
    ((continuous_wave N hr0).pow 3).mul (continuous_e.comp (continuous_const.mul continuous_id).neg)
  have his : IntegrableOn (integrand N) (Set.Ioc (0:ℝ) 1) volume := hcint.integrableOn_Ioc
  rw [setIntegral_sdiff hE his hsub, Complex.sub_re] at hmajor
  have hm : ‖∫ x in E, integrand N x‖ ≤ (0.43*0.505) * (N:ℝ)^2 := by
    simpa only [integrand, neg_mul] using
      uniform_minor_integral (by norm_num : (0:ℝ) ≤ 0.43) hr hen hE hsub hminor
  have hlow := neg_le_of_abs_le ((Complex.abs_re_le_norm _).trans hm)
  linarith only [hu.trans hbound,hlow,hmajor,sq_nonneg (N:ℝ)]

end GoldbachEnergy
