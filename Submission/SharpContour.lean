-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.UniformComplex
public import Submission.SharpScalar
public import Submission.SharpCharacter

set_option autoImplicit true

@[expose] public section

/-!
# Character error at the shifted radius

We retain the left-contour and origin estimates while changing the
twisted Gamma sum. The resulting character bound is uniform over
all divisors of the denominator.
-/

open Real TernaryGoldbach.Explicit
noncomputable section
namespace GoldbachEnergy.WaveSharp

theorem contour_estimate {N q D r g : ℝ}
    (hn : 1 ≤ N) (hl : 31 ≤ Real.log N) (hq : 1 ≤ q)
    (hr : 1 ≤ r) (hg : 1/r ≤ g)
    (hx : q * r ≤ 3.55 * Real.sqrt N)
    (hD : D ≤ 8 + 10*Real.log q) :
    (2/Real.log 2+4.8)*(2*(D+37)+2.6)*Real.sqrt (2*π)*
      (Real.sqrt r+Real.sqrt N)*N^(-(1/2):ℝ)*(2/g) / (2*π) ≤ 580 * Real.sqrt q * r := by
  have hr0 : 0 < r := by linarith
  have hp : 0 < 1 / r := one_div_pos.mpr (by linarith)
  have hg0 : 0 < g := hp.trans_le hg
  have hgap : 2/g ≤ 2 * r := by
    have h := one_div_le_one_div_of_le hp hg
    rw [one_div_one_div] at h
    simpa only [mul_one_div] using mul_le_mul_of_nonneg_left h (by norm_num : (0:ℝ) ≤ 2)
  have hs : Real.sqrt (2*π) ≤ 2.51 :=
    (Real.sqrt_le_left (by norm_num)).mpr (by linarith only [Real.pi_lt_d6])
  have hleft : (2/Real.log 2+4.8)*(2*(D+37)+2.6) ≤ 714 * Real.sqrt q := UniformScalar.left_coeff_bound hq hD
  have hs' := mul_le_mul hleft hs (Real.sqrt_nonneg _) (by positivity)
  have hN : 0 < N := by linarith
  have hf := mul_le_mul hs' (sqrt_ratio hn hl hq hr hx)
    (show 0 ≤ (Real.sqrt r + Real.sqrt N)*N^(-(1/2):ℝ) by positivity)
    (by positivity)
  have hv := mul_le_mul hf hgap (by positivity) (by positivity)
  have hw : 0 ≤ Real.sqrt q * r := by positivity
  have hpi := mul_le_mul_of_nonneg_right Real.pi_gt_d6.le hw
  rw [div_le_iff₀ (by positivity)]
  linarith only [hv,hpi,hw]

theorem principal_residue_component {N d q r : ℝ}
    (hn : 1 ≤ N) (hd : 1 ≤ d) (hdq : d ≤ q) (hr : 1 ≤ r) :
    Real.sqrt N * (1.045 * Real.sqrt r * (Real.log (d*r)+4)) ≤
      1.045 * Real.sqrt (N*r) * (Real.log (q*r)+4) := by
  have hr0 : 0 < r := by linarith
  have hd0 : 0 < d := by linarith
  have h := Real.log_le_log (mul_pos hd0 hr0) (mul_le_mul_of_nonneg_right hdq hr0.le)
  rw [Real.sqrt_mul (by linarith : 0 ≤ N)]
  linarith only [mul_le_mul_of_nonneg_left h (mul_nonneg (Real.sqrt_nonneg N) (Real.sqrt_nonneg r))]


theorem raw_char_allowance {N : ℝ} (hn : 1 ≤ N) (hl : 31 ≤ Real.log N)
    {q d : ℝ} (hd : 1 ≤ d) (hdq : d ≤ q) {D B : ℝ}
    (hD : D ≤ 8 + 10*Real.log q) (hB : B ≤ 11*Real.log (88*q))
    {z : ℂ} (hr : 1 ≤ ‖z‖) (hg : 1/‖z‖ ≤ π/2 - |z.arg|)
    (hx : q * ‖z‖ ≤ 3.55 * Real.sqrt N) :
    B/Real.log (10/2)*‖Complex.log (N:ℂ)-Complex.log z‖ +
      (Real.sqrt N * (1.045 * Real.sqrt ‖z‖ * (Real.log (d*‖z‖)+4)) +
        1.254 * (Real.log d + 4)) +
      (2/Real.log 2+4.8)*(2*(D+37)+2.6)*Real.sqrt (2*π)*
        (Real.sqrt ‖z‖+Real.sqrt N)*N^(-(1/2):ℝ)*(2/(π/2 - |z.arg|)) / (2*π) + 7 ≤
      sharpAllowance N q ‖z‖ := by
  have hq := hd.trans hdq
  have hlog := log_q_bound hn hl hq hr hx
  have hlogr := log_q_bound hn hl hr hq ((mul_comm ‖z‖ q).le.trans hx)
  have hbp := hB.trans (log_height_bound hl hq hlog)
  have hlogd := Real.log_le_log (by linarith : (0:ℝ) < d) hdq
  have ha : |z.arg| < π/2 :=
    sub_pos.mp ((one_div_pos.mpr (by linarith : 0 < ‖z‖)).trans_le hg)
  have hsmall := small_terms hl hbp (norm_nonneg _)
    (UniformScalar.log_difference hn hr ha (by linarith only [hlogr,hl])) hlog hlogd
  have hcont := contour_estimate hn hl hq hr hg hx hD
  have hmain := principal_residue_component hn hd hdq hr
  unfold sharpAllowance
  linarith only [hsmall,hcont,hmain]

/-- The height and conductor enter the Jensen majorant mainly through their product. -/
private theorem conductor_height_product {q d : ℕ} [NeZero d] (hd : d≤q) {Y : ℝ} :
    BP d Y/0.355 ≤ (4*(q:ℝ)*(|Y|+22))^11 := by
  have h1 : (0:ℝ)<d := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne d)
  have hq : (d:ℝ)≤q := by exact_mod_cast hd
  have hd1 : (1:ℝ)≤d := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne d)
  have hq1 := hd1.trans hq
  have ha := abs_nonneg Y
  unfold BP
  rw [show (10:ℝ)=(10:ℕ) by norm_num,Real.rpow_natCast,div_le_iff₀ (by norm_num)]
  calc 1400*(d:ℝ)^9*(d+1)*(|Y|+22)*(1.25*(|Y|+11))^10
      ≤ 1400*(q:ℝ)^9*(2*q)*(|Y|+22)*(1.25*(|Y|+22))^10 := by gcongr <;> linarith
    _ = (1400*2*(1.25:ℝ)^10)*(q:ℝ)^10*(|Y|+22)^11 := by ring
    _ ≤ ((4:ℝ)^11*0.355)*(q:ℝ)^11*(|Y|+22)^11 := by
      apply mul_le_mul_of_nonneg_right _ (by positivity)
      apply mul_le_mul (by norm_num) (pow_le_pow_right₀ hq1 (by decide : 10 ≤ 11)) (by positivity) (by norm_num)
    _ = _ := by ring

private theorem product_log_BP {q d : ℕ} [NeZero d] (hd : d≤q) {N Y : ℝ}
    (hw : 4*(q:ℝ)*(|Y|+22)≤N) :
    Real.log (BP d Y/0.355) ≤ 11*Real.log N := by
  have hd0 : (0:ℝ)<d := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne d)
  have h := (conductor_height_product (Y:=Y) hd).trans
    (pow_le_pow_left₀ (by positivity) hw 11)
  simpa only [Real.log_pow,Nat.cast_ofNat] using Real.log_le_log (by unfold BP; positivity) h

theorem char_allowance {N : ℝ} (hn : 1 ≤ N) (hl : 31 ≤ Real.log N)
    {q d : ℕ} [NeZero d] (hdq : d ≤ q)
    {D δ : ℝ} (hD : D ≤ 8 + 10*Real.log q)
    (hx : (q:ℝ) * ‖twistRate δ‖ ≤ 3.55 * Real.sqrt N) :
    characterBound d D N δ ≤ sharpAllowance N q ‖twistRate δ‖ := by
  have hd : (1:ℝ) ≤ d := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne d)
  have hdq' : (d:ℝ) ≤ q := by exact_mod_cast hdq
  have hbp : Real.log (BP d 0/0.355) ≤ 11*Real.log (88*(q:ℝ)) :=
    product_log_BP hdq (by rw [abs_zero]; linarith)
  exact raw_char_allowance hn hl hd hdq' hD hbp
    (PoissonWave.one_le_rate δ) (PoissonWave.inverse_norm_le_gap δ) hx

end GoldbachEnergy.WaveSharp
