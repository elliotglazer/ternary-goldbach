-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.WaveSharpReal
public import Submission.PoissonEstimate

set_option autoImplicit true

@[expose] public section

/-!
# A smaller uniform bound from a shifted Poisson radius

This optional refinement replaces the constant 1.254 by 1.045 using
the same Poisson count at another point. At small ordinates the exact
hyperbolic cosine in the Gamma identity supplies the needed saving.
-/

open Real Complex
noncomputable section
namespace GoldbachEnergy.WaveSharp

private theorem gamma_near {z : ℂ} (hz : 1 ≤ ‖z‖) (hs : ‖z‖ ≤ 6/5)
    (hg : 1/‖z‖ ≤ π/2 - |z.arg|) (t : ℝ) :
    ‖Complex.Gamma (critical t)*z^(-critical t)‖ ≤ 1.95/Real.sqrt ‖z‖ := by
  have hz0 : z ≠ 0 := norm_pos_iff.mp (by linarith only [hz])
  rw [norm_mul,Complex.norm_cpow_of_ne_zero hz0]
  have hre : (-critical t).re = -(1/2:ℝ) := by simp [critical]
  have him : (-critical t).im = -t := by simp [critical]
  rw [hre,him,Real.rpow_neg (norm_nonneg _), ← Real.sqrt_eq_rpow, mul_neg, Real.exp_neg,
    div_inv_eq_mul, mul_comm ((Real.sqrt ‖z‖)⁻¹), ← mul_assoc, ← div_eq_mul_inv]
  apply div_le_div_of_nonneg_right _ (by positivity)
  apply (sq_le_sq₀ (by positivity) (by positivity)).mp
  rw [mul_pow,critical_gamma_sq, ← Real.exp_nat_mul, Nat.cast_ofNat,
    ← mul_assoc, div_mul_eq_mul_div, div_le_iff₀ (Real.cosh_pos _)]
  have h := hyperbolic_lower hz hs hg t
  linarith only [h, mul_le_mul_of_nonneg_right Real.pi_lt_d6.le (Real.exp_pos (2*z.arg*t)).le,
    Real.cosh_pos (π*t)]

private theorem regular_step {r t : ℝ} (hr : 1 ≤ r)
    (hs : 6/5 ≤ r ∨ 1/4 ≤ |t|/r) :
    2.508/Real.sqrt r*Real.exp (-(|t|/r)) ≤
      1.045*Real.sqrt r * poissonWeight (radius r) t := by
  have hr0 : 0 < r := by linarith only [hr]
  have hrad : 0 < radius r := zero_lt_one.trans_le (one_le_radius _)
  have h := mul_le_mul_of_nonneg_right (scale hr t hs) (Real.exp_pos (-(|t|/r))).le
  rw [mul_assoc (5/6*(r*radius r)), ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one] at h
  rw [poissonWeight, div_mul_eq_mul_div, ← mul_div_assoc,
    div_le_div_iff₀ (by positivity) (by positivity)]
  have hsquare := congrArg (fun a : ℝ => a * radius r) (Real.sq_sqrt hr0.le)
  linarith only [h,hsquare]

theorem gamma_estimate {s z : ℂ} (hs : s.re = 1/2) (hz : 1 ≤ ‖z‖)
    (hg : 1/‖z‖ ≤ π/2 - |z.arg|) :
    ‖Complex.Gamma s*z^(-s)‖ ≤
      1.045 * Real.sqrt ‖z‖ * poissonWeight (radius ‖z‖) s.im := by
  have he : critical s.im = s := by apply Complex.ext <;> simp [critical, hs]
  have hr : 0 < ‖z‖ := by linarith only [hz]
  by_cases h : 6/5 ≤ ‖z‖ ∨ 1/4 ≤ |s.im|/‖z‖
  · have hstep := critical_gamma_rate s.im (norm_pos_iff.mp hr)
    rw [he] at hstep
    have hgap := mul_le_mul_of_nonneg_right hg (abs_nonneg s.im)
    rw [div_mul_eq_mul_div,one_mul] at hgap
    have hp : Real.sqrt (2*π) ≤ 2.508 := by
      rw [Real.sqrt_le_left (by norm_num)]
      linarith only [Real.pi_lt_d6]
    exact hstep.trans ((mul_le_mul (div_le_div_of_nonneg_right hp (by positivity))
      (Real.exp_le_exp.mpr (neg_le_neg hgap)) (Real.exp_pos _).le (by positivity)).trans
      (regular_step hz h))
  · push Not at h
    have hstep := gamma_near hz h.1.le hg s.im
    rw [he] at hstep
    apply hstep.trans
    rw [radius, max_eq_left (by linarith only [h.1] : 5*‖z‖/6 ≤ 1), poissonWeight,
      ← mul_div_assoc, div_le_div_iff₀ (by positivity) (by positivity)]
    linarith only [scale_small hz h.1.le h.2.le,Real.sq_sqrt hr.le,hr]

def SharpEstimate (q : ℕ) (Z : Finset ℂ) (ord : ℂ → ℕ) : Prop :=
  ∀ (S : Finset ℂ), S ⊆ Z → (∀ s ∈ S, s.re = 1/2) →
  ∀ z : ℂ, 1 ≤ ‖z‖ → 1/‖z‖ ≤ π/2 - |z.arg| →
    ∑ s ∈ S, (ord s : ℝ)*‖Complex.Gamma s*z^(-s)‖ ≤
      1.045 * Real.sqrt ‖z‖ * (Real.log ((q : ℝ)*‖z‖)+4)

theorem sharp_of_count {q : ℕ} [NeZero q] {Z : Finset ℂ} {ord : ℂ → ℕ}
    (cnt : PoissonCount q Z ord) : SharpEstimate q Z ord := by
  intro S hS hline z hz hg
  have hq : (0:ℝ) < q := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne q)
  have hr := one_le_radius ‖z‖
  have hl := Real.log_le_log (mul_pos hq (zero_lt_one.trans_le hr))
    (mul_le_mul_of_nonneg_left (radius_le hz) hq.le)
  apply le_trans _ (mul_le_mul_of_nonneg_left
    ((cnt S hS hline _ hr).trans (add_le_add_left hl 4)) (by positivity))
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun s hs => ?_
  have h := mul_le_mul_of_nonneg_left (gamma_estimate (hline s hs) hz hg)
    (Nat.cast_nonneg (α := ℝ) (ord s))
  exact h.trans_eq (by ring)


end GoldbachEnergy.WaveSharp
