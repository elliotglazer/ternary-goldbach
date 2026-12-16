-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib.Analysis.MellinInversion
public import Submission.TernaryGoldbach.Explicit.RectResidue
public import Submission.TernaryGoldbach.Explicit.LogDerivL

set_option autoImplicit true

@[expose] public section


/-!
# Preparations for the explicit formula

Use Mellin inversion on the right vertical line to recover the prime sum.
The remaining estimates supply the analytic inputs for a primitive character.
-/

open Complex MeasureTheory Set Filter Asymptotics
open scoped Real Topology ArithmeticFunction.vonMangoldt Interval

namespace TernaryGoldbach.Explicit

theorem integrable_exp_neg_abs {c : ℝ} (hc : 0 < c) :
    Integrable (fun t : ℝ => Real.exp (-(c * |t|))) := by
  set K := max 1 (2 / c ^ 2) with hK
  refine (integrable_inv_one_add_sq.const_mul K).mono' (by fun_prop) (Eventually.of_forall fun t => ?_)
  rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
  have h1 := Real.quadratic_le_exp_of_nonneg (mul_nonneg hc.le (abs_nonneg t))
  have h2 : 1 + c ^ 2 * t ^ 2 / 2 ≤ Real.exp (c * |t|) := by
    have : (c * |t|) ^ 2 = c ^ 2 * t ^ 2 := by rw [mul_pow, sq_abs]
    nlinarith [mul_nonneg hc.le (abs_nonneg t)]
  have hK1 : 1 ≤ K := le_max_left _ _
  have hK2 : 2 / c ^ 2 ≤ K := le_max_right _ _
  have h3 : 1 + t ^ 2 ≤ K * (1 + c ^ 2 * t ^ 2 / 2) := by
    have : t ^ 2 ≤ K * (c ^ 2 * t ^ 2 / 2) := by
      have hc2 : 0 < c ^ 2 := by positivity
      calc t ^ 2 = (2 / c ^ 2) * (c ^ 2 * t ^ 2 / 2) := by field_simp
        _ ≤ K * (c ^ 2 * t ^ 2 / 2) := mul_le_mul_of_nonneg_right hK2 (by positivity)
    nlinarith
  rw [Real.exp_neg, inv_eq_one_div, ← div_eq_mul_inv,
    div_le_div_iff₀ (Real.exp_pos _) (by positivity), one_mul]
  nlinarith [Real.exp_pos (c * |t|)]

/-- **Admissible smoothings**: `φ` continuous on `(0, ∞)`, Mellin-convergent at `3/2`, `M = mellin φ` holomorphic on
`ℜs > −1`, and `|M(s)| ≤ K e^{−c|ℑs|}` (`c > 0`) on `−1/2 ≤ ℜs ≤ 3/2`. -/
structure GoodSmoothing (φ : ℝ → ℂ) (K c : ℝ) : Prop where
  continuousAt : ∀ y : ℝ, 0 < y → ContinuousAt φ y
  conv : MellinConvergent φ ((3 / 2 : ℝ) : ℂ)
  diff : ∀ s : ℂ, -1 < s.re → DifferentiableAt ℂ (mellin φ) s
  c_pos : 0 < c
  strip : ∀ s : ℂ, -1 / 2 ≤ s.re → s.re ≤ 3 / 2 → ‖mellin φ s‖ ≤ K * Real.exp (-(c * |s.im|))

theorem GoodSmoothing.K_nonneg {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) : 0 ≤ K := by
  have := hφ.strip 0 (by norm_num) (by norm_num)
  have hp : 0 < Real.exp (-(c * |(0:ℂ).im|)) := Real.exp_pos _
  by_contra hneg; push Not at hneg
  have : K * Real.exp (-(c * |(0:ℂ).im|)) < 0 := mul_neg_of_neg_of_pos hneg hp
  linarith [norm_nonneg (mellin φ 0)]

theorem GoodSmoothing.continuous_line {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {σ : ℝ}
    (hσ : -1 < σ) : Continuous fun t : ℝ => mellin φ ((σ : ℂ) + t * I) :=
  continuous_iff_continuousAt.2 fun t =>
    ((hφ.diff _ (by simpa using hσ)).continuousAt).comp (by fun_prop)

theorem GoodSmoothing.integrable_line {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {σ : ℝ}
    (h1 : -1 / 2 ≤ σ) (h2 : σ ≤ 3 / 2) : Integrable fun t : ℝ => mellin φ ((σ : ℂ) + t * I) := by
  refine ((integrable_exp_neg_abs hφ.c_pos).const_mul K).mono'
    (hφ.continuous_line (by linarith)).aestronglyMeasurable (Eventually.of_forall fun t => ?_)
  have := hφ.strip ((σ : ℂ) + t * I) (by simpa using h1) (by simpa using h2)
  simpa using this

/-- Mellin inversion on `ℜs = 3/2`. -/
theorem GoodSmoothing.eq_mellinInv {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {y : ℝ}
    (hy : 0 < y) :
    φ y = (1 / (2 * π)) • ∫ t : ℝ, (y : ℂ) ^ (-(((3 / 2 : ℝ) : ℂ) + t * I)) •
      mellin φ (((3 / 2 : ℝ) : ℂ) + t * I) := by
  have hvert : Complex.VerticalIntegrable (mellin φ) (3 / 2) := by
    rw [Complex.VerticalIntegrable]
    exact hφ.integrable_line (σ := 3 / 2) (by norm_num) le_rfl
  have h := mellinInv_mellin_eq (3 / 2) φ hy hφ.conv hvert (hφ.continuousAt y hy)
  rw [← h, mellinInv]

/-- `S_χ(φ, x) = Σ_n Λ(n) χ(n) φ(n/x)`. -/
noncomputable def SsumG {N : ℕ} (χ : DirichletCharacter ℂ N) (φ : ℝ → ℂ) (x : ℝ) : ℂ :=
  ∑' n : ℕ, (Λ n : ℂ) * χ n * φ (n / x)

/-- `−L'/L(s) M(s) x^s`. -/
noncomputable def Fline {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (φ : ℝ → ℂ) (x : ℝ) (s : ℂ) : ℂ :=
  -(deriv χ.LFunction s / χ.LFunction s) * mellin φ s * (x : ℂ) ^ s

theorem norm_ratio_cpow {n : ℕ} (hn : 0 < n) {x : ℝ} (hx : 0 < x) (t : ℝ) :
    ‖(((n : ℝ) / x : ℝ) : ℂ) ^ (-(((3 / 2 : ℝ) : ℂ) + t * I))‖ = ((n : ℝ) / x) ^ (-(3 / 2 : ℝ)) := by
  rw [Complex.norm_cpow_eq_rpow_re_of_pos (by positivity)]
  simp

/-- The integrand of the `n`-th term on `ℜs = 3/2`. -/
noncomputable def Fterm (φ : ℝ → ℂ) (x : ℝ) (n : ℕ) (t : ℝ) : ℂ :=
  (((n : ℝ) / x : ℝ) : ℂ) ^ (-(((3 / 2 : ℝ) : ℂ) + t * I)) * mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)

theorem eq_integral_Fterm {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {x : ℝ} (hx : 0 < x)
    {n : ℕ} (hn : 0 < n) : φ (n / x) = (1 / (2 * π) : ℂ) * ∫ t, Fterm φ x n t := by
  rw [hφ.eq_mellinInv (by positivity : (0:ℝ) < n / x), Complex.real_smul]
  congr 1
  push_cast; ring

theorem integrable_Fterm {φ : ℝ → ℂ} {K c : ℝ} (hφ : GoodSmoothing φ K c) {x : ℝ} (hx : 0 < x)
    {n : ℕ} (hn : 0 < n) : Integrable (Fterm φ x n) := by
  have hGi := hφ.integrable_line (σ := 3 / 2) (by norm_num) le_rfl
  have hGc := hφ.continuous_line (σ := 3 / 2) (by norm_num)
  refine (hGi.norm.const_mul (((n : ℝ) / x) ^ (-(3 / 2 : ℝ)))).mono' ?_ (Eventually.of_forall fun t => ?_)
  · refine (Continuous.mul ?_ hGc).aestronglyMeasurable
    refine continuous_iff_continuousAt.2 fun t => ?_
    exact (continuousAt_const_cpow (Complex.ofReal_ne_zero.2
      (by positivity : (0:ℝ) < n / x).ne')).comp (by fun_prop)
  · rw [Fterm, norm_mul, norm_ratio_cpow hn hx]

theorem integral_norm_Fterm (φ : ℝ → ℂ) {x : ℝ} (hx : 0 < x) {n : ℕ} (hn : 0 < n) :
    ∫ t, ‖Fterm φ x n t‖ = ((n : ℝ) ^ (-(3 / 2 : ℝ)) * x ^ (3 / 2 : ℝ)) *
      ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖ := by
  have e : ∀ t, ‖Fterm φ x n t‖ = ((n : ℝ) ^ (-(3 / 2 : ℝ)) * x ^ (3 / 2 : ℝ)) *
      ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖ := by
    intro t
    rw [Fterm, norm_mul, norm_ratio_cpow hn hx, Real.div_rpow (Nat.cast_nonneg n) hx.le,
      Real.rpow_neg hx.le, div_inv_eq_mul]
  simp_rw [e]
  rw [integral_const_mul]

/-- `Σ_n Λ(n)χ(n) (n/x)^{−s} = x^s (−L'/L)(s)` on `ℜs = 3/2`. -/
theorem tsum_Fterm_eq {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (φ : ℝ → ℂ) {x : ℝ}
    (hx : 0 < x) (t : ℝ) : ∑' n : ℕ, (Λ n : ℂ) * χ n * Fterm φ x n t =
      Fline χ φ x (((3 / 2 : ℝ) : ℂ) + t * I) := by
  set s : ℂ := ((3 / 2 : ℝ) : ℂ) + t * I with hs
  have hs1 : 1 < s.re := by simp [hs]; norm_num
  have hL := DirichletCharacter.LSeries_twist_vonMangoldt_eq χ hs1
  rw [← DirichletCharacter.LFunction_eq_LSeries χ hs1,
    ← DirichletCharacter.deriv_LFunction_eq_deriv_LSeries χ hs1] at hL
  rw [neg_div] at hL
  rw [Fline, ← hL, LSeries, mul_assoc, ← tsum_mul_right]
  congr 1
  ext n
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp
  · rw [LSeries.term_of_ne_zero hn.ne', Fterm, ← hs, Complex.ofReal_div,
      Complex.div_cpow_ofReal_nonneg (Nat.cast_nonneg n) hx.le, Complex.cpow_neg, Complex.cpow_neg]
    have hn0 : ((n : ℝ) : ℂ) ^ s ≠ 0 := by
      rw [Complex.cpow_ne_zero_iff]; left; exact_mod_cast hn.ne'
    have hx0 : ((x : ℝ) : ℂ) ^ s ≠ 0 := by
      rw [Complex.cpow_ne_zero_iff]; left; exact_mod_cast hx.ne'
    simp only [Pi.mul_apply, Complex.ofReal_natCast] at hn0 ⊢
    field_simp

/-- **Part A**: `S = (1/2π) ∫ (−L'/L)(3/2+it) M(3/2+it) x^{3/2+it} dt`. -/
theorem SsumG_eq_line {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) {φ : ℝ → ℂ} {K c : ℝ}
    (hφ : GoodSmoothing φ K c) {x : ℝ} (hx : 0 < x) :
    SsumG χ φ x = (1 / (2 * π) : ℂ) * ∫ t : ℝ, Fline χ φ x (((3 / 2 : ℝ) : ℂ) + t * I) := by
  set F : ℕ → ℝ → ℂ := fun n t => (Λ n : ℂ) * χ n * Fterm φ x n t with hF
  have hterm : ∀ n : ℕ, (Λ n : ℂ) * χ n * φ (n / x) = (1 / (2 * π) : ℂ) * ∫ t, F n t := by
    intro n
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp [hF]
    · rw [eq_integral_Fterm hφ hx hn, hF]
      simp only
      rw [integral_const_mul]; ring
  have hFi : ∀ n, Integrable (F n) := by
    intro n
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · have : F 0 = fun _ => 0 := by ext t; simp [hF]
      rw [this]; exact integrable_zero _ _ _
    · exact (integrable_Fterm hφ hx hn).const_mul _
  have hFs : Summable fun n => ∫ t, ‖F n t‖ := by
    have hΛ := ArithmeticFunction.LSeriesSummable_vonMangoldt (s := ((3 / 2 : ℝ) : ℂ)) (by norm_num)
    have hΛ' : Summable fun n : ℕ => Λ n * (n : ℝ) ^ (-(3 / 2 : ℝ)) := by
      refine hΛ.norm.congr fun n => ?_
      rw [LSeries.norm_term_eq]
      split_ifs with h0
      · simp [h0]
      · rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg,
          Real.rpow_neg (Nat.cast_nonneg n), div_eq_mul_inv]
        simp
    refine (hΛ'.mul_right (x ^ (3 / 2 : ℝ) * ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖)).of_nonneg_of_le
      (fun n => integral_nonneg fun t => norm_nonneg _) fun n => ?_
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp [hF]
    · have e : ∀ t, ‖F n t‖ = (Λ n * ‖χ n‖) * ‖Fterm φ x n t‖ := by
        intro t
        rw [hF]; simp only [norm_mul, Complex.norm_real, Real.norm_eq_abs,
          abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg]
      simp_rw [e]
      rw [integral_const_mul, integral_norm_Fterm φ hx hn]
      have hχ : ‖χ n‖ ≤ 1 := DirichletCharacter.norm_le_one _ _
      have hG0 : 0 ≤ ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖ :=
        integral_nonneg fun t => norm_nonneg _
      have hΛ0 := ArithmeticFunction.vonMangoldt_nonneg (n := n)
      have hn0 : 0 ≤ (n : ℝ) ^ (-(3 / 2 : ℝ)) * x ^ (3 / 2 : ℝ) := by positivity
      calc Λ n * ‖χ n‖ * ((n : ℝ) ^ (-(3 / 2 : ℝ)) * x ^ (3 / 2 : ℝ) *
            ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖)
          ≤ Λ n * 1 * ((n : ℝ) ^ (-(3 / 2 : ℝ)) * x ^ (3 / 2 : ℝ) *
            ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖) := by gcongr
        _ = Λ n * (n : ℝ) ^ (-(3 / 2 : ℝ)) * (x ^ (3 / 2 : ℝ) *
            ∫ t : ℝ, ‖mellin φ (((3 / 2 : ℝ) : ℂ) + t * I)‖) := by ring
  rw [SsumG, tsum_congr hterm, tsum_mul_left, integral_tsum_of_summable_integral_norm hFi hFs]
  congr 1
  refine integral_congr_ae (Eventually.of_forall fun t => ?_)
  exact tsum_Fterm_eq χ φ hx t

/-! ## The primitive character in the strip and the rectangle of zeros -/

theorem gammaFactor_ne_zero_strip {N : ℕ} (χ : DirichletCharacter ℂ N) {z : ℂ} (h1 : -1 < z.re)
    (h2 : z.re < 0) : DirichletCharacter.gammaFactor χ z ≠ 0 := by
  rcases χ.even_or_odd with he | ho
  · rw [he.gammaFactor_def, Ne, Gammaℝ_eq_zero_iff]
    rintro ⟨n, hn⟩
    have := congrArg Complex.re hn
    simp at this
    rcases Nat.eq_zero_or_pos n with rfl | hpos
    · simp at this; linarith
    · have : (1:ℝ) ≤ n := by exact_mod_cast hpos
      linarith
  · rw [ho.gammaFactor_def, Ne, Gammaℝ_eq_zero_iff]
    rintro ⟨n, hn⟩
    have := congrArg Complex.re hn
    simp at this
    rcases Nat.eq_zero_or_pos n with rfl | hpos
    · simp at this; linarith
    · have : (1:ℝ) ≤ n := by exact_mod_cast hpos
      linarith

/-- **`L(z, χ) ≠ 0` for `−1 < ℜz < 0`** (`χ` primitive, `≠ 1`): the functional equation, with no
pole of the gamma factor there. -/
theorem LFunction_ne_zero_strip {N : ℕ} [NeZero N] {χ : DirichletCharacter ℂ N} (hχ : χ.IsPrimitive)
    (hχ1 : χ ≠ 1) {z : ℂ} (h1 : -1 < z.re) (h2 : z.re < 0) : χ.LFunction z ≠ 0 := by
  have hN : N ≠ 1 := by
    rintro rfl; exact hχ1 (Subsingleton.elim _ _)
  set s := 1 - z with hs
  have hz : z = 1 - s := by rw [hs]; ring
  have hsre : 1 < s.re := by simp [hs]; linarith
  have hχi : χ⁻¹ ≠ 1 := fun h => hχ1 (inv_eq_one.1 h)
  have hGs0 : DirichletCharacter.gammaFactor χ⁻¹ s ≠ 0 := by
    rcases χ⁻¹.even_or_odd with he | ho
    · rw [he.gammaFactor_def]; exact Gammaℝ_ne_zero_of_re_pos (by linarith)
    · rw [ho.gammaFactor_def]; exact Gammaℝ_ne_zero_of_re_pos (by simp; linarith)
  have hΛ : DirichletCharacter.completedLFunction χ⁻¹ s =
      DirichletCharacter.gammaFactor χ⁻¹ s * χ⁻¹.LFunction s := by
    rw [DirichletCharacter.LFunction_eq_completed_div_gammaFactor χ⁻¹ s (Or.inr hN)]
    field_simp
  have hL : χ.LFunction z = (N : ℂ) ^ (s - 1 / 2) * DirichletCharacter.rootNumber χ *
      (DirichletCharacter.gammaFactor χ⁻¹ s * χ⁻¹.LFunction s) /
        DirichletCharacter.gammaFactor χ (1 - s) := by
    rw [DirichletCharacter.LFunction_eq_completed_div_gammaFactor χ z (Or.inr hN), hz,
      hχ.completedLFunction_one_sub s, hΛ]
  rw [hL]
  have hNp : (N : ℂ) ^ (s - 1 / 2) ≠ 0 := by
    rw [Complex.cpow_ne_zero_iff]; left; exact_mod_cast NeZero.ne N
  have hε : DirichletCharacter.rootNumber χ ≠ 0 := by
    intro h; have := norm_rootNumber hχ; rw [h, norm_zero] at this; exact zero_ne_one this
  have hLs : χ⁻¹.LFunction s ≠ 0 :=
    DirichletCharacter.LFunction_ne_zero_of_one_le_re χ⁻¹ (Or.inl hχi) hsre.le
  have hG1 : DirichletCharacter.gammaFactor χ (1 - s) ≠ 0 := by
    rw [← hz]; exact gammaFactor_ne_zero_strip χ h1 h2
  exact div_ne_zero (mul_ne_zero (mul_ne_zero hNp hε) (mul_ne_zero hGs0 hLs)) hG1

/-- The rectangle `[−1/2, 3/2] × [−T, T]`: corners. -/
noncomputable def zT (T : ℝ) : ℂ := ((-1 / 2 : ℝ) : ℂ) + (-T : ℝ) * I
noncomputable def wT (T : ℝ) : ℂ := ((3 / 2 : ℝ) : ℂ) + (T : ℝ) * I

@[simp] theorem zT_re (T : ℝ) : (zT T).re = -1 / 2 := by simp [zT]
@[simp] theorem zT_im (T : ℝ) : (zT T).im = -T := by simp [zT]
@[simp] theorem wT_re (T : ℝ) : (wT T).re = 3 / 2 := by simp [wT]
@[simp] theorem wT_im (T : ℝ) : (wT T).im = T := by simp [wT]

/-- The radius used for the factorization: `R_T = 2(T + 3)`. -/
noncomputable def RT (T : ℝ) : ℝ := 2 * (T + 3)

/-- The zeros strictly inside the rectangle `[−1/2, 3/2] × [−T, T]`, with multiplicity. -/
noncomputable def zerosRect {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (T : ℝ) : Finset ℂ :=
  (zerosIn χ.LFunction 2 (RT T) (RT T / 2)).filter
    (fun u => (zT T).re < u.re ∧ u.re < (wT T).re ∧ (zT T).im < u.im ∧ u.im < (wT T).im)

noncomputable def multRect {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (T : ℝ) (u : ℂ) : ℕ :=
  (divB χ.LFunction 2 (RT T) u).toNat

/-! ## Existence of separated points -/

/-- In `[k, k+1]` there is a point at distance `≥ 1/(2M+2)` from each of `M` given reals. -/
theorem exists_far_point (A : Finset ℝ) (k : ℝ) :
    ∃ T ∈ Icc k (k + 1), ∀ a ∈ A, 1 / (2 * (A.card : ℝ) + 2) ≤ |T - a| := by
  set δ := 1 / (2 * (A.card : ℝ) + 2) with hδ
  have hδ0 : 0 < δ := by positivity
  by_contra hcon
  push Not at hcon
  have hsub : Icc k (k + 1) ⊆ ⋃ a ∈ A, Ioo (a - δ) (a + δ) := by
    intro T hT
    obtain ⟨a, ha, h⟩ := hcon T hT
    rw [Set.mem_iUnion₂]
    refine ⟨a, ha, ?_⟩
    rw [abs_lt] at h
    exact ⟨by linarith [h.1], by linarith [h.2]⟩
  have h1 := MeasureTheory.measure_mono (μ := volume) hsub
  have h2 := MeasureTheory.measure_biUnion_finset_le (μ := volume) A fun a => Ioo (a - δ) (a + δ)
  simp only [Real.volume_Icc, Real.volume_Ioo, add_sub_cancel_left] at h1 h2
  have h3 : ∑ a ∈ A, ENNReal.ofReal (a + δ - (a - δ)) = A.card * ENNReal.ofReal (2 * δ) := by
    have e : ∀ a ∈ A, ENNReal.ofReal (a + δ - (a - δ)) = ENNReal.ofReal (2 * δ) := fun a _ => by
      congr 1; ring
    rw [Finset.sum_congr rfl e]; simp
  rw [h3] at h2
  have h4 := h1.trans h2
  have hlt : (A.card : ENNReal) * ENNReal.ofReal (2 * δ) < ENNReal.ofReal 1 := by
    rw [← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (by positivity)]
    refine (ENNReal.ofReal_lt_ofReal_iff (by norm_num)).2 ?_
    rw [hδ]
    have : (0:ℝ) < 2 * (A.card : ℝ) + 2 := by positivity
    rw [show (A.card : ℝ) * (2 * (1 / (2 * (A.card : ℝ) + 2))) = 2 * A.card / (2 * A.card + 2) by
      field_simp]
    rw [div_lt_one this]; linarith
  exact absurd h4 (not_le.2 hlt)

/-! ## Divisor bookkeeping for entire functions -/

theorem divB_eq_of_mem {f : ℂ → ℂ} (hf : Differentiable ℂ f) {c c' u : ℂ} {R R' : ℝ}
    (hu : u ∈ Metric.closedBall c R) (hu' : u ∈ Metric.closedBall c' R') :
    divB f c R u = divB f c' R' u := by
  rw [divB, divB, MeromorphicOn.AnalyticOnNhd.divisor_apply
      (fun z _ => hf.analyticAt z : AnalyticOnNhd ℂ f (Metric.closedBall c R)) hu,
    MeromorphicOn.AnalyticOnNhd.divisor_apply
      (fun z _ => hf.analyticAt z : AnalyticOnNhd ℂ f (Metric.closedBall c' R')) hu']

/-- `Σ_{u ∈ zerosIn f c R r} m_u ≤ Σᶠ divisor(closedBall c |r|)` (for `r ≤ R`). -/
theorem sum_zerosIn_le {f : ℂ → ℂ} (hf : Differentiable ℂ f) {c : ℂ} {R r : ℝ} (hr : 0 < r)
    (hrR : r ≤ R) :
    ((∑ u ∈ zerosIn f c R r, (divB f c R u).toNat : ℕ) : ℝ) ≤
      ((∑ᶠ u, MeromorphicOn.divisor f (Metric.closedBall c |r|) u : ℤ) : ℝ) := by
  set D := MeromorphicOn.divisor f (Metric.closedBall c |r|)
  have hfa : AnalyticOnNhd ℂ f (Metric.closedBall c |r|) := fun z _ => hf.analyticAt z
  have hDnn : ∀ u, 0 ≤ D u := fun u => (MeromorphicOn.AnalyticOnNhd.divisor_nonneg hfa) u
  have hfin : D.support.Finite := D.finiteSupport (isCompact_closedBall c |r|)
  have hS : zerosIn f c R r ⊆ hfin.toFinset := by
    intro u hu
    obtain ⟨hur, hu0⟩ := mem_zerosIn hu
    have hu1 : u ∈ Metric.closedBall c R := by
      rw [Metric.mem_closedBall, dist_eq_norm]; linarith
    have hu2 : u ∈ Metric.closedBall c |r| := by
      rw [Metric.mem_closedBall, dist_eq_norm, abs_of_pos hr]; linarith
    rw [Set.Finite.mem_toFinset, Function.mem_support]
    rw [divB_eq_of_mem hf hu1 hu2] at hu0
    exact hu0
  rw [finsum_eq_sum_of_support_subset _ (s := hfin.toFinset) (by simp)]
  push_cast
  have e : ∀ u ∈ zerosIn f c R r, ((divB f c R u).toNat : ℝ) = (D u : ℝ) := by
    intro u hu
    obtain ⟨hur, -⟩ := mem_zerosIn hu
    have hu1 : u ∈ Metric.closedBall c R := by
      rw [Metric.mem_closedBall, dist_eq_norm]; linarith
    have hu2 : u ∈ Metric.closedBall c |r| := by
      rw [Metric.mem_closedBall, dist_eq_norm, abs_of_pos hr]; linarith
    rw [divB_eq_of_mem hf hu1 hu2]
    have := hDnn u
    exact_mod_cast Int.toNat_of_nonneg this
  rw [Finset.sum_congr rfl e]
  exact Finset.sum_le_sum_of_subset_of_nonneg hS fun u _ _ => by exact_mod_cast hDnn u

theorem BT_mono {N : ℕ} [NeZero N] {T T' : ℝ} (h : |T| ≤ |T'|) : BT N T ≤ BT N T' := by
  unfold BT
  have hN : (0:ℝ) ≤ 512 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) := by positivity
  refine mul_le_mul (mul_le_mul_of_nonneg_left (by linarith) hN)
    (Real.exp_le_exp.2 (by nlinarith [Real.pi_pos])) (Real.exp_pos _).le (by positivity)

theorem card_zerosIn_le {f : ℂ → ℂ} {c : ℂ} {R r : ℝ} (hf : Differentiable ℂ f) :
    ((zerosIn f c R r).card : ℝ) ≤ ((∑ u ∈ zerosIn f c R r, (divB f c R u).toNat : ℕ) : ℝ) := by
  have hfa : AnalyticOnNhd ℂ f (Metric.closedBall c R) := fun z _ => hf.analyticAt z
  have hDnn := MeromorphicOn.AnalyticOnNhd.divisor_nonneg hfa
  rw [Finset.card_eq_sum_ones]
  push_cast
  refine Finset.sum_le_sum fun u hu => ?_
  have h0 := (mem_zerosIn hu).2
  have hnn : 0 ≤ divB f c R u := hDnn u
  have : 1 ≤ (divB f c R u).toNat := by omega
  exact_mod_cast this

/-! ## Constants and vertical line estimates -/

/-- `h(s) = L'/L(s) M(s) x^s` (the integrand of the residue theorem). -/
noncomputable def hIntG {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (φ : ℝ → ℂ) (x : ℝ) (s : ℂ) : ℂ :=
  logDeriv χ.LFunction s * (mellin φ s * (x : ℂ) ^ s)

theorem hIntG_eq_neg_Fline {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (φ : ℝ → ℂ) (x : ℝ) (s : ℂ) :
    hIntG χ φ x s = -Fline χ φ x s := by
  rw [hIntG, Fline, logDeriv_apply]; ring

/-- `C₃ = Σ Λ(n) n^{−3/2}`. -/
noncomputable def C3 : ℝ := ∑' n : ℕ, Λ n * (n : ℝ) ^ (-(3 / 2 : ℝ))

theorem summable_C3 : Summable fun n : ℕ => Λ n * (n : ℝ) ^ (-(3 / 2 : ℝ)) := by
  have hΛ := ArithmeticFunction.LSeriesSummable_vonMangoldt (s := ((3 / 2 : ℝ) : ℂ)) (by norm_num)
  refine hΛ.norm.congr fun n => ?_
  rw [LSeries.norm_term_eq]
  split_ifs with h0
  · simp [h0]
  · rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg,
      Real.rpow_neg (Nat.cast_nonneg n), div_eq_mul_inv]
    simp

/-- `|L'/L(3/2 + iy)| ≤ C₃`. -/
theorem norm_logDeriv_L_right {N : ℕ} [NeZero N] (χ : DirichletCharacter ℂ N) (y : ℝ) :
    ‖logDeriv χ.LFunction (((3 / 2 : ℝ) : ℂ) + y * I)‖ ≤ C3 := by
  set s : ℂ := ((3 / 2 : ℝ) : ℂ) + y * I with hs
  have hs1 : 1 < s.re := by simp [hs]; norm_num
  have hL := DirichletCharacter.LSeries_twist_vonMangoldt_eq χ hs1
  rw [← DirichletCharacter.LFunction_eq_LSeries χ hs1,
    ← DirichletCharacter.deriv_LFunction_eq_deriv_LSeries χ hs1] at hL
  have e : logDeriv χ.LFunction s = -LSeries ((fun n : ℕ => χ n) * fun n : ℕ => (Λ n : ℂ)) s := by
    rw [hL, logDeriv_apply]; ring
  rw [e, norm_neg]
  have hsum := DirichletCharacter.LSeriesSummable_twist_vonMangoldt χ hs1
  refine (norm_tsum_le_tsum_norm hsum.norm).trans ?_
  refine hsum.norm.tsum_le_tsum (fun n => ?_) summable_C3
  rw [LSeries.norm_term_eq]
  split_ifs with h0
  · simp [h0]
  · have hsre : s.re = 3 / 2 := by simp [hs]
    rw [hsre, Pi.mul_apply, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg, Real.rpow_neg (Nat.cast_nonneg n),
      div_eq_mul_inv]
    have := DirichletCharacter.norm_le_one χ n
    have hp : 0 ≤ ((n : ℝ) ^ (3 / 2 : ℝ))⁻¹ := by positivity
    have hΛ := ArithmeticFunction.vonMangoldt_nonneg (n := n)
    calc ‖χ n‖ * Λ n * ((n : ℝ) ^ (3 / 2 : ℝ))⁻¹ ≤ 1 * Λ n * ((n : ℝ) ^ (3 / 2 : ℝ))⁻¹ := by gcongr
      _ = Λ n * ((n : ℝ) ^ (3 / 2 : ℝ))⁻¹ := by ring

theorem norm_cpow_x {x : ℝ} (hx : 0 < x) (s : ℂ) : ‖(x : ℂ) ^ s‖ = x ^ s.re :=
  Complex.norm_cpow_eq_rpow_re_of_pos hx s

/-- `D_N = log(512 q⁹ (q + 1)/0.355)`. -/
noncomputable def DN (N : ℕ) : ℝ := Real.log (512 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) / 0.355)

/-- `log(B_T/0.355) ≤ D_N + 37 + 2.6|T|`. -/
theorem LB_le_linear {N : ℕ} [NeZero N] (T : ℝ) :
    Real.log (BT N T / 0.355) ≤ DN N + 37 + 2.6 * |T| := by
  have hN1 : (1:ℝ) ≤ N := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)
  have hC : 0 < 512 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) / 0.355 := by positivity
  have e : BT N T / 0.355 = (512 * (N : ℝ) ^ 9 * ((N : ℝ) + 1) / 0.355) * (|T| + 22) *
      Real.exp (π * (|T| + 10) / 2) := by
    unfold BT; ring
  rw [e, Real.log_mul (by positivity) (Real.exp_pos _).ne', Real.log_mul hC.ne' (by positivity),
    Real.log_exp, ← DN]
  have h1 : Real.log (|T| + 22) ≤ |T| + 21 := by
    have := Real.log_le_sub_one_of_pos (show 0 < |T| + 22 by positivity); linarith
  have h2 : π * (|T| + 10) / 2 ≤ 1.6 * (|T| + 10) := by
    have := Real.pi_lt_d2; nlinarith [abs_nonneg T]
  linarith

theorem DN_nonneg (N : ℕ) [NeZero N] : 0 ≤ DN N := by
  have hN1 : (1:ℝ) ≤ N := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne N)
  have h9 : (1:ℝ) ≤ (N : ℝ) ^ 9 := one_le_pow₀ hN1
  apply Real.log_nonneg
  rw [le_div_iff₀ (by norm_num)]
  nlinarith

theorem rpow_le_of_mem {x σ : ℝ} (hx : 0 < x) (h1 : -1 / 2 ≤ σ) (h2 : σ ≤ 3 / 2) :
    x ^ σ ≤ x ^ (3 / 2 : ℝ) + x ^ (-1 / 2 : ℝ) := by
  rcases le_total 1 x with h | h
  · have := Real.rpow_le_rpow_of_exponent_le h h2
    have := Real.rpow_nonneg hx.le (-1 / 2 : ℝ); linarith
  · have := Real.rpow_le_rpow_of_exponent_ge hx h h1
    have := Real.rpow_nonneg hx.le (3 / 2 : ℝ); linarith

end TernaryGoldbach.Explicit
