-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.UniformScalar
public import Submission.SharpWaveAt

set_option autoImplicit true

@[expose] public section

/-!
# Scalar bounds at the lower cutoff

At half the target scale the natural logarithm can drop below 32. We
record the estimates also for `log N ≥ 31`. For the height term we use
`log 88 ≤ log (2^7)`, and `sqrt N ≥ exp 15` suffices for the left contour.
-/

open Real
noncomputable section
namespace GoldbachEnergy.WaveSharp

/-- A common bound for all primitive conductors dividing one denominator. -/
def sharpAllowance (N q r : ℝ) : ℝ :=
  1.045 * Real.sqrt (N*r) * (Real.log (q*r)+4) +
    580*Real.sqrt q*r + 5.25*(Real.log N)^2

theorem log_q_bound {N q r : ℝ}
    (hn : 1 ≤ N) (hl : 31 ≤ Real.log N) (hq : 1 ≤ q) (hr : 1 ≤ r)
    (hx : q*r ≤ 3.55 * Real.sqrt N) :
    Real.log q ≤ 0.55 * Real.log N := by
  have hp : 0 < q := by linarith
  have hN : 0 < N := by linarith
  have hq' : q ≤ 4 * Real.sqrt N :=
    (le_mul_of_one_le_right hp.le hr).trans
      (hx.trans (mul_le_mul_of_nonneg_right (by norm_num) (Real.sqrt_nonneg _)))
  have h := Real.log_le_log hp hq'
  rw [Real.log_mul (by norm_num) (Real.sqrt_pos.mpr hN).ne',
    Real.log_sqrt hN.le, show (4:ℝ) = 2^2 by norm_num, Real.log_pow] at h
  norm_num at h
  linarith only [Real.log_two_lt_d9, h, hl]

theorem log_height_bound {N q : ℝ}
    (hl : 31 ≤ Real.log N) (hq : 1 ≤ q)
    (hlog : Real.log q ≤ 0.55 * Real.log N) :
    11*Real.log (88*q) ≤ 7.8*Real.log N := by
  have h88 : Real.log 88 ≤ 4.9 := by
    have h := Real.log_le_log (by norm_num : (0:ℝ) < 88) (by norm_num : (88:ℝ) ≤ 2^7)
    rw [Real.log_pow] at h
    norm_num at h
    linarith only [Real.log_two_lt_d9,h]
  rw [Real.log_mul (by norm_num) (by linarith)]
  linarith only [hl,hlog,h88]

theorem sqrt_ratio {N q r : ℝ}
    (hn : 1 ≤ N) (hl : 31 ≤ Real.log N) (hq : 1 ≤ q) (hr : 1 ≤ r)
    (hx : q*r ≤ 3.55 * Real.sqrt N) :
    (Real.sqrt r + Real.sqrt N)*N^(-(1/2):ℝ) ≤ 1.01 := by
  have hN : 0<N := by linarith
  have hs : 35500 ≤ Real.sqrt N := by
    have h := Real.exp_le_exp.mpr (by linarith only [hl] : (15:ℝ) ≤ Real.log N/2)
    rw [← Real.log_sqrt hN.le, Real.exp_log (Real.sqrt_pos.mpr hN),
      show (15:ℝ) = (15:ℕ) * (1:ℝ) by norm_num, Real.exp_nat_mul] at h
    exact (by norm_num : (35500:ℝ) ≤ 2.1^15).trans
      ((pow_le_pow_left₀ (by norm_num) (by linarith only [Real.exp_one_gt_d9]) 15).trans h)
  have hr' := (le_mul_of_one_le_left (by linarith : 0 ≤ r) hq).trans hx
  have hsmall : Real.sqrt r ≤ 0.01 * Real.sqrt N := by
    rw [Real.sqrt_le_left (by positivity)]
    nlinarith only [hr', mul_le_mul_of_nonneg_right hs (Real.sqrt_nonneg N)]
  rw [Real.rpow_neg hN.le, ← Real.sqrt_eq_rpow, ← div_eq_mul_inv,
    div_le_iff₀ (Real.sqrt_pos.mpr hN)]
  linarith only [hsmall]

theorem small_terms {L q B H d : ℝ} (hl : 31 ≤ L)
    (hB : B ≤ 7.8*L) (hH0 : 0 ≤ H) (hH : H ≤ L+2)
    (hlog : Real.log q ≤ 0.55*L) (hd : d ≤ Real.log q) :
    B / Real.log (10/2) * H + 1.254*(d+4) + 7 ≤ 5.25*L^2 := by
  have hL : 0 ≤ L := by linarith
  have h1 : B / Real.log (10/2) ≤ 4.875*L := by
    rw [div_le_iff₀ (by linarith only [UniformScalar.log_five_lower])]
    linarith only [hB, mul_le_mul_of_nonneg_right UniformScalar.log_five_lower hL]
  have h2 := mul_le_mul h1 hH hH0 (by positivity)
  nlinarith only [h2,hlog,hd,mul_le_mul_of_nonneg_right hl hL,hl]

theorem bad_prime_bound {L q : ℝ} (hl : 31 ≤ L)
    (hlog : Real.log q ≤ 0.55*L) :
    Real.log q / Real.log 2 * (1+L) ≤ 0.87*L^2 := by
  have hL : 0 ≤ L := by linarith
  have h1 : Real.log q / Real.log 2 ≤ 0.8 * L := by
    rw [div_le_iff₀ (by linarith only [UniformScalar.log_two_lower])]
    linarith only [hL,hlog,mul_le_mul_of_nonneg_right UniformScalar.log_two_lower hL]
  nlinarith only [mul_le_mul_of_nonneg_right h1 (by linarith : 0 ≤ 1+L),
    mul_le_mul_of_nonneg_right hl hL,hL]

theorem collect {N q r : ℝ}
    (hn : 1 ≤ N) (hl : 31 ≤ Real.log N) (hq : 1 ≤ q) (hr : 1 ≤ r)
    (hx : q*r ≤ 3.55 * Real.sqrt N) :
    let D := Real.log q / Real.log 2 * (1+Real.log N)
    D + Real.sqrt q*(sharpAllowance N q r + D) ≤ sharpError N (q*r) := by
  have hD := bad_prime_bound hl (log_q_bound hn hl hq hr hx)
  have hq0 : 0 ≤ q := by linarith
  have hq1 : 1 ≤ Real.sqrt q := by simpa using Real.sqrt_le_sqrt hq
  have hqr := Real.sqrt_le_sqrt (le_mul_of_one_le_right hq0 hr)
  have h1 := mul_le_mul_of_nonneg_right hq1 (sq_nonneg (Real.log N))
  have h2 := mul_le_mul_of_nonneg_right hqr (sq_nonneg (Real.log N))
  have h3 := mul_le_mul_of_nonneg_left hD (Real.sqrt_nonneg q)
  have h4 : Real.sqrt (N*(q*r)) = Real.sqrt q * Real.sqrt (N*r) := by
    rw [← Real.sqrt_mul hq0]; ring_nf
  have h5 := congrArg (fun x : ℝ => x*r) (Real.sq_sqrt hq0)
  dsimp only [sharpAllowance,sharpError]
  rw [h4]
  linarith only [hD,h1,h2,h3,h5,sq_nonneg (Real.log N)]

end GoldbachEnergy.WaveSharp
