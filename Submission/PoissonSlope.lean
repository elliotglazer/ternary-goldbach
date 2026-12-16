-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonShift
public import Submission.PoissonCount
public import Submission.PoissonReal

set_option autoImplicit true

@[expose] public section

/-!
# A conductor-uniform bound on the real axis

The positive partial fractions for zeta already bound the real Dirichlet
series for the von Mangoldt function at 3/2. Reusing that bound for the
two primitive logarithmic derivatives avoids a separate numerical estimate.
-/

open Complex Set Filter TernaryGoldbach.Explicit
open scoped Real Topology ArithmeticFunction.vonMangoldt

noncomputable section
namespace GoldbachEnergy.Poisson

theorem C3_le : C3 ≤ 1.7 := by
  have hs : (1:ℝ) < 3/2 := by norm_num
  have he : C3 = (LSeries (fun n : ℕ => (Λ n : ℂ))
      (((3/2:ℝ):ℂ) + ((0:ℝ):ℂ)*I)).re := by
    rw [C3, ← (hasSum_re_vM hs 0).tsum_eq]
    refine tsum_congr fun n => ?_
    by_cases hn : n = 0
    · simp [hn]
    · have hn' : (0:ℝ) < n := by exact_mod_cast Nat.pos_of_ne_zero hn
      rw [ite_eq_right hn, zero_mul, Real.cos_zero, mul_one, Real.rpow_def_of_pos hn',
        mul_comm (Real.log n)]
  rw [he]
  refine (vM_real_le hs).trans ?_
  have hlog := Real.log_le_sub_one_of_pos
    (show 0 < ((3:ℝ)/2/2+2)/π by positivity)
  rw [Real.log_div (by norm_num) Real.pi_ne_zero] at hlog
  have hu : ((3:ℝ)/2/2+2)/π ≤ 11/12 := by
    rw [div_le_iff₀ Real.pi_pos]
    linarith [Real.pi_gt_three]
  linarith only [hlog,hu]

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
    slope xiF (σ:ℂ) ≤ 2/(σ-1) + Real.log (σ/2+2) - Real.log π := by
  have hσ0 : 0 < σ := by linarith
  have hreal := re_vM_eq (s := (σ:ℂ)) (by rw [Complex.ofReal_re]; exact hσ)
  have h1 : (1 / (σ:ℂ)).re = 1/σ := by rw [← ofReal_one, ← ofReal_div, ofReal_re]
  have h2 : (1 / ((σ:ℂ) - 1)).re = 1/(σ-1) := by
    rw [← ofReal_one, ← ofReal_sub, ← ofReal_div, ofReal_re]
  have h3 : (σ:ℂ)/2 = ((σ/2 : ℝ) : ℂ) := by push_cast; ring
  rw [h1,h2,h3] at hreal
  have hψ := re_digamma_real_le (x := σ/2) (by linarith)
  rw [show 1/(σ/2) = 2/σ by field_simp] at hψ
  rw [slope, logDeriv_xiF_one_sub, Complex.neg_re]
  have hpos : 0 ≤ 1/(σ/2+1) := by positivity
  rw [show 2/(σ-1) = 2 * (1/(σ-1)) by ring]
  rw [show 2/σ = 2 * (1/σ) by ring] at hψ
  linarith only [hreal, hψ, hpos, vM_pos hσ]

theorem zeta_slope : SlopeBound 1 xiF := by
  intro r hr
  let σ := 1/2+r
  have hσ : 1 < σ := by dsimp [σ]; linarith
  have hσ0 : 0 < σ := by linarith
  have hr0 : 0 < r := by linarith
  have hlog : Real.log (σ/2+2) ≤ Real.log π + Real.log r := by
    rw [← Real.log_mul Real.pi_ne_zero hr0.ne']
    apply Real.log_le_log (by positivity)
    dsimp [σ]; nlinarith [Real.pi_gt_three]
  have hfrac : 2/(σ-1) ≤ 4 := by
    rw [div_le_iff₀ (by linarith : 0 < σ-1)]
    dsimp [σ]; linarith
  rw [Nat.cast_one, one_mul]
  exact (zeta_slope_real hσ).trans (by linarith only [hlog,hfrac])

/-- For the short interval argument the pole term is small, and one saves
at least one unit from the archimedean factor. -/
theorem zeta_slope_large (r : ℝ) (hr : 10 ≤ r) :
    slope xiF ((1/2+r : ℝ) : ℂ) ≤ Real.log r - 1 := by
  let σ := 1/2+r
  have hσ : 1 < σ := by dsimp [σ]; linarith
  have hσ0 : 0 < σ := by linarith
  have hr0 : 0 < r := by linarith
  have hlog : Real.log (σ/2+2) ≤ Real.log π + Real.log r - Real.log 4 := by
    rw [← Real.log_mul Real.pi_ne_zero hr0.ne', ← Real.log_div (by positivity) (by norm_num)]
    apply Real.log_le_log (by positivity)
    dsimp [σ]; nlinarith [Real.pi_gt_three]
  have hfrac : 2/(σ-1) ≤ 1/4 := by
    rw [div_le_iff₀ (by linarith : 0 < σ-1)]
    dsimp [σ]; linarith
  have h4 : (5:ℝ)/4 ≤ Real.log 4 := by
    rw [show (4:ℝ) = 2*2 by norm_num, Real.log_mul (by norm_num) (by norm_num)]
    linarith [Real.log_two_gt_d9]
  exact (zeta_slope_real hσ).trans (by linarith only [hlog,hfrac,h4])

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

private theorem gamma_shift_real {r a : ℝ} (hr : 1 ≤ r) (ha : a ∈ Icc (0:ℝ) 1) :
    (Complex.digamma ((((1/2+r : ℝ) : ℂ)+a+2)/2)).re ≤ Real.log π + Real.log r + 0.5 := by
  have hr0 : 0 < r := by linarith
  let x := (1/2+r+a+2)/2
  have hx : 0 < x := by dsimp [x]; linarith [ha.1]
  have he : (((1/2+r : ℝ) : ℂ)+a+2)/2 = (x:ℂ) := by dsimp [x]; push_cast; ring
  rw [he]
  apply (re_digamma_real_le hx).trans
  have hlog : Real.log (x+2) ≤ Real.log π + Real.log r + 0.5 := by
    have hh : x+2 ≤ π*r*(3/2) := by dsimp [x]; nlinarith [Real.pi_gt_three,ha.2]
    apply (Real.log_le_log (by positivity) hh).trans
    rw [Real.log_mul (by positivity) (by positivity), Real.log_mul Real.pi_ne_zero hr0.ne']
    linarith [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 3/2)]
  linarith only [hlog, show 0 ≤ 1/x by positivity, show 0 ≤ 1/(x+1) by positivity]

private theorem completed_right_real (hχ : χ ≠ 1) {r : ℝ} (hr : 1 ≤ r) :
    (logDeriv χ.completedLFunction ((1/2+r:ℝ):ℂ)).re ≤ Real.log r/2 + 2 := by
  set s : ℂ := ((1/2+r:ℝ):ℂ) with hs
  have hsre : 3/2 ≤ s.re := by rw [hs, ofReal_re]; linarith
  obtain ⟨a, ha, hpar⟩ := parity_shift χ
  have hw : 0 < (s+a).re := by rw [Complex.add_re,ofReal_re a]; linarith [ha.1]
  have hw' : 0 < (s+a+2).re := by rw [Complex.add_re, Complex.re_ofNat]; linarith
  have hw0 : s+a ≠ 0 := by intro h; rw [h,zero_re] at hw; linarith
  have hL := DirichletCharacter.LFunction_ne_zero_of_one_le_re χ (s := s) (Or.inl hχ)
    (by linarith)
  have hld := completed_shift hχ hpar hw0 hw' hL
  have hfrac : 0 ≤ (1/(s+a)).re := by
    rw [one_div, Complex.inv_re]; exact div_nonneg hw.le (Complex.normSq_nonneg _)
  have hψ := gamma_shift_real hr ha
  change (Complex.digamma ((s+a+2)/2)).re ≤ Real.log π + Real.log r + 0.5 at hψ
  have hR := (Complex.re_le_norm _).trans ((right_logDeriv χ hsre).trans C3_le)
  rw [hld.2, Complex.sub_re, Complex.add_re, Complex.add_re, Complex.mul_re, Complex.mul_re,
    ← Complex.ofReal_log Real.pi_pos.le]
  norm_num at hfrac ⊢
  linarith only [hψ,hR,hfrac]

theorem character_slope (hp : χ.IsPrimitive) (hχ : χ ≠ 1) :
    SlopeBound q χ.completedLFunction := by
  intro r hr
  have hi : χ⁻¹ ≠ 1 := inv_ne_one.mpr hχ
  have hq : 0 < (q : ℝ) := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne q)
  have hs : 1 ≤ (((1/2+r:ℝ):ℂ)).re := by rw [Complex.ofReal_re]; linarith
  rw [slope, logDeriv_reflection hp hχ hs, neg_re, add_re, ← Complex.natCast_log,
    Complex.ofReal_re, Real.log_mul hq.ne' (by linarith : r ≠ 0)]
  linarith only [completed_right_real hχ hr, completed_right_real hi hr]

theorem zeta_order (u : ℂ) (hu : u.re = 1/2) : analyticOrderAt xiF u = analyticOrderAt zetaF u := by
  have h0 : 0 < u.re := by linarith
  have hn : u ≠ 1 := by intro h; norm_num [h] at hu
  have hn' : u ≠ 0 := by intro h; norm_num [h] at hu
  apply order_of_factor (a := fun w : ℂ => w * Gammaℝ w) _
    (analyticAt_id.mul (gamma_analytic h0)) (mul_ne_zero hn' (Gammaℝ_ne_zero_of_re_pos h0))
    (differentiable_zetaF.analyticAt u)
  have hU : {w : ℂ | 0 < w.re ∧ w ≠ 1} ∈ 𝓝 u :=
    ((isOpen_lt continuous_const continuous_re).inter isOpen_ne).mem_nhds ⟨h0,hn⟩
  filter_upwards [hU] with w hw using xiF_eq hw.1 hw.2

end GoldbachEnergy.Poisson
