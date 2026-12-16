-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.PrincipalMajor
public import Submission.Ramanujan

set_option autoImplicit true

/-!
# Uniform error in the truncated principal model
-/

public section


open Real MeasureTheory Set Filter Finset ArithmeticFunction TernaryGoldbach
open scoped ArithmeticFunction.Moebius

noncomputable section
namespace GoldbachEnergy

/-- Summing over the φ(q) reduced centres at each denominator costs at most
0.00112 N² for replacing all the central principal integrals by full-line integrals. -/
theorem sum_principal_tails_of_one_lt {N : ℝ} (hn : 1 < N) :
    (∑ q ∈ Icc 1 ⌊modulusCutoff N⌋₊, (q.totient:ℝ) *
      ((∫ t in Ioi (radius N q), ‖principalWave N q t‖^3) +
       (∫ t in Ioi (radius N q), ‖principalWave N q (-t)‖^3))) ≤ 0.00112*N^2 := by
  have hl := Real.log_pos hn
  have hQ : (⌊modulusCutoff N⌋₊:ℝ) ≤ 1.1*(Real.log N)^2 :=
    Nat.floor_le (by unfold modulusCutoff; positivity)
  calc _ ≤ ∑ _q ∈ Icc 1 ⌊modulusCutoff N⌋₊, N^2/(32*π^3*(Real.log N)^2) := by
         apply sum_le_sum
         intro q hq
         have hp : 0<q := (Finset.mem_Icc.mp hq).1
         have hφ : (0:ℝ)<q.totient := by exact_mod_cast Nat.totient_pos.mpr hp
         apply (mul_le_mul_of_nonneg_left (principal_two_tails hn hp) hφ.le).trans_eq
         field_simp
       _ ≤ _ := by
         simp only [sum_const, Nat.card_Icc, Nat.add_sub_cancel, nsmul_eq_mul]
         rw [mul_div_assoc', div_le_iff₀ (by positivity)]
         have hp := pow_le_pow_left₀ (by norm_num : (0:ℝ)≤3.14) (by linarith [Real.pi_gt_d6] : 3.14 ≤ π) 3
         have hc : 1.1 ≤ 0.00112*32*π^3 := by linarith
         calc _ ≤ (1.1*(Real.log N)^2)*N^2 := mul_le_mul_of_nonneg_right hQ (sq_nonneg _)
              _ ≤ _ := by nlinarith only [mul_le_mul_of_nonneg_right hc (mul_nonneg (sq_nonneg (Real.log N)) (sq_nonneg N))]

/-- The integral of the principal model over its finite windows has an absolute
error at most 0.00112 N² from the exact truncated singular main term. -/
theorem restrictedModel_error_of_one_lt {N : ℕ} (hN : 1 < N) :
    ‖restrictedModel N - (∑ q ∈ Icc 1 ⌊modulusCutoff N⌋₊,
      GoldbachSingular.fourierCoefficient N q) * (((N:ℝ)^2/(2*Real.exp 1):ℝ):ℂ)‖ ≤
      0.00112*(N:ℝ)^2 := by
  have hn : 1<(N:ℝ) := by exact_mod_cast hN
  have hM (q : ℕ) : GoldbachSingular.fourierCoefficient N q * (((N:ℝ)^2/(2*Real.exp 1):ℝ):ℂ) =
      centrePhase N q * ∫ u, localCube N q u := by
    rw [localCube_full (show 0<(N:ℝ) by linarith)]
    change (ratAmplitude q * centrePhase N q) * _ = _
    ring
  unfold restrictedModel
  rw [sum_mul]
  simp_rw [hM]
  rw [← sum_sub_distrib]
  simp_rw [← mul_sub]
  apply (norm_sum_le _ _).trans
  apply le_trans _ (sum_principal_tails_of_one_lt hn)
  apply sum_le_sum
  intro q hq
  rw [norm_mul]
  exact mul_le_mul (norm_centrePhase N q) (localCube_window_error hn q (Finset.mem_Icc.mp hq).1)
    (norm_nonneg _) (by positivity)

end GoldbachEnergy
