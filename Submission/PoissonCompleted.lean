-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.ExplicitFormula

set_option autoImplicit true

@[expose] public section

/-!
# The completed Dirichlet L-function on the square

The recurrence for the real gamma factor allows one formula on both
horizontal edges, even where the real part lies just to the left of zero.
The only reflection used is for the part strictly left of the good strip.
-/

open Complex Set Metric Filter TernaryGoldbach.Explicit
open scoped Real Topology ArithmeticFunction.vonMangoldt

noncomputable section
namespace GoldbachEnergy.Poisson

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

/-- A local factorization by a nonvanishing analytic factor preserves order. -/
theorem order_of_factor {f g a : ℂ → ℂ} {u : ℂ}
    (he : f =ᶠ[𝓝 u] a * g) (ha : AnalyticAt ℂ a u) (hane : a u ≠ 0)
    (hg : AnalyticAt ℂ g u) : analyticOrderAt f u = analyticOrderAt g u := by
  rw [analyticOrderAt_congr he, analyticOrderAt_mul ha hg,
    ha.analyticOrderAt_eq_zero.mpr hane, zero_add]

theorem gamma_differentiable {s : ℂ} (hs : 0 < s.re) : DifferentiableAt ℂ Gammaℝ s := by
  have hm : ∀ m : ℕ, s / 2 ≠ -(m : ℂ) := by
    intro m h
    have := congrArg Complex.re h
    simp at this
    have : (0:ℝ) ≤ m := Nat.cast_nonneg m
    linarith
  have e : Gammaℝ = fun w : ℂ => (π : ℂ) ^ (-w / 2) * Complex.Gamma (w / 2) := by
    ext w; rw [Gammaℝ]
  rw [e]
  have hpi : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  refine (DifferentiableAt.const_cpow (by fun_prop) (Or.inl hpi)).mul ?_
  exact (differentiableAt_Gamma _ hm).comp s (by fun_prop)

theorem gamma_analytic {s : ℂ} (hs : 0 < s.re) : AnalyticAt ℂ Gammaℝ s := by
  have hd : DifferentiableOn ℂ Gammaℝ {z : ℂ | 0 < z.re} :=
    fun _ hu => (gamma_differentiable hu).differentiableWithinAt
  exact hd.analyticAt ((isOpen_lt continuous_const Complex.continuous_re).mem_nhds hs)

theorem right_logDeriv (χ : DirichletCharacter ℂ q) {s : ℂ} (hs : 3/2 ≤ s.re) :
    ‖logDeriv χ.LFunction s‖ ≤ C3 := by
  have hs1 : 1 < s.re := by linarith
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
  · rw [Pi.mul_apply, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg ArithmeticFunction.vonMangoldt_nonneg, Real.rpow_neg (Nat.cast_nonneg n),
      div_eq_mul_inv]
    have hχ := DirichletCharacter.norm_le_one χ n
    have hn : (1:ℝ) ≤ n := by exact_mod_cast Nat.one_le_iff_ne_zero.2 h0
    have hp : 0 < (n:ℝ) ^ (3/2:ℝ) := by positivity
    have hΛ := ArithmeticFunction.vonMangoldt_nonneg (n := n)
    exact mul_le_mul (by simpa only [one_mul] using mul_le_mul_of_nonneg_right hχ hΛ)
      (inv_anti₀ hp (Real.rpow_le_rpow_of_exponent_le hn hs)) (by positivity) hΛ

omit [NeZero q] in
theorem parity_shift (χ : DirichletCharacter ℂ q) :
    ∃ a : ℝ, a ∈ Icc (0:ℝ) 1 ∧ ∀ s : ℂ, χ.gammaFactor s = Gammaℝ (s+a) := by
  rcases χ.even_or_odd with he | ho
  · exact ⟨0,by simp,fun s => by simp [he.gammaFactor_def]⟩
  · exact ⟨1,by simp,fun s => by simp [ho.gammaFactor_def]⟩

private theorem level_ne_one (hχ : χ ≠ 1) : q ≠ 1 := by
  rintro rfl
  exact hχ (Subsingleton.elim _ _)

theorem completed_eq (hχ : χ ≠ 1) {s : ℂ} (hG : χ.gammaFactor s ≠ 0) :
    χ.completedLFunction s = χ.gammaFactor s * χ.LFunction s := by
  rw [DirichletCharacter.LFunction_eq_completed_div_gammaFactor χ s (Or.inr (level_ne_one hχ))]
  field_simp

theorem completed_order (hχ : χ ≠ 1) (u : ℂ) (hu : u.re = 1/2) :
    analyticOrderAt χ.completedLFunction u = analyticOrderAt χ.LFunction u := by
  obtain ⟨a,ha,hpar⟩ := parity_shift χ
  have hpos : 0 < (u+a).re := by rw [Complex.add_re, Complex.ofReal_re]; linarith [ha.1]
  apply order_of_factor (a := fun s : ℂ => Gammaℝ (s+a)) _ _ (Gammaℝ_ne_zero_of_re_pos hpos)
    ((DirichletCharacter.differentiable_LFunction hχ).analyticAt u)
  · have hU : {s : ℂ | 0 < s.re} ∈ 𝓝 u :=
      (isOpen_lt continuous_const continuous_re).mem_nhds (by change 0 < u.re; linarith)
    filter_upwards [hU] with x hx
    change 0 < x.re at hx
    have hG : χ.gammaFactor x ≠ 0 := by
      rw [hpar]; exact Gammaℝ_ne_zero_of_re_pos (by simp; linarith [ha.1])
    rw [Pi.mul_apply, completed_eq hχ hG, hpar]
  · exact AnalyticAt.comp (f := fun t : ℂ => t+a) (x := u)
      (g := Gammaℝ) (gamma_analytic hpos) (analyticAt_id.add analyticAt_const)

theorem completed_right_ne (hχ : χ ≠ 1) {s : ℂ} (hs : 1 ≤ s.re) :
    χ.completedLFunction s ≠ 0 := by
  obtain ⟨a,ha,hpar⟩ := parity_shift χ
  have hG : χ.gammaFactor s ≠ 0 := by
    rw [hpar]; exact Gammaℝ_ne_zero_of_re_pos (by simp; linarith [ha.1])
  rw [completed_eq hχ hG]
  exact mul_ne_zero hG (DirichletCharacter.LFunction_ne_zero_of_one_le_re χ (Or.inl hχ) hs)

theorem root_nonzero (hp : χ.IsPrimitive) : χ.rootNumber ≠ 0 := by
  intro h
  have hnorm := norm_rootNumber hp
  rw [h, norm_zero] at hnorm
  exact zero_ne_one hnorm

theorem completed_reflected_ne (hp : χ.IsPrimitive) (hχ : χ ≠ 1)
    {s : ℂ} (hs : 1 ≤ s.re) : χ.completedLFunction (1-s) ≠ 0 := by
  rw [hp.completedLFunction_one_sub]
  have hq : (q:ℂ) ≠ 0 := by exact_mod_cast NeZero.ne q
  exact mul_ne_zero (mul_ne_zero (Complex.cpow_ne_zero_iff.mpr (Or.inl hq)) (root_nonzero hp))
    (completed_right_ne (inv_ne_one.mpr hχ) hs)

theorem completed_strip (hp : χ.IsPrimitive) (hχ : χ ≠ 1)
    (u : ℂ) (hu : χ.completedLFunction u = 0) : 0 < u.re ∧ u.re < 1 := by
  constructor
  · by_contra! h
    have hn := completed_reflected_ne hp hχ (s := 1-u) (by simp; linarith)
    rw [sub_sub_cancel] at hn
    exact hn hu
  · by_contra! h
    exact completed_right_ne hχ h hu

theorem logDeriv_reflection (hp : χ.IsPrimitive) (hχ : χ ≠ 1)
    {s : ℂ} (hs : 1 ≤ s.re) :
    logDeriv χ.completedLFunction (1-s) =
      -(Complex.log (q:ℂ) + logDeriv (χ⁻¹).completedLFunction s) := by
  have hq : (q : ℂ) ≠ 0 := by exact_mod_cast NeZero.ne q
  have hn : (q : ℂ) ^ (s-1/2) ≠ 0 := Complex.cpow_ne_zero_iff.mpr (Or.inl hq)
  have hi : χ⁻¹ ≠ 1 := inv_ne_one.mpr hχ
  have hF := DirichletCharacter.differentiable_completedLFunction hχ
  have hFi := DirichletCharacter.differentiable_completedLFunction hi
  have hd : HasDerivAt (fun t : ℂ => 1-t) (-1) s := by
    simpa using (hasDerivAt_id s).const_sub 1
  have hd' : HasDerivAt (fun t : ℂ => t-1/2) 1 s :=
    (hasDerivAt_id s).sub_const (1/2)
  have hc := hd'.const_cpow (c := (q : ℂ)) (Or.inl hq)
  have he : χ.completedLFunction ∘ (fun t : ℂ => 1-t) =
      (fun t : ℂ => (q:ℂ) ^ (t-1/2) * χ.rootNumber) * (χ⁻¹).completedLFunction :=
    funext hp.completedLFunction_one_sub
  have hslope : logDeriv (fun t : ℂ => (q:ℂ) ^ (t-1/2)) s = Complex.log (q:ℂ) := by
    rw [logDeriv_apply, hc.deriv, mul_one, mul_comm, mul_div_cancel_right₀ _ hn]
  have e := congrArg (fun g : ℂ → ℂ => logDeriv g s) he
  rw [logDeriv_comp (f := χ.completedLFunction) (g := fun t : ℂ => 1-t)
      (hF _) hd.differentiableAt, hd.deriv,
    logDeriv_mul (f := fun t : ℂ => (q:ℂ) ^ (t-1/2) * χ.rootNumber)
      (g := (χ⁻¹).completedLFunction) s (mul_ne_zero hn (root_nonzero hp))
      (completed_right_ne hi hs) (hc.differentiableAt.mul_const _) (hFi s),
    logDeriv_mul_const (f := fun t : ℂ => (q:ℂ) ^ (t-1/2)) s _ (root_nonzero hp), hslope] at e
  linear_combination -e

end GoldbachEnergy.Poisson
