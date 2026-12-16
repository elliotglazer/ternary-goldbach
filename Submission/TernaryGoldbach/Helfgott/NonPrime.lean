-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Statement

set_option autoImplicit true

@[expose] public section

open Finset
open ArithmeticFunction (vonMangoldt_le_log)
open scoped ArithmeticFunction.vonMangoldt

namespace TernaryGoldbach.Helfgott

/-- The weighted triple convolution `∑_{n₁+n₂+n₃=N} f(n₁) g(n₂) h(n₃)`. -/
noncomputable def tri (f g h : ℕ → ℝ) (N : ℕ) : ℝ :=
  ∑ n₁ ∈ range (N + 1), ∑ n₂ ∈ range (N + 1), ∑ n₃ ∈ range (N + 1),
    if n₁ + n₂ + n₃ = N then f n₁ * g n₂ * h n₃ else 0

theorem tri_swap23 (f g h : ℕ → ℝ) (N : ℕ) : tri f g h N = tri f h g N := by
  unfold tri
  refine sum_congr rfl fun n₁ _ => ?_
  rw [sum_comm]
  refine sum_congr rfl fun n₂ _ => sum_congr rfl fun n₃ _ => ?_
  rw [show n₁ + n₃ + n₂ = n₁ + n₂ + n₃ by ring, mul_right_comm]

/-- `∑_{n₁+n₂+n₃=N} f g h ≤ (∑ f)(∑ g) · sup h` for nonnegative `f, g, h`. -/
theorem tri_le {f g h : ℕ → ℝ} (hf : ∀ n, 0 ≤ f n) (hg : ∀ n, 0 ≤ g n) (hh : ∀ n, 0 ≤ h n)
    {N : ℕ} {B : ℝ} (hB : ∀ n ≤ N, h n ≤ B) :
    tri f g h N ≤ (∑ n ∈ range (N + 1), f n) * (∑ n ∈ range (N + 1), g n) * B := by
  have hB0 : 0 ≤ B := (hh 0).trans (hB 0 (Nat.zero_le _))
  rw [sum_mul_sum, sum_mul]
  refine sum_le_sum fun n₁ _ => ?_
  rw [sum_mul]
  refine sum_le_sum fun n₂ _ => ?_
  rw [← sum_filter]
  calc ∑ n₃ ∈ (range (N + 1)).filter (fun n₃ => n₁ + n₂ + n₃ = N), f n₁ * g n₂ * h n₃
      ≤ ((range (N + 1)).filter (fun n₃ => n₁ + n₂ + n₃ = N)).card • (f n₁ * g n₂ * B) := by
        refine sum_le_card_nsmul _ _ _ fun n₃ hn₃ => ?_
        rw [mem_filter] at hn₃
        exact mul_le_mul_of_nonneg_left (hB n₃ (by omega)) (mul_nonneg (hf _) (hg _))
    _ ≤ 1 • (f n₁ * g n₂ * B) := by
        refine nsmul_le_nsmul_left (mul_nonneg (mul_nonneg (hf _) (hg _)) hB0) ?_
        refine card_le_one.2 fun a ha b hb => ?_
        rw [mem_filter] at ha hb
        omega
    _ = f n₁ * g n₂ * B := one_nsmul _

theorem vonMangoldt_le_log_of_le {n N : ℕ} (hN : 1 ≤ N) (hn : n ≤ N) : Λ n ≤ Real.log N := by
  rcases Nat.eq_zero_or_pos n with rfl | hn0
  · simp only [ArithmeticFunction.map_zero]
    exact Real.log_nonneg (by exact_mod_cast hN)
  · exact vonMangoldt_le_log.trans
      (Real.log_le_log (by exact_mod_cast hn0) (by exact_mod_cast hn))

end TernaryGoldbach.Helfgott
