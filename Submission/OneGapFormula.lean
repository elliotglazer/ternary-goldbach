-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license. See the file LICENSE.
The two real-axis lemmas follow PoissonSlope.lean from this project.
-/
module

public import Submission.GapVertical
public import Submission.OneGapFourier

public import Submission.PoissonZeros
public import Mathlib.Analysis.Complex.ExponentialBounds
public import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit true

/-!
# The Poisson zero sum on the narrow range of large radii

Using the underlying digamma bound before its final simplification
retains the normalizing factor of 2π on the scale we need.
-/

@[expose] public section

section
open Complex GoldbachEnergy GoldbachEnergy.Poisson TernaryGoldbach.Explicit
open scoped Real ArithmeticFunction.vonMangoldt

namespace SmallGoldbach.OneGap

private theorem vM_pos {σ : ℝ} (hσ : 1 < σ) :
    0 ≤ (LSeries (fun n : ℕ => (Λ n : ℂ)) (σ:ℂ)).re := by
  have h := hasSum_re_vM hσ 0
  simp only [Complex.ofReal_zero, zero_mul, add_zero, Real.cos_zero, mul_one] at h
  rw [← h.tsum_eq]
  apply tsum_nonneg
  intro n
  split
  · exact le_rfl
  · exact mul_nonneg ArithmeticFunction.vonMangoldt_nonneg (Real.exp_pos _).le

private theorem zeta_slope_real {σ : ℝ} (hσ : 1 < σ) :
    Poisson.slope xiF (σ:ℂ) ≤ 2/(σ-1) + Real.log (σ/2+2) - Real.log π := by
  have hσ0 : 0 < σ := by linarith
  have hreal := re_vM_eq (s := (σ:ℂ)) (by rw [Complex.ofReal_re]; exact hσ)
  have h1 : (1 / (σ:ℂ)).re = 1/σ := by rw [← ofReal_one, ← ofReal_div, ofReal_re]
  have h2 : (1 / ((σ:ℂ) - 1)).re = 1/(σ-1) := by
    rw [← ofReal_one, ← ofReal_sub, ← ofReal_div, ofReal_re]
  have h3 : (σ:ℂ)/2 = ((σ/2 : ℝ) : ℂ) := by push_cast; ring
  rw [h1,h2,h3] at hreal
  have hψ := re_digamma_real_le (x := σ/2) (by linarith)
  rw [show 1/(σ/2) = 2/σ by field_simp] at hψ
  rw [Poisson.slope, logDeriv_xiF_one_sub, Complex.neg_re]
  have hpos : 0 ≤ 1/(σ/2+1) := by positivity
  rw [show 2/(σ-1) = 2 * (1/(σ-1)) by ring]
  rw [show 2/σ = 2 * (1/σ) by ring] at hψ
  linarith only [hreal, hψ, hpos, vM_pos hσ]

private theorem log_ceiling : Real.log 280000 ≤ 12.59 := by
  apply (Real.log_le_iff_le_exp (by norm_num)).mpr
  rw [show (12.59:ℝ) = (12:ℕ)*(1:ℝ) + (4:ℕ)*(0.1475:ℝ) by norm_num,
    Real.exp_add, Real.exp_nat_mul, Real.exp_nat_mul]
  have h1 : 2.718 ≤ Real.exp 1 := by linarith only [Real.exp_one_gt_d9]
  have h2 : 1.1475 ≤ Real.exp 0.1475 := by linarith only [Real.add_one_le_exp 0.1475]
  refine le_trans ?_ (mul_le_mul (pow_le_pow_left₀ (by positivity) h1 12)
    (pow_le_pow_left₀ (by positivity) h2 4) (by positivity) (by positivity))
  norm_num

theorem zeta_sum_large (T : ℝ) (hline : ∀ s ∈ zerosRectD zetaF T, s.re = 1/2)
    {r : ℝ} (hr : 4650 ≤ r) (hr' : r ≤ 1723500) :
    ∑ s ∈ zerosRectD zetaF T, (multRectD zetaF T s : ℝ) * poissonWeight r s.im ≤
      12.6 := by
  refine (sum_le_slope differentiable_xiF differentiable_zetaF
    (fun _ h => xiF_zero_re h) zeta_order zeta_contours
    T _ (Finset.Subset.refl _) hline r (by linarith)).trans ?_
  let σ := 1/2+r
  have hσ : 1 < σ := by unfold σ; linarith only [hr]
  refine (zeta_slope_real hσ).trans ?_
  have hp : 0 < σ := by linarith only [hσ]
  have hfrac : 2/(σ-1) ≤ 0.01 := by
    rw [div_le_iff₀ (by linarith only [hσ] : 0 < σ-1)]
    unfold σ
    linarith only [hr]
  have hsmall : (σ/2+2)/π ≤ 280000 := by
    rw [div_le_iff₀ Real.pi_pos]
    unfold σ
    linarith only [hr', Real.pi_gt_d6]
  have hlog := (Real.log_le_log (by positivity) hsmall).trans log_ceiling
  rw [Real.log_div (by positivity) Real.pi_ne_zero] at hlog
  linarith only [hfrac,hlog]


open Filter MeasureTheory

theorem zeta_on_line (rh : RiemannHypothesis) {T : ℝ} {s : ℂ}
    (hs : s ∈ zerosRectD zetaF T) : s.re = 1 / 2 := by
  obtain ⟨hz, h0|⟨ha, hb⟩⟩ := zerosRectD_zetaF_cases hs
  · subst s
    rw [zetaF_of_ne (by norm_num), riemannZeta_zero] at hz
    norm_num at hz
  · have hn : s ≠ 1 := by intro h; subst s; norm_num at hb
    rw [zetaF_of_ne hn] at hz
    apply rh s ((mul_eq_zero.mp hz).resolve_left (sub_ne_zero.mpr hn)) _ hn
    rintro ⟨k,h⟩
    rw [h] at ha
    norm_num [Complex.mul_re] at ha
    linarith [Nat.cast_nonneg (α := ℝ) k]

/-- Separate the vertical-line error for the elementary size estimates.
The bound on the zeros is uniform in the truncation. -/
theorem explicit_error_of_mellin (rh : RiemannHypothesis) {x a b δ L : ℝ}
    (hx : 0 < x) (hδ : 0 < δ) (hab : b ≤ a)
    (hZ : ∀ T : ℝ, ∑ u ∈ zerosRectD zetaF T, (multRectD zetaF T u : ℝ) *
      ‖Mg a b δ u‖ ≤ L) :
    |∑' n : ℕ, Λ n * gsm a b δ (n / x) -
      Real.exp (δ ^ 2 / 2) * (Real.exp a - Real.exp b) * x| ≤
      √x * L + x ^ (-(1 / 2) : ℝ) * Vg a b δ / (2 * π) := by
  let φ : ℝ → ℂ := fun u => (gsm a b δ u : ℂ)
  have hgood := goodSmoothing_gsm hδ hab
  have hM : mellin φ = Mg a b δ := funext (mellin_gsm hδ hab)
  obtain ⟨Tk, -, hlim⟩ := explicit_formula_zeta hgood hx
  let I0 := ∫ y : ℝ, hZeta φ x (((-1 / 2 : ℝ) : ℂ) + y * I)
  have hbound : ∀ T : ℝ, ‖∑ u ∈ zerosRectD zetaF T, (multRectD zetaF T u : ℂ) *
      (mellin φ u * (x : ℂ) ^ u)‖ ≤ √x * L := by
    intro T
    calc
      _ ≤ ∑ u ∈ zerosRectD zetaF T, √x * ((multRectD zetaF T u : ℝ) *
          ‖Mg a b δ u‖) := by
        refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun u hu => ?_)
        rw [norm_mul, norm_mul, Complex.norm_natCast, norm_cpow_x hx, hM,
          zeta_on_line rh hu, ← Real.sqrt_eq_rpow]
        exact le_of_eq (by ring)
      _ ≤ _ := by
        rw [← Finset.mul_sum]
        exact mul_le_mul_of_nonneg_left (hZ T) (Real.sqrt_nonneg _)
  have h1 : ‖mellin φ 1 * x - SsumG (1 : DirichletCharacter ℂ 1) φ x -
      (1 / (2 * π) : ℂ) * I0‖ ≤ √x * L :=
    le_of_tendsto' ((continuous_norm.tendsto _).comp hlim) fun k => hbound (Tk k)
  have h2 : ‖(1 / (2 * π) : ℂ) * I0‖ ≤ x ^ (-(1 / 2) : ℝ) * Vg a b δ / (2 * π) := by
    rw [norm_mul]
    have : ‖(1 / (2 * π) : ℂ)‖ = 1 / (2 * π) := by
      rw [norm_div, norm_one, norm_mul, Complex.norm_ofNat, Complex.norm_real, Real.norm_eq_abs,
        abs_of_pos Real.pi_pos]
    rw [this, div_mul_eq_mul_div, one_mul]
    exact div_le_div_of_nonneg_right (norm_integral_hZeta_gsm hδ hab hx) (by positivity)
  have e : SsumG (1 : DirichletCharacter ℂ 1) φ x - Mg a b δ 1 * x =
      -((mellin φ 1 * x - SsumG (1 : DirichletCharacter ℂ 1) φ x - (1 / (2 * π) : ℂ) * I0) +
        (1 / (2 * π) : ℂ) * I0) := by rw [hM]; ring
  have h : ‖SsumG (1 : DirichletCharacter ℂ 1) φ x - Mg a b δ 1 * x‖ ≤
      √x * L + x ^ (-(1 / 2) : ℝ) * Vg a b δ / (2 * π) := by
    rw [e, norm_neg]
    exact (norm_add_le _ _).trans (add_le_add h1 h2)
  unfold φ at h
  rw [SsumG_one_ofReal, Mg_one] at h
  rw [show ((∑' n : ℕ, Λ n * gsm a b δ (n / x) : ℝ) : ℂ) -
      ((Real.exp (δ ^ 2 / 2) * (Real.exp a - Real.exp b) : ℝ) : ℂ) * (x : ℂ) =
      ((∑' n : ℕ, Λ n * gsm a b δ (n / x) -
      Real.exp (δ ^ 2 / 2) * (Real.exp a - Real.exp b) * x : ℝ) : ℂ) by
      push_cast; ring, Complex.norm_real, Real.norm_eq_abs] at h
  exact h

theorem mellin_sum (rh : RiemannHypothesis) {v : ℝ} (hv : 31000 ≤ v)
    (hvb : v ≤ 11490000) (T : ℝ) :
    ∑ s ∈ zerosRectD zetaF T, (multRectD zetaF T s : ℝ) *
      ‖Mg (-9.03/v) (-37.43/v) (2.1/v) s‖ ≤ 2.21 * (if v ≤ 500000 then 11 else 12.6) := by
  have hp : ∑ s ∈ zerosRectD zetaF T, (multRectD zetaF T s : ℝ) *
      poissonWeight (0.15*v) s.im ≤ (if v ≤ 500000 then 11 else 12.6) := by
    split
    · rename_i hv'
      refine (poisson_zeta_count_large T _ (Finset.Subset.refl _)
        (fun _ h => zeta_on_line rh h) _ (by linarith only [hv])).trans ?_
      have hp : 0 < 0.15*v := by linarith only [hv]
      have hlog : Real.log (0.15*v) ≤ 12 := by
        apply (Real.log_le_iff_le_exp hp).mpr
        rw [show (12:ℝ) = (12:ℕ) * (1:ℝ) by norm_num, Real.exp_nat_mul]
        refine le_trans ?_ (pow_le_pow_left₀ (by positivity)
          (show 2.71 ≤ Real.exp 1 by linarith only [Real.exp_one_gt_d9]) 12)
        linarith only [hv']
      linarith only [hlog]
    · exact zeta_sum_large T (fun _ h => zeta_on_line rh h)
        (by linarith only [hv]) (by linarith only [hvb])
  calc
    _ ≤ ∑ s ∈ zerosRectD zetaF T, 2.21 * ((multRectD zetaF T s : ℝ) *
        GoldbachEnergy.poissonWeight (0.15*v) s.im) := by
      apply Finset.sum_le_sum
      intro s hs
      rw [mul_left_comm]
      exact mul_le_mul_of_nonneg_left (mellin_fine hv (zeta_on_line rh hs))
        (Nat.cast_nonneg _)
    _ ≤ _ := by
      rw [← Finset.mul_sum]
      exact mul_le_mul_of_nonneg_left hp (by norm_num)

end SmallGoldbach.OneGap
end
