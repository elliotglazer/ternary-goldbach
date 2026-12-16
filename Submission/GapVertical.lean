-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license. See the file LICENSE.
Adapted from the November 2026 ternary-goldbach source, Explicit/PsiExplicit.lean and Explicit/PsiSandwich.lean (calr3).
-/
module

public import Submission.GapGaussian
public import Submission.TernaryGoldbach.Explicit.ZetaExplicit
public import Submission.TernaryGoldbach.Explicit.ExplicitBoundGen

set_option autoImplicit true

@[expose] public section

open Complex Set Filter MeasureTheory Finset
open scoped Real Interval Topology ArithmeticFunction.vonMangoldt

namespace TernaryGoldbach.Explicit

theorem norm_logDeriv_zeta_left (y : ℝ) :
    ‖logDeriv riemannZeta (((-1 / 2 : ℝ) : ℂ) + y * I)‖ ≤ (2 / Real.log 2 + 4.8) * (3 + 37 + 2.6 * |y|) := by
  set c₁ := 2 / Real.log 2 + 4.8 with hc₁
  have hl2 := Real.log_pos (by norm_num : (1:ℝ) < 2)
  have hc₁0 : 0 ≤ c₁ := by positivity
  set s : ℂ := ((-1 / 2 : ℝ) : ℂ) + y * I with hs
  have hsre : s.re = -1 / 2 := by simp [hs]
  have hs1 : s ≠ 1 := by intro h; rw [h] at hsre; simp at hsre; norm_num at hsre
  have hz : riemannZeta s ≠ 0 :=
    zeta_ne_zero_of_zetaF hs1 (zetaF_ne_zero_strip (by rw [hsre]; norm_num) (by rw [hsre]; norm_num))
  have hld : logDeriv riemannZeta s = logDeriv zetaF s - 1 / (s - 1) := by
    rw [logDeriv_zetaF_eq hs1 hz]; ring
  have hL := norm_logDeriv_leftD ldatum_zeta y
  have hLB := log_Bz_le y
  have hL' : ‖logDeriv zetaF s‖ ≤ c₁ * (39 + 2.6 * |y|) := by
    refine hL.trans ?_
    have e : Real.log (Bz y / 0.355) / Real.log 2 / (1 / 2) + 4.8 * Real.log (Bz y / 0.355) =
        c₁ * Real.log (Bz y / 0.355) := by rw [hc₁]; ring
    rw [e]; exact mul_le_mul_of_nonneg_left (by linarith) hc₁0
  have hinv : ‖1 / (s - 1)‖ ≤ 2 / 3 := by
    rw [norm_div, norm_one, div_le_iff₀ (norm_pos_iff.2 (sub_ne_zero.2 hs1))]
    have := Complex.abs_re_le_norm (s - 1)
    rw [Complex.sub_re, hsre] at this
    norm_num at this ⊢; linarith
  have hc₁1 : 2 / 3 ≤ c₁ := by
    have : 0 ≤ 2 / Real.log 2 := by positivity
    rw [hc₁]; linarith
  rw [hld]; refine (norm_sub_le _ _).trans ?_; nlinarith

/-- `V = c₁ · 82.6 · e^{δ²/8} (e^{−a/2} + e^{−b/2}) √(2π)/δ`. -/
noncomputable def Vg (a b δ : ℝ) : ℝ :=
  (2 / Real.log 2 + 4.8) * 82.6 * Real.exp (δ ^ 2 / 8) * (Real.exp (-(a / 2)) + Real.exp (-(b / 2))) *
    (√(2 * π) / δ)

theorem norm_integral_hZeta_gsm {a b δ : ℝ} (hδ : 0 < δ) (hab : b ≤ a) {x : ℝ} (hx : 0 < x) :
    ‖∫ y : ℝ, hZeta (fun u => (gsm a b δ u : ℂ)) x (((-1 / 2 : ℝ) : ℂ) + y * I)‖ ≤
      x ^ (-(1 / 2) : ℝ) * Vg a b δ := by
  set c₁ := 2 / Real.log 2 + 4.8 with hc₁
  have hc₁0 : 0 ≤ c₁ := by have := Real.log_pos (by norm_num : (1:ℝ) < 2); positivity
  set A := c₁ * 82.6 * Real.exp (δ ^ 2 / 8) * (Real.exp (-(a / 2)) + Real.exp (-(b / 2))) with hA
  have hA0 : 0 ≤ A := by positivity
  set g : ℝ → ℝ := fun y => x ^ (-(1 / 2) : ℝ) * A * Real.exp (-(δ ^ 2 / 2) * y ^ 2) with hg
  have hgi : Integrable g := (integrable_exp_neg_mul_sq (by positivity)).const_mul _
  have hpt : ∀ y : ℝ, ‖hZeta (fun u => (gsm a b δ u : ℂ)) x (((-1 / 2 : ℝ) : ℂ) + y * I)‖ ≤ g y := by
    intro y
    set s : ℂ := ((-1 / 2 : ℝ) : ℂ) + y * I with hs
    have hsre : s.re = -1 / 2 := by simp [hs]
    have hsim : s.im = y := by simp [hs]
    have hs0 : s ≠ 0 := by intro h; rw [h] at hsre; norm_num at hsre
    rw [hZeta, norm_mul, norm_mul, norm_cpow_x hx, hsre, mellin_gsm hδ hab, Mg, norm_mul, norm_cexp_gauss]
    have hζ := norm_logDeriv_zeta_left y
    have hI := norm_intExp_le' (a := a) (b := b) hs0
    rw [hsre] at hI
    have hsn1 : 1 / 2 ≤ ‖s‖ := by
      have := Complex.abs_re_le_norm s; rw [hsre] at this; norm_num at this; linarith
    have hsn2 : |y| ≤ ‖s‖ := by have := Complex.abs_im_le_norm s; rwa [hsim] at this
    have hspos : 0 < ‖s‖ := by linarith
    have hratio : (3 + 37 + 2.6 * |y|) / ‖s‖ ≤ 82.6 := by
      rw [div_le_iff₀ hspos]; nlinarith [abs_nonneg y]
    have hgauss : Real.exp (δ ^ 2 * (s.re ^ 2 - s.im ^ 2) / 2) = Real.exp (δ ^ 2 / 8) * Real.exp (-(δ ^ 2 / 2) * y ^ 2) := by
      rw [hsre, hsim, ← Real.exp_add]; congr 1; ring
    rw [hgauss]
    have e1 : Real.exp (a * (-1 / 2)) = Real.exp (-(a / 2)) := by congr 1; ring
    have e2 : Real.exp (b * (-1 / 2)) = Real.exp (-(b / 2)) := by congr 1; ring
    rw [e1, e2] at hI
    have hxp : 0 ≤ x ^ (-1 / 2 : ℝ) := Real.rpow_nonneg hx.le _
    have e3 : x ^ (-1 / 2 : ℝ) = x ^ (-(1 / 2) : ℝ) := by norm_num
    calc ‖logDeriv riemannZeta s‖ * (Real.exp (δ ^ 2 / 8) * Real.exp (-(δ ^ 2 / 2) * y ^ 2) *
          ‖∫ w in b..a, cexp (s * w)‖ * x ^ (-1 / 2 : ℝ))
        ≤ (c₁ * (3 + 37 + 2.6 * |y|)) * (Real.exp (δ ^ 2 / 8) * Real.exp (-(δ ^ 2 / 2) * y ^ 2) *
          ((Real.exp (-(a / 2)) + Real.exp (-(b / 2))) / ‖s‖) * x ^ (-1 / 2 : ℝ)) := by
          gcongr
      _ = x ^ (-1 / 2 : ℝ) * (c₁ * ((3 + 37 + 2.6 * |y|) / ‖s‖) * Real.exp (δ ^ 2 / 8) *
          (Real.exp (-(a / 2)) + Real.exp (-(b / 2)))) * Real.exp (-(δ ^ 2 / 2) * y ^ 2) := by
          field_simp
      _ ≤ x ^ (-1 / 2 : ℝ) * A * Real.exp (-(δ ^ 2 / 2) * y ^ 2) := by
          rw [hA]; gcongr
      _ = g y := by rw [hg, e3]
  refine (norm_integral_le_of_norm_le hgi (Eventually.of_forall hpt)).trans (le_of_eq ?_)
  rw [hg, integral_const_mul, integral_gaussian]
  unfold Vg
  rw [← hc₁, ← hA]
  have : √(π / (δ ^ 2 / 2)) = √(2 * π) / δ := by
    rw [show π / (δ ^ 2 / 2) = (2 * π) / δ ^ 2 by field_simp, Real.sqrt_div' _ (by positivity),
      Real.sqrt_sq hδ.le]
  rw [this]; ring

theorem gsm_nonneg {a b δ : ℝ} (hδ : 0 < δ) (hab : b ≤ a) (u : ℝ) : 0 ≤ gsm a b δ u := by
  unfold gsm
  refine intervalIntegral.integral_nonneg ?_ fun z _ => gpdf_nonneg z
  apply div_le_div_of_nonneg_right _ hδ.le; linarith

theorem gsm_le_one {a b δ : ℝ} (hδ : 0 < δ) (hab : b ≤ a) (u : ℝ) : gsm a b δ u ≤ 1 := by
  unfold gsm
  rw [intervalIntegral.integral_of_le (div_le_div_of_nonneg_right (by linarith) hδ.le)]
  calc ∫ z in Ioc ((b - Real.log u) / δ) ((a - Real.log u) / δ), gpdf z ≤ ∫ z, gpdf z :=
        setIntegral_le_integral integrable_gpdf (Eventually.of_forall gpdf_nonneg)
    _ = 1 := integral_gpdf

theorem SsumG_one_ofReal (f : ℝ → ℝ) (x : ℝ) :
    SsumG (1 : DirichletCharacter ℂ 1) (fun u => (f u : ℂ)) x = ((∑' n : ℕ, Λ n * f (n / x) : ℝ) : ℂ) := by
  unfold SsumG
  rw [Complex.ofReal_tsum]
  congr 1; funext n
  rw [MulChar.one_apply (isUnit_of_subsingleton _)]
  push_cast; ring

end TernaryGoldbach.Explicit
