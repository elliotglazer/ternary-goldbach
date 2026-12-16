-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib

set_option autoImplicit true

@[expose] public section

open Real
noncomputable section
namespace GoldbachEnergy

namespace UniformScalar

theorem log_two_lower : 0.69 ≤ Real.log 2 := by
  linarith only [Real.log_two_gt_d9]

theorem log_five_lower : 1.6 ≤ Real.log (10/2) := by
  rw [show (10:ℝ)/2 = 5 by norm_num]
  linarith only [Real.log_five_gt_d9]

theorem log_conductor_bound {d q : ℝ} (hd : 1 ≤ d) (hdq : d ≤ q) :
    Real.log (512*d^9*(d+1)/0.355) ≤ 8 + 10*Real.log q := by
  have hd0 : 0<d := by linarith
  have hq0 : 0<q := by linarith
  have h8 : 1024 / (0.355:ℝ) ≤ Real.exp 8 := by
    rw [show (8:ℝ) = (8:ℕ) * (1:ℝ) by norm_num, Real.exp_nat_mul]
    exact (by norm_num : 1024 / (0.355:ℝ) ≤ 2.71^8).trans
      (pow_le_pow_left₀ (by norm_num) (by linarith only [Real.exp_one_gt_d9]) 8)
  have h : 512*d^9*(d+1)/0.355 ≤ (1024/0.355)*q^10 := by
    calc _ ≤ 512*q^9*(2*q)/0.355 := by gcongr; linarith
         _ = _ := by ring
  have hh := Real.log_le_log (by positivity) h
  rw [Real.log_mul (by norm_num) (by positivity),Real.log_pow] at hh
  rw [show ((10:ℕ):ℝ) = 10 by norm_num] at hh
  exact hh.trans (add_le_add_left ((Real.log_le_iff_le_exp (by norm_num)).mpr h8) _)

theorem left_coeff_bound {q D : ℝ} (hq : 1 ≤ q) (hD : D ≤ 8 + 10*Real.log q) :
    (2/Real.log 2+4.8)*(2*(D+37)+2.6) ≤ 714 * Real.sqrt q := by
  have hsq : 1 ≤ Real.sqrt q := by simpa using Real.sqrt_le_sqrt hq
  have hl : Real.log q ≤ 2*(Real.sqrt q - 1) := by
    have h := Real.log_le_sub_one_of_pos (show 0 < Real.sqrt q by linarith)
    rw [Real.log_sqrt (by linarith : 0 ≤ q)] at h
    linarith only [h]
  have h2 : 2/Real.log 2 ≤ 2.9 := by
    rw [div_le_iff₀ (by linarith only [log_two_lower])]
    linarith only [log_two_lower]
  have h3 : 2*(D+37)+2.6 ≤ 92.6*Real.sqrt q := by linarith only [hD,hl,hsq]
  have h4 := mul_le_mul_of_nonneg_left h3 (by positivity : 0 ≤ 2/Real.log 2+4.8)
  have h5 := mul_le_mul_of_nonneg_right h2 (by positivity : 0 ≤ Real.sqrt q)
  linarith only [h4,h5,hsq]

end UniformScalar
end GoldbachEnergy
