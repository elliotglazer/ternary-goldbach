-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.ZeroSums

set_option autoImplicit true

@[expose] public section

open Complex MeasureTheory Set Filter
open scoped Real

namespace TernaryGoldbach.Explicit

theorem BP_neg (N : ℕ) (c : ℝ) : BP N (-c) = BP N c := by unfold BP; rw [abs_neg]

theorem BP_pos (N : ℕ) [NeZero N] (c : ℝ) : 0 < BP N c := by linarith [one_le_BP (N := N) c]

theorem BP_mono (N : ℕ) [NeZero N] {c c' : ℝ} (h : |c| ≤ |c'|) : BP N c ≤ BP N c' := by
  unfold BP
  have hN : (0:ℝ) ≤ 1400 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) := by positivity
  have h1 : (1.25 * (|c| + 11)) ^ (10 : ℝ) ≤ (1.25 * (|c'| + 11)) ^ (10 : ℝ) :=
    Real.rpow_le_rpow (by positivity) (by linarith) (by norm_num)
  exact mul_le_mul (mul_le_mul_of_nonneg_left (by linarith) hN) h1 (by positivity) (by positivity)

theorem log_BP_mono (N : ℕ) [NeZero N] {c c' : ℝ} (h : |c| ≤ |c'|) :
    Real.log (BP N c / 0.355) ≤ Real.log (BP N c' / 0.355) :=
  Real.log_le_log (div_pos (BP_pos N c) (by norm_num))
    (div_le_div_of_nonneg_right (BP_mono N h) (by norm_num))

theorem log_BP_pos (N : ℕ) [NeZero N] (c : ℝ) : 0 < Real.log (BP N c / 0.355) := by
  apply Real.log_pos; rw [lt_div_iff₀ (by norm_num)]; linarith [one_le_BP (N := N) c]

/-- `log B'_{T₀+m} ≤ log B'_{T₀} + 11m/T₀`. -/
theorem log_BP_growth (N : ℕ) [NeZero N] {T0 m : ℝ} (hT0 : 0 < T0) (hm : 0 ≤ m) :
    Real.log (BP N (T0 + m) / 0.355) ≤ Real.log (BP N T0 / 0.355) + 11 * m / T0 := by
  have hA : (0:ℝ) < 1400 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) := by
    have : (1:ℝ) ≤ N := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)
    positivity
  have e : ∀ c : ℝ, 0 ≤ c → Real.log (BP N c / 0.355) = Real.log (1400 * (N : ℝ) ^ 9 * ((N : ℝ) + 1)) +
      Real.log (c + 22) + 10 * Real.log (1.25 * (c + 11)) - Real.log 0.355 := by
    intro c hc
    unfold BP
    rw [abs_of_nonneg hc, Real.log_div (by positivity) (by norm_num), Real.log_mul (by positivity)
      (by positivity), Real.log_mul (by positivity) (by positivity), Real.log_rpow (by positivity)]
  rw [e _ (by linarith), e _ hT0.le]
  have h1 : Real.log (T0 + m + 22) - Real.log (T0 + 22) ≤ m / T0 := by
    rw [← Real.log_div (by linarith) (by linarith)]
    refine (Real.log_le_sub_one_of_pos (by positivity)).trans ?_
    rw [div_sub_one (by linarith), div_le_div_iff₀ (by linarith) hT0]; nlinarith
  have h2 : Real.log (1.25 * (T0 + m + 11)) - Real.log (1.25 * (T0 + 11)) ≤ m / T0 := by
    rw [← Real.log_div (by positivity) (by positivity)]
    refine (Real.log_le_sub_one_of_pos (by positivity)).trans ?_
    rw [div_sub_one (by positivity), div_le_div_iff₀ (by positivity) hT0]; nlinarith
  have : 11 * m / T0 = m / T0 + 10 * (m / T0) := by ring
  linarith

theorem log_ratio_pos {r : ℝ} (hr : 0 < r) (hr10 : r < 10) : 0 < Real.log (10 / r) :=
  Real.log_pos (by rw [lt_div_iff₀ hr]; linarith)

end TernaryGoldbach.Explicit
