-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.ZeroFree
public import Submission.TernaryGoldbach.Explicit.Digamma

set_option autoImplicit true

@[expose] public section

/-! Real-axis lemmas from the original ZeroFreeRegion proof. The new route does not need its zero-free region. -/

open Complex Set Metric Filter MeasureTheory
open scoped Real Interval Topology ComplexConjugate ArithmeticFunction.vonMangoldt

namespace TernaryGoldbach.Explicit

/-! ## Digamma bounds -/

theorem digamma_ne_neg_nat {z : ℂ} (hz : 0 < z.re) : ∀ m : ℕ, z ≠ -(m : ℂ) := by
  intro m h
  have := congrArg Complex.re h
  simp at this
  have : (0:ℝ) ≤ m := Nat.cast_nonneg m
  linarith

/-- `ψ(z) = ψ(z + 2) − 1/z − 1/(z + 1)` for `ℜz > 0`. -/
theorem digamma_eq_add_two {z : ℂ} (hz : 0 < z.re) :
    Complex.digamma z = Complex.digamma (z + 2) - z⁻¹ - (z + 1)⁻¹ := by
  have h1 := Complex.digamma_apply_add_one z (digamma_ne_neg_nat hz)
  have h2 := Complex.digamma_apply_add_one (z + 1) (digamma_ne_neg_nat (by simp; linarith))
  rw [show z + 2 = z + 1 + 1 by ring, h2, h1]; ring

/-- `ψ(x) ≤ log(x + 2) − 1/x − 1/(x + 1)` for real `x > 0`. -/
theorem re_digamma_real_le {x : ℝ} (hx : 0 < x) :
    (Complex.digamma (x : ℂ)).re ≤ Real.log (x + 2) - 1 / x - 1 / (x + 1) := by
  rw [digamma_eq_add_two (by simpa using hx)]
  have h := re_digamma_le (σ := x + 2) (t := 0) (by linarith)
  simp only [ofReal_zero, zero_mul, add_zero, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
    zero_div, Real.log_one, mul_zero] at h
  have e : ((x + 2 : ℝ) : ℂ) = (x : ℂ) + 2 := by push_cast; ring
  rw [e] at h
  have e1 : ((x : ℂ)⁻¹).re = 1 / x := by rw [← ofReal_inv, ofReal_re, one_div]
  have e2 : (((x : ℂ) + 1)⁻¹).re = 1 / (x + 1) := by
    rw [show (x : ℂ) + 1 = ((x + 1 : ℝ) : ℂ) by push_cast; ring, ← ofReal_inv, ofReal_re, one_div]
  rw [Complex.sub_re, Complex.sub_re, e1, e2]
  linarith

/-! ## The Dirichlet series `−ζ'/ζ = Σ Λ(n) n^{−s}` -/

/-- The real part of the terms of `Σ Λ(n) n^{−s}`. -/
theorem re_term_vM (σ τ : ℝ) (n : ℕ) :
    (LSeries.term (fun n => (Λ n : ℂ)) ((σ : ℂ) + τ * I) n).re =
      if n = 0 then 0 else Λ n * Real.exp (-σ * Real.log n) * Real.cos (τ * Real.log n) := by
  rcases eq_or_ne n 0 with rfl | hn
  · simp
  rw [LSeries.term_of_ne_zero hn, ite_eq_right hn, div_eq_mul_inv, ← Complex.cpow_neg,
    Complex.cpow_def_of_ne_zero (by exact_mod_cast hn), ← Complex.natCast_log, Complex.re_ofReal_mul]
  have e : (Real.log n : ℂ) * -((σ : ℂ) + τ * I) = ((-σ * Real.log n : ℝ) : ℂ) + ((-τ * Real.log n : ℝ) : ℂ) * I := by
    push_cast; ring
  rw [e, Complex.exp_re]
  simp only [add_re, ofReal_re, mul_re, I_re, mul_zero, ofReal_im, I_im, mul_one, sub_self, add_zero,
    add_im, mul_im, zero_add]
  rw [show -τ * Real.log n = -(τ * Real.log n) by ring, Real.cos_neg]
  ring

theorem hasSum_re_vM {σ : ℝ} (hσ : 1 < σ) (τ : ℝ) :
    HasSum (fun n : ℕ => if n = 0 then 0 else Λ n * Real.exp (-σ * Real.log n) * Real.cos (τ * Real.log n))
      (LSeries (fun n => (Λ n : ℂ)) ((σ : ℂ) + τ * I)).re := by
  have hs : 1 < ((σ : ℂ) + τ * I).re := by simpa using hσ
  have h := Complex.hasSum_re (ArithmeticFunction.LSeriesSummable_vonMangoldt hs).hasSum
  convert h using 1 <;> first | rfl | (funext n; rw [re_term_vM])

/-- `ℜ(−ζ'/ζ)(s) = −ℜ ξ'/ξ(s) + ℜ 1/s + ℜ 1/(s−1) − ½ log π + ½ ℜ ψ(s/2)` for `ℜs > 1`. -/
theorem re_vM_eq {s : ℂ} (hs : 1 < s.re) :
    (LSeries (fun n => (Λ n : ℂ)) s).re = -(logDeriv xiF s).re + (1 / s).re + (1 / (s - 1)).re -
      1 / 2 * Real.log π + 1 / 2 * (Complex.digamma (s / 2)).re := by
  have hs1 : s ≠ 1 := by intro h; rw [h] at hs; simp at hs
  have hz : riemannZeta s ≠ 0 := riemannZeta_ne_zero_of_one_le_re hs.le
  have hL := ArithmeticFunction.LSeries_vonMangoldt_eq_deriv_riemannZeta_div hs
  rw [logDeriv_xiF (by linarith) hs1 (xiF_ne_zero_of_one_le_re hs.le), logDeriv_zetaF_eq hs1 hz,
    logDeriv_apply]
  have hl : (Complex.log (π : ℂ)).re = Real.log π := by
    rw [← Complex.ofReal_log Real.pi_pos.le, Complex.ofReal_re]
  rw [hL]
  simp only [Complex.add_re, Complex.neg_re, Complex.mul_re, hl]
  norm_num
  rw [neg_div, Complex.neg_re]
  ring

theorem vM_real_le {σ : ℝ} (hσ : 1 < σ) :
    (LSeries (fun n => (Λ n : ℂ)) ((σ : ℂ) + ((0 : ℝ) : ℂ) * I)).re ≤
      1 / σ + 1 / (σ - 1) - 1 / 2 * Real.log π + 1 / 2 * (Real.log (σ / 2 + 2) - 2 / σ - 1 / (σ / 2 + 1)) := by
  have hs : 1 < ((σ : ℂ) + ((0 : ℝ) : ℂ) * I).re := by simpa using hσ
  rw [re_vM_eq hs]
  have hX := re_logDeriv_xiF_nonneg hs
  have e0 : (σ : ℂ) + ((0 : ℝ) : ℂ) * I = ((σ : ℝ) : ℂ) := by simp
  rw [e0] at hX ⊢
  have e1 : (1 / (σ : ℂ)).re = 1 / σ := by rw [← ofReal_one, ← ofReal_div, ofReal_re]
  have e2 : (1 / ((σ : ℂ) - 1)).re = 1 / (σ - 1) := by
    rw [← ofReal_one, ← ofReal_sub, ← ofReal_div, ofReal_re]
  have e3 : (σ : ℂ) / 2 = ((σ / 2 : ℝ) : ℂ) := by push_cast; ring
  rw [e1, e2, e3]
  have hψ := re_digamma_real_le (x := σ / 2) (by linarith)
  have : 1 / (σ / 2) = 2 / σ := by field_simp
  rw [this] at hψ
  linarith

end TernaryGoldbach.Explicit
