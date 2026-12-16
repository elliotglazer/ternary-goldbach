-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import Mathlib

set_option autoImplicit true

/-!
# Fourier budgets with leading constant 1.045

All estimates in this module concern the explicit real error formula.
The stronger error budgets at log N ≥ 33 and the lower cutoff at log N ≥ 32.5
use a common scaling proof. The auxiliary bounds involve L² √(X/N) and
(log X + 4)/L, where L = log N.
-/

namespace GoldbachEnergy

private theorem sharp_scale {N K σ : ℝ} (hN : 1 < N) (hk : 32 ≤ K)
    (hL : K ≤ Real.log N) (hnum : K^4 ≤ σ * Real.exp (K / 2)) :
    (Real.log N)^4 ≤ σ * Real.sqrt N := by
  let L := Real.log N
  have hn : 0 < N := zero_lt_one.trans hN
  have hp : 0 < L := Real.log_pos hN
  have hk0 : 0 < K := by linarith only [hk]
  have hx := Real.log_le_sub_one_of_pos (show 0 < L / K by positivity)
  have hlog : Real.log ((L / K)^4) ≤ (L - K) / 2 := by
    rw [Real.log_pow]
    have hy : L / K - 1 ≤ (L - K) / 8 := by
      rw [sub_le_iff_le_add, div_le_iff₀ hk0]
      change K ≤ L at hL
      linarith only [mul_nonneg (sub_nonneg.mpr hL)
        (sub_nonneg.mpr (show 8 ≤ K by linarith only [hk]))]
    norm_num
    linarith only [hx, hy]
  have hpow := Real.exp_le_exp.mpr hlog
  rw [Real.exp_log (by positivity)] at hpow
  have hs : Real.sqrt N = Real.exp (L / 2) := by
    rw [Real.sqrt_eq_rpow, Real.rpow_def_of_pos hn]
    congr 1
    unfold L
    ring
  have h1 := mul_le_mul hpow hnum (by positivity) (Real.exp_pos _).le
  calc
    L^4 = (L / K)^4 * K^4 := by field_simp
    _ ≤ Real.exp ((L - K) / 2) * (σ * Real.exp (K / 2)) := h1
    _ = σ * Real.sqrt N := by
      rw [hs, mul_left_comm, ← Real.exp_add]
      congr 2
      ring

private theorem exp_sixteen_lower : (2.7182 : ℝ)^16 ≤ Real.exp 16 := by
  rw [show (16 : ℝ) = (16 : ℕ) * (1 : ℝ) by norm_num, Real.exp_nat_mul]
  apply pow_le_pow_left₀ (by norm_num)
  linarith only [Real.exp_one_gt_d9]

private theorem exp_half_lower : 1.6487 ≤ Real.exp (1 / 2) := by
  apply le_of_sq_le_sq _ (Real.exp_pos _).le
  rw [pow_two (Real.exp _), ← Real.exp_add, show (1 : ℝ) / 2 + 1 / 2 = 1 by norm_num]
  linarith only [Real.exp_one_gt_d9]

/-- Fourth-power control from the scale 33. -/
public theorem sharp_log_fourth {N : ℝ} (hN : 1 < N) (hL : 33 ≤ Real.log N) :
    (Real.log N)^4 ≤ 0.0811 * Real.sqrt N := by
  apply sharp_scale hN (by norm_num) hL
  rw [show (33 : ℝ) / 2 = 16 + 1 / 2 by norm_num, Real.exp_add]
  exact le_trans (by norm_num) (mul_le_mul_of_nonneg_left
    (mul_le_mul exp_sixteen_lower exp_half_lower (by norm_num) (Real.exp_pos _).le)
    (by norm_num))

/-- Fourth-power control from the scale 32.5. -/
public theorem sharper_log_fourth {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N) :
    (Real.log N)^4 ≤ 0.098 * Real.sqrt N := by
  have hq : 1.284 ≤ Real.exp (1 / 4) := by
    apply le_of_sq_le_sq _ (Real.exp_pos _).le
    rw [pow_two (Real.exp _), ← Real.exp_add, show (1 : ℝ) / 4 + 1 / 4 = 1 / 2 by norm_num]
    linarith only [exp_half_lower]
  apply sharp_scale hN (by norm_num) hL
  rw [show (32.5 : ℝ) / 2 = 16 + 1 / 4 by norm_num, Real.exp_add]
  exact le_trans (by norm_num) (mul_le_mul_of_nonneg_left
    (mul_le_mul exp_sixteen_lower hq (by norm_num) (Real.exp_pos _).le)
    (by norm_num))

/-- Large rational scales lie above 200 L². -/
public theorem sharper_large_X {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N) :
    200 * (Real.log N)^2 ≤ 0.1 * Real.sqrt N := by
  have h := pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 32.5) hL 2
  have hs := mul_le_mul_of_nonneg_right h (sq_nonneg (Real.log N))
  linarith only [hs, sharper_log_fourth hN hL, Real.sqrt_nonneg N]

/-- Every major-arc scale remains inside the full error estimate. -/
public theorem sharper_major_X {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N) :
    6 * (Real.log N)^2 ≤ 3.55 * Real.sqrt N := by
  linarith only [sharper_large_X hN hL, sq_nonneg (Real.log N), Real.sqrt_nonneg N]

public theorem sharp_large_X {N : ℝ} (hN : 1 < N) (hL : 33 ≤ Real.log N) :
    200 * (Real.log N)^2 ≤ 0.1 * Real.sqrt N :=
  sharper_large_X hN (by linarith only [hL])

public theorem sharp_major_X {N : ℝ} (hN : 1 < N) (hL : 33 ≤ Real.log N) :
    6 * (Real.log N)^2 ≤ 3.55 * Real.sqrt N :=
  sharper_major_X hN (by linarith only [hL])

private theorem budget_of_scaled_bounds {N X A B C : ℝ}
    (hN : 1 < N) (hL : 32.5 ≤ Real.log N) (hX : 1 ≤ X)
    (hA : 0 ≤ A) (hB : 0 ≤ B)
    (hsize : (Real.log N)^2 * Real.sqrt X ≤ A * Real.sqrt N)
    (hlog : Real.log X + 4 ≤ B * Real.log N)
    (hc : 1.045 * A * B + 580 * (A^2 / 32768) + 7 * A * 0.00001 ≤ C) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ C * N / Real.log N := by
  have hn : 0 < N := zero_lt_one.trans hN
  have hx : 0 < X := zero_lt_one.trans_le hX
  have hp : 0 < Real.log N := Real.log_pos hN
  have hcub : (32768 : ℝ) ≤ (Real.log N)^3 :=
    le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) hL 3)
  have hsmall : Real.log N ≤ 0.00001 * Real.sqrt N := by
    linarith only [mul_le_mul_of_nonneg_right hcub hp.le, sharper_log_fourth hN hL,
      Real.sqrt_nonneg N]
  have h1 : 1.045 * Real.sqrt (N * X) * (Real.log X + 4) * Real.log N ≤
      1.045 * A * B * N := by
    rw [Real.sqrt_mul hn.le]
    calc
      _ ≤ 1.045 * (Real.sqrt N * Real.sqrt X) * (B * Real.log N) * Real.log N :=
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hlog (by positivity)) hp.le
      _ = (1.045 * B * Real.sqrt N) * ((Real.log N)^2 * Real.sqrt X) := by ring
      _ ≤ (1.045 * B * Real.sqrt N) * (A * Real.sqrt N) :=
        mul_le_mul_of_nonneg_left hsize (by positivity)
      _ = 1.045 * A * B * N := by
        rw [show 1.045 * B * Real.sqrt N * (A * Real.sqrt N) =
            1.045 * A * B * (Real.sqrt N)^2 by ring, Real.sq_sqrt hn.le]
  have h2 : X * Real.log N ≤ (A^2 / 32768) * N := by
    have hsq := pow_le_pow_left₀ (by positivity) hsize 2
    rw [mul_pow, mul_pow, Real.sq_sqrt hx.le, Real.sq_sqrt hn.le] at hsq
    linarith only [hsq, mul_le_mul_of_nonneg_right hcub (mul_nonneg hx.le hp.le)]
  have h3 : (Real.log N)^2 * Real.sqrt X * Real.log N ≤ A * 0.00001 * N := by
    calc
      _ ≤ A * Real.sqrt N * (0.00001 * Real.sqrt N) :=
        mul_le_mul hsize hsmall hp.le (by positivity)
      _ = A * 0.00001 * N := by
        rw [show A * Real.sqrt N * (0.00001 * Real.sqrt N) =
            A * 0.00001 * (Real.sqrt N)^2 by ring, Real.sq_sqrt hn.le]
  apply (le_div_iff₀ hp).2
  linarith only [h1, h2, h3, mul_le_mul_of_nonneg_right hc hn.le]

private theorem minor_size_bound {N X A t σ : ℝ} (hN : 1 < N)
    (hs : (Real.log N)^4 ≤ σ * Real.sqrt N) (hσ : 0 ≤ σ)
    (hX : 1 ≤ X) (ht : X ≤ t * Real.sqrt N) (hA : 0 ≤ A) (ha : σ * t ≤ A^2) :
    (Real.log N)^2 * Real.sqrt X ≤ A * Real.sqrt N := by
  have hx : 0 < X := zero_lt_one.trans_le hX
  have hn : 0 < N := zero_lt_one.trans hN
  apply le_of_sq_le_sq _ (by positivity)
  rw [mul_pow, mul_pow, Real.sq_sqrt hx.le, Real.sq_sqrt hn.le]
  calc
    _ = (Real.log N)^4 * X := by ring
    _ ≤ σ * Real.sqrt N * (t * Real.sqrt N) :=
      mul_le_mul hs ht hx.le (by positivity)
    _ = σ * t * N := by
      rw [show σ * Real.sqrt N * (t * Real.sqrt N) =
          σ * t * (Real.sqrt N)^2 by ring, Real.sq_sqrt hn.le]
    _ ≤ A^2 * N := mul_le_mul_of_nonneg_right ha hn.le

private theorem minor_log_bound {N X : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N)
    (hX : 1 ≤ X) (h : X ≤ 3.55 * Real.sqrt N) :
    Real.log X + 4 ≤ 0.665 * Real.log N := by
  have hn : 0 < N := zero_lt_one.trans hN
  have hlg := Real.log_le_log (zero_lt_one.trans_le hX) h
  rw [Real.log_mul (by norm_num) (by positivity)] at hlg
  have htwo : Real.log ((3.55 : ℝ)^3) ≤ 4 := by
    apply (Real.log_le_iff_le_exp (by norm_num)).2
    rw [show (4 : ℝ) = (4 : ℕ) * (1 : ℝ) by norm_num, Real.exp_nat_mul]
    exact le_trans (by norm_num)
      (pow_le_pow_left₀ (by norm_num) (show (2.7 : ℝ) ≤ Real.exp 1 by
        linarith only [Real.exp_one_gt_d9]) 4)
  rw [Real.log_pow] at htwo
  norm_num at htwo
  have hsq := congrArg Real.log (Real.sq_sqrt hn.le)
  rw [Real.log_pow] at hsq
  norm_num at hsq
  linarith only [hL, hlg, hsq, htwo]

private theorem major_size_bound {N X A σ K : ℝ} (hN : 1 < N)
    (hL : K ≤ Real.log N) (hK : 0 < K) (hw : (Real.log N)^4 ≤ σ * Real.sqrt N)
    (h : X ≤ 6 * (Real.log N)^2) (hc : 2.45 * σ ≤ A * K) :
    (Real.log N)^2 * Real.sqrt X ≤ A * Real.sqrt N := by
  have hp := Real.log_pos hN
  have hs : Real.sqrt X ≤ 2.45 * Real.log N := by
    apply (Real.sqrt_le_left (by positivity)).2
    linarith only [h, sq_nonneg (Real.log N)]
  have h1 := mul_le_mul_of_nonneg_left hs (sq_nonneg (Real.log N))
  have h2 := mul_le_mul_of_nonneg_left hL (pow_nonneg hp.le 3)
  apply le_of_mul_le_mul_left _ hK
  linarith only [mul_le_mul_of_nonneg_left h1 hK.le, h2, hw,
    mul_le_mul_of_nonneg_right hc (Real.sqrt_nonneg N)]

private theorem major_log_bound {N X K : ℝ} (hN : 1 < N) (hX : 1 ≤ X)
    (hL : K ≤ Real.log N) (hK : 0 < K) (hK' : K ≤ 33)
    (h : X ≤ 6 * (Real.log N)^2) :
    Real.log X + 4 ≤ 13 / K * Real.log N := by
  have hp := Real.log_pos hN
  have hlg := Real.log_le_log (zero_lt_one.trans_le hX) h
  rw [show 6 * (Real.log N)^2 = (6 * K^2) * (Real.log N / K)^2 by field_simp,
    Real.log_mul (by positivity) (by positivity), Real.log_pow] at hlg
  have hnine : Real.log (6 * K^2) ≤ 9 := by
    apply (Real.log_le_iff_le_exp (by positivity)).2
    rw [show (9 : ℝ) = (9 : ℕ) * (1 : ℝ) by norm_num, Real.exp_nat_mul]
    have hq := pow_le_pow_left₀ hK.le hK' 2
    exact le_trans (by linarith only [hq])
      (pow_le_pow_left₀ (by norm_num) (show (2.7 : ℝ) ≤ Real.exp 1 by
        linarith only [Real.exp_one_gt_d9]) 9)
  norm_num at hlg
  rw [div_mul_eq_mul_div, mul_div_assoc]
  linarith only [hlg, hnine, (one_le_div hK).mpr hL,
    Real.log_le_sub_one_of_pos (show 0 < Real.log N / K by positivity)]

public theorem sharp_major_budget {N X : ℝ} (hN : 1 < N)
    (hL : 33 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 6 * (Real.log N)^2) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.0025 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.00603) (B := 13 / 33) hN (by linarith only [hL]) hX
    (by norm_num) (by norm_num)
  · exact major_size_bound hN hL (by norm_num) (sharp_log_fourth hN hL) h (by norm_num)
  · exact major_log_bound hN hX hL (by norm_num) (by norm_num) h
  · norm_num

public theorem sharp_minor_small_budget {N X : ℝ} (hN : 1 < N)
    (hL : 33 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 0.1 * Real.sqrt N) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.065 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.091) (B := 0.665) hN (by linarith only [hL]) hX
    (by norm_num) (by norm_num)
  · exact minor_size_bound hN (sharp_log_fourth hN hL) (by norm_num) hX h
      (by norm_num) (by norm_num)
  · exact minor_log_bound hN (by linarith only [hL]) hX (by linarith only [h, Real.sqrt_nonneg N])
  · norm_num

public theorem sharp_minor_large_budget {N X : ℝ} (hN : 1 < N)
    (hL : 33 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 3.55 * Real.sqrt N) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.38 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.537) (B := 0.665) hN (by linarith only [hL]) hX
    (by norm_num) (by norm_num)
  · exact minor_size_bound hN (sharp_log_fourth hN hL) (by norm_num) hX h
      (by norm_num) (by norm_num)
  · exact minor_log_bound hN (by linarith only [hL]) hX h
  · norm_num

public theorem sharper_major_budget {N X : ℝ} (hN : 1 < N)
    (hL : 32.5 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 6 * (Real.log N)^2) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.0031 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.00739) (B := 13 / 32.5) hN hL hX
    (by norm_num) (by norm_num)
  · exact major_size_bound hN hL (by norm_num) (sharper_log_fourth hN hL) h (by norm_num)
  · exact major_log_bound hN hX hL (by norm_num) (by norm_num) h
  · norm_num

public theorem sharper_minor_small_budget {N X : ℝ} (hN : 1 < N)
    (hL : 32.5 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 0.1 * Real.sqrt N) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.07 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.1) (B := 0.665) hN hL hX
    (by norm_num) (by norm_num)
  · exact minor_size_bound hN (sharper_log_fourth hN hL) (by norm_num) hX h
      (by norm_num) (by norm_num)
  · exact minor_log_bound hN hL hX (by linarith only [h, Real.sqrt_nonneg N])
  · norm_num

public theorem sharper_minor_large_budget {N X : ℝ} (hN : 1 < N)
    (hL : 32.5 ≤ Real.log N) (hX : 1 ≤ X) (h : X ≤ 3.55 * Real.sqrt N) :
    1.045 * Real.sqrt (N * X) * (Real.log X + 4) + 580 * X +
      7 * (Real.log N)^2 * Real.sqrt X ≤ 0.42 * N / Real.log N := by
  apply budget_of_scaled_bounds (A := 0.59) (B := 0.665) hN hL hX
    (by norm_num) (by norm_num)
  · exact minor_size_bound hN (sharper_log_fourth hN hL) (by norm_num) hX h
      (by norm_num) (by norm_num)
  · exact minor_log_bound hN hL hX h
  · norm_num

end GoldbachEnergy
