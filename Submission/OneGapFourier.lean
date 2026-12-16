-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license. See the file LICENSE.
-/
module

public import Submission.GapGaussian
public import Submission.PoissonEstimate

public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
public import Mathlib.Analysis.Complex.ExponentialBounds
public import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit true

/-!
# A tighter Fourier majorant for one binary shard

Write y = |t|/r. At small y use the interval width, on the middle portion
retain the sinc cancellation from its two endpoints. At large y a tangent
line to the Gaussian reciprocal gives a cubic with a simple certificate.
-/

@[expose] public section

section
open Real

namespace SmallGoldbach.OneGap

theorem exp_tiny {v : ℝ} (hv : 31000 ≤ v) :
    exp ((2.1/v)^2/8) ≤ 1.001 := by
  have hv0 : 0 < v := by linarith only [hv]
  have ha : 2.1/v ≤ 0.001 := (div_le_iff₀ hv0).2 (by linarith only [hv])
  have hs : (2.1/v)^2/8 ≤ 0.0001 := by
    linarith only [pow_le_pow_left₀ (by positivity) ha 2]
  set u := (2.1/v)^2/8
  have h := Real.add_one_le_exp (-u)
  rw [Real.exp_neg, ← one_div, le_div_iff₀ (Real.exp_pos _)] at h
  linarith only [h, mul_le_mul_of_nonneg_right hs (Real.exp_pos u).le]

private theorem cosine_quadratic {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 0.7) :
    cos u ≤ 1 - 0.47 * u^2 := by
  have he := (abs_le.mp (Real.cos_bound (x := u) (by rw [abs_of_nonneg hu]; linarith))).2
  rw [abs_of_nonneg hu] at he
  have h2 := pow_le_pow_left₀ hu hu' 2
  linarith only [he, mul_le_mul_of_nonneg_right h2 (sq_nonneg u), sq_nonneg u]

private theorem sine_cubic {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 0.7) :
    sin u ≤ u * (1 - 0.16 * u^2) := by
  have he := (abs_le.mp (Real.sin_bound (x := u) (by rw [abs_of_nonneg hu]; linarith))).2
  rw [abs_of_nonneg hu] at he
  have h2 := pow_le_pow_left₀ hu hu' 2
  have h3 : 0 ≤ u^3 := by positivity
  linarith only [he, mul_le_mul_of_nonneg_right h2 h3, h3]

theorem sinc_majorant {y : ℝ} (hy : 0 ≤ y) (hy' : y ≤ 0.65) :
    |sin (2.13*y)| ≤ (2.13*y)*(1 - 0.59*(1.065*y)^2) := by
  let u := 1.065*y
  have hu : 0 ≤ u := by unfold u; positivity
  have hu' : u ≤ 0.7 := by unfold u; linarith only [hy']
  have hc : 0 ≤ cos u :=
    Real.cos_nonneg_of_mem_Icc ⟨by linarith [Real.pi_gt_three], by linarith [Real.pi_gt_three]⟩
  have hs : 0 ≤ sin u :=
    Real.sin_nonneg_of_nonneg_of_le_pi hu (by linarith [Real.pi_gt_three])
  have hp := mul_le_mul (sine_cubic hu hu') (cosine_quadratic hu hu') hc
    (hs.trans (sine_cubic hu hu'))
  rw [show 2.13*y = 2*u by unfold u; ring, Real.sin_two_mul, abs_of_nonneg (by positivity)]
  change 2 * sin u * cos u ≤ 2 * u * (1 - 0.59*u^2)
  have h2 := pow_le_pow_left₀ hu hu' 2
  have h3 : 0 ≤ u^3 := by positivity
  linarith only [hp, mul_le_mul_of_nonneg_right h2 h3, h3]

theorem center_scale (y : ℝ) :
    (2.13 * (1.0012 - 0.59*(1.065*y)^2)) * (1+y^2) ≤
      2.2 * exp ((0.315*y)^2/2) := by
  linarith only [Real.add_one_le_exp ((0.315*y)^2/2),
    sq_nonneg (y^2-0.21), sq_nonneg y]

private theorem exp_tangent {x : ℝ} (hx : 0 ≤ x) : 1.48 * (0.6+x) ≤ exp x := by
  have he : 1.48 ≤ exp 0.4 := by
    rw [show (0.4:ℝ) = (16:ℕ) * (0.025:ℝ) by norm_num, Real.exp_nat_mul]
    refine le_trans ?_ (pow_le_pow_left₀ (by positivity) (Real.add_one_le_exp 0.025) 16)
    norm_num
  have ha : 0.6 + x ≤ exp (x - 0.4) := by linarith only [Real.add_one_le_exp (x-0.4)]
  have hp := mul_le_mul he ha (by positivity) (Real.exp_pos _).le
  rw [← Real.exp_add, show 0.4 + (x-0.4) = x by ring] at hp
  exact hp

theorem outer_scale {y : ℝ} (hy : 0.65 ≤ y) :
    (1 + y^2) ≤ 2.2 * exp ((0.315*y)^2/2) * y := by
  rcases le_total y 1 with h | h
  · have hg : 1 ≤ exp ((0.315*y)^2/2) := Real.one_le_exp_iff.mpr (by positivity)
    linarith only [hy, h, mul_le_mul_of_nonneg_right hg (by linarith only [hy] : 0 ≤ y),
      mul_nonneg (sub_nonneg.mpr hy) (sub_nonneg.mpr h)]
  · have ht := exp_tangent (x := (0.315*y)^2/2) (by positivity)
    linarith only [h, sq_nonneg y, mul_nonneg (sub_nonneg.mpr h) (sq_nonneg (y-2.6)),
      mul_le_mul_of_nonneg_right ht (by linarith only [h] : 0 ≤ y)]

end SmallGoldbach.OneGap
end

/-!
# A sharper Mellin estimate from cancellation inside the interval

The exact endpoint difference saves a factor of sinc at the intermediate
frequencies. The real part 1/2 costs at most half the log width in that
difference. The other two frequency ranges use only the elementary estimate.
-/

section

open scoped Interval
open MeasureTheory Complex GoldbachEnergy TernaryGoldbach.Explicit

namespace SmallGoldbach.OneGap

private theorem shifted_norm {w : ℝ} (hw : 0 < w) {s : ℂ} (hs : s.re = 1/2) :
    ‖1 - cexp (-(s * w))‖ ≤ 2 * |Real.sin (|s.im| * w / 2)| + w/2 := by
  let θ := -(s.im * w)
  have hphase : ‖cexp (I * θ)‖ = 1 := by simp [Complex.norm_exp]
  have hdiff : ‖1 - cexp (I * θ)‖ = 2 * |Real.sin (|s.im| * w / 2)| := by
    rw [norm_sub_rev, Complex.norm_exp_I_mul_ofReal_sub_one, Real.norm_eq_abs, abs_mul,
      abs_of_pos (by norm_num : (0:ℝ) < 2)]
    unfold θ
    rcases le_total 0 s.im with h|h
    · rw [abs_of_nonneg h, neg_div, Real.sin_neg, abs_neg]
    · rw [abs_of_nonpos h, neg_mul]
  have hsplit : cexp (-(s * w)) = cexp (I * θ) * ((Real.exp (-(w/2)) : ℝ) : ℂ) := by
    rw [Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im, hs, θ]; ring
  have herr : ‖cexp (I * θ) - cexp (-(s * w))‖ ≤ w/2 := by
    have hf : cexp (I * θ) - cexp (-(s * w)) =
        cexp (I * θ) * (1 - ((Real.exp (-(w/2)) : ℝ) : ℂ)) := by
      rw [hsplit, mul_sub, mul_one]
    rw [hf, norm_mul, hphase, one_mul, ← Complex.ofReal_one, ← Complex.ofReal_sub,
      Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg
        (sub_nonneg.mpr (Real.exp_le_one_iff.mpr (by linarith : -(w/2) ≤ 0)))]
    linarith only [Real.add_one_le_exp (-(w/2))]
  calc
    _ = ‖(1 - cexp (I * θ)) + (cexp (I * θ) - cexp (-(s * w)))‖ := by congr 1; ring
    _ ≤ _ := (norm_add_le _ _).trans (add_le_add hdiff.le herr)

private theorem endpoint_norm {a w : ℝ} (ha : a ≤ 0) (hw : 0 < w)
    {s : ℂ} (hs : s.re = 1/2) (ht : 0 < |s.im|) :
    ‖∫ z in a-w..a, cexp (s * z)‖ ≤
      (2 * |Real.sin (|s.im| * w / 2)| + w/2) / |s.im| := by
  have hs0 : s ≠ 0 := by intro h; simp [h] at hs
  have he : ‖cexp (s * a)‖ ≤ 1 := by
    simp only [Complex.norm_exp, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      mul_zero, sub_zero, hs, Real.exp_le_one_iff]
    linarith only [ha]
  have hf : cexp (s * a) - cexp (s * ((a-w : ℝ):ℂ)) =
      cexp (s * a) * (1 - cexp (-(s * w))) := by
    rw [mul_sub, mul_one, ← Complex.exp_add, Complex.ofReal_sub, mul_sub, sub_eq_add_neg (s * (a:ℂ)) (s * (w:ℂ))]
  rw [integral_exp_mul_complex hs0, norm_div, hf, norm_mul]
  refine le_trans (div_le_div_of_nonneg_right
    ((mul_le_of_le_one_left (norm_nonneg _) he).trans (shifted_norm hw hs))
    (norm_nonneg s)) ?_
  exact div_le_div_of_nonneg_left (by positivity) ht (Complex.abs_im_le_norm s)

private theorem raw_tail {a w : ℝ} (ha : a ≤ 0) (hw : 0 < w)
    {s : ℂ} (hs : s.re = 1/2) (ht : 0 < |s.im|) :
    ‖∫ z in a-w..a, cexp (s * z)‖ ≤ 2 / |s.im| := by
  have hs0 : s ≠ 0 := by intro h; simp [h] at hs
  have he : ∀ u : ℝ, u ≤ 0 → ‖cexp (s * u)‖ ≤ 1 := by
    intro u hu
    simp only [Complex.norm_exp, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
      mul_zero, sub_zero, hs, Real.exp_le_one_iff]
    linarith only [hu]
  rw [integral_exp_mul_complex hs0, norm_div]
  refine le_trans ?_ (div_le_div_of_nonneg_left (by norm_num : (0:ℝ) ≤ 2) ht
    (Complex.abs_im_le_norm s))
  apply div_le_div_of_nonneg_right _ (norm_nonneg _)
  refine (norm_sub_le _ _).trans ?_
  linarith only [he a ha, he (a-w) (by linarith)]

private theorem raw_width {a w : ℝ} (ha : a ≤ 0) (hw : 0 < w)
    {s : ℂ} (hs : s.re = 1/2) :
    ‖∫ z in a-w..a, cexp (s * z)‖ ≤ w := by
  have h := intervalIntegral.norm_integral_le_of_norm_le_const
    (a := a-w) (b := a) (C := (1:ℝ)) (f := fun t : ℝ => cexp (s * t)) (fun t ht => by
      rw [Set.uIoc_of_le (by linarith)] at ht
      simp only [Complex.norm_exp, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        mul_zero, sub_zero, hs]
      exact Real.exp_le_one_iff.mpr (by linarith only [ht.2, ha]))
  simpa only [show a - (a-w) = w by ring, abs_of_pos hw, mul_one, one_mul] using h

private theorem raw_center {a w r y : ℝ} (ha : a ≤ 0) (hw : 0 < w)
    (hwr : w * r = 4.26) (hr : 4650 ≤ r) {s : ℂ} (hs : s.re = 1/2)
    (hsy : |s.im| = y*r) (hy : 0.1 ≤ y) (hy' : y ≤ 0.65) :
    ‖∫ z in a-w..a, cexp (s * z)‖ ≤ w * (1.0012 - 0.59*(1.065*y)^2) := by
  have ht : 465 ≤ |s.im| := by
    rw [hsy]
    exact (show (465:ℝ) = 0.1 * 4650 by norm_num).le.trans
      (mul_le_mul hy hr (by norm_num) (by linarith))
  have hh : |s.im| * w / 2 = 2.13*y := by
    rw [hsy]
    linarith only [congrArg (fun u : ℝ => y * u) hwr]
  have ht' : 0 < |s.im| := by linarith only [ht]
  refine (endpoint_norm ha hw hs ht').trans ?_
  rw [div_le_iff₀ ht', hh]
  have hp := sinc_majorant (by linarith only [hy] : 0 ≤ y) hy'
  have hw' := mul_le_mul_of_nonneg_left ht hw.le
  have hmul := congrArg (fun u : ℝ => u * (1 - 0.59*(1.065*y)^2)) hh
  linarith only [hp, hw', hmul, hw]

private theorem scaled_interval {a w r y : ℝ} (ha : a ≤ 0) (hw : 0 < w)
    (hwr : w*r = 4.26) (hr : 4650 ≤ r) {s : ℂ} (hs : s.re = 1/2)
    (hsy : |s.im| = y*r) (hy : 0 ≤ y) :
    ‖∫ z in a-w..a, cexp (s * z)‖ * r * (1+y^2) ≤ 4.4 * Real.exp ((0.315*y)^2/2) := by
  have hr0 : 0 < r := by linarith only [hr]
  have hy' : 0 ≤ 1+y^2 := by positivity
  rcases le_total y 0.1 with h|h
  · have hraw := raw_width ha hw hs
    have hp := mul_le_mul_of_nonneg_right hraw hr0.le
    rw [hwr] at hp
    refine (mul_le_mul_of_nonneg_right hp hy').trans ?_
    linarith only [pow_le_pow_left₀ hy h 2, Real.add_one_le_exp ((0.315*y)^2/2), sq_nonneg y]
  rcases le_total y 0.65 with h'|h'
  · have hraw := raw_center ha hw hwr hr hs hsy h h'
    have hp := mul_le_mul_of_nonneg_right hraw hr0.le
    rw [mul_right_comm w, hwr] at hp
    refine (mul_le_mul_of_nonneg_right hp hy').trans ?_
    linarith only [center_scale y]
  · have ht : 0 < |s.im| := by rw [hsy]; exact mul_pos (by linarith only [h]) hr0
    have hp := (le_div_iff₀ ht).mp (raw_tail ha hw hs ht)
    rw [hsy] at hp
    apply le_of_mul_le_mul_right _ (by linarith only [h] : 0 < y)
    linarith only [mul_le_mul_of_nonneg_right hp hy', outer_scale h']

private theorem gaussian_factor {s : ℂ} (hs : s.re = 1/2) {δ r y : ℝ}
    (hsy : |s.im| = y*r) (hd : δ*r = 0.315) :
    ‖cexp ((δ : ℂ) ^ 2 * s ^ 2 / 2)‖ =
      Real.exp (δ^2/8) / Real.exp ((0.315*y)^2/2) := by
  rw [Complex.norm_exp, ← Real.exp_sub]
  congr 1
  have h : ((δ : ℂ) ^ 2 * s ^ 2 / 2) = ((δ ^ 2 / 2 : ℝ) : ℂ) * s ^ 2 := by
    push_cast; ring
  rw [h, Complex.re_ofReal_mul, sq s, Complex.mul_re, hs, ← hd]
  have he : s.im * s.im = (y*r)^2 := by rw [← hsy, sq_abs, sq]
  rw [he]
  ring

theorem mellin_fine {v : ℝ} (hv : 31000 ≤ v)
    {s : ℂ} (hs : s.re = 1/2) :
    ‖Mg (-9.03/v) (-37.43/v) (2.1/v) s‖ ≤ 2.21 * poissonWeight (0.15*v) s.im := by
  have hv0 : 0 < v := by linarith only [hv]
  let r := 0.15*v
  have hr : 4650 ≤ r := by unfold r; linarith only [hv]
  have hr0 : 0 < r := by positivity
  let y := |s.im| / r
  have hsy : |s.im| = y*r := (div_mul_cancel₀ _ hr0.ne').symm
  have hy : 0 ≤ y := by unfold y; positivity
  have hw : 0 < 28.4/v := by positivity
  have ha : -9.03/v ≤ 0 := div_nonpos_of_nonpos_of_nonneg (by norm_num) hv0.le
  have hwr : (28.4/v) * r = 4.26 := by unfold r; field_simp; ring
  have hd : (2.1/v) * r = 0.315 := by unfold r; field_simp; ring
  have hi := scaled_interval ha hw hwr hr hs hsy hy
  have hq : poissonWeight r s.im = 2 / (r*(1+y^2)) := by
    unfold poissonWeight
    rw [← sq_abs s.im, hsy]
    field_simp
  have hg := exp_tiny hv
  change _ ≤ 2.21 * poissonWeight r s.im
  rw [hq, Mg, norm_mul, gaussian_factor hs hsy hd,
    show -37.43/v = -9.03/v - 28.4/v by ring]
  have he := mul_le_mul_of_nonneg_left hi (Real.exp_pos ((2.1/v)^2/8)).le
  have he' := mul_le_mul_of_nonneg_right hg (Real.exp_pos ((0.315*y)^2/2)).le
  rw [div_mul_eq_mul_div, ← mul_div_assoc (2.21:ℝ) 2 (r*(1+y^2)),
    div_le_div_iff₀ (by positivity) (by positivity)]
  linarith only [he, he', Real.exp_pos ((0.315*y)^2/2)]

end SmallGoldbach.OneGap
end
