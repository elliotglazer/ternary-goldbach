-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Mathlib

set_option autoImplicit true

/-!
# Elementary bounds at the lower analytic cutoff
-/

public section


open Real

namespace GoldbachEnergy

/-- Squaring the endpoint removes the half logarithm without rounding it down. -/
theorem log_132e12 {N : ℝ} (hn : 132000000000000 ≤ N) : 32.5 ≤ Real.log N := by
  have hn0 : 0 < N := lt_of_lt_of_le (by norm_num) hn
  have h : 65 ≤ Real.log (N ^ 2) := by
    apply (Real.le_log_iff_exp_le (sq_pos_of_pos hn0)).mpr
    calc
      Real.exp 65 = Real.exp 1 ^ 65 := by rw [← Real.exp_nat_mul]; norm_num
      _ ≤ (2.719 : ℝ) ^ 65 :=
        pow_le_pow_left₀ (Real.exp_pos 1).le (by linarith only [Real.exp_one_lt_d9]) _
      _ ≤ 132000000000000 ^ 2 := by norm_num
      _ ≤ N ^ 2 := pow_le_pow_left₀ (by norm_num) hn 2
  rw [Real.log_pow] at h
  norm_num at h
  linarith only [h]

/-- The slightly larger endpoint is usable with estimates starting at log N = 33. -/
theorem log_220e12 {N : ℝ} (hn : 220000000000000 ≤ N) : 33 ≤ Real.log N := by
  have hn0 : 0 < N := lt_of_lt_of_le (by norm_num) hn
  apply (Real.le_log_iff_exp_le hn0).mpr
  calc
    Real.exp 33 = Real.exp 1 ^ 33 := by rw [← Real.exp_nat_mul]; norm_num
    _ ≤ (2.719 : ℝ) ^ 33 :=
      pow_le_pow_left₀ (Real.exp_pos 1).le (by linarith only [Real.exp_one_lt_d9]) _
    _ ≤ 220000000000000 := by norm_num
    _ ≤ N := hn

/-- This cutoff includes every term required for the truncated Ramanujan lower bound. -/
theorem four_hundred_below_sharp_cutoff {N : ℝ} (hn : 132000000000000 ≤ N) :
    400 ≤ 1.1 * (Real.log N)^2 := by
  have h := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 32.5) (log_132e12 hn) 2
  linarith only [h]

/-- At log N = 32.5 the degree-nine exponential term is insufficient.
The degree-ten term already separates the two largest possible windows. -/
theorem sharp_separation_budget_aux {N : ℝ} (hn : 132000000000000 ≤ N) :
    4 * Real.log N * (1.1 * (Real.log N)^2)^2 < N := by
  have h0 : 0 < N := lt_of_lt_of_le (by norm_num) hn
  have hl := log_132e12 hn
  have hL : 0 < Real.log N := lt_of_lt_of_le (by norm_num) hl
  have h := Real.pow_div_factorial_le_exp (Real.log N) hL.le 10
  rw [Real.exp_log h0, show ((10 : ℕ).factorial : ℝ) = 3628800 by norm_num [Nat.factorial]] at h
  have h₅ := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 32.5) hl 5
  have ht : 4.84 * 3628800 < (Real.log N)^5 := by linarith only [h₅]
  have hm := mul_lt_mul_of_pos_right ht (pow_pos hL 5)
  linarith only [hm,h]

end GoldbachEnergy
