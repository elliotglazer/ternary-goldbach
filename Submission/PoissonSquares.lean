-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonHeights
public import Submission.PoissonShift

set_option autoImplicit true

@[expose] public section

open Complex Set Metric Filter TernaryGoldbach.Explicit
open scoped Real Topology Interval

noncomputable section
namespace GoldbachEnergy.Poisson

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

private theorem square_norm {k : ℕ} (hk : 23 ≤ k) {T : ℝ} (hT : T ∈ Icc (k:ℝ) (k+1))
    {v : ℂ} (h1 : |v.re-1/2| ≤ T) (h2 : |v.im| ≤ T)
    (h3 : |v.im| = T ∨ |v.re-1/2| = T) :
    12 ≤ ‖v‖ ∧ Real.log (5+‖v‖) ≤ 1 + Real.log ((k:ℝ)+23) := by
  have hk' : (23:ℝ) ≤ k := by exact_mod_cast hk
  have he := abs_le.mp h1
  have ht := hT.1
  constructor
  · rcases h3 with hi | hr
    · linarith [Complex.abs_im_le_norm v]
    · rcases abs_choice (v.re-1/2) with hh | hh <;>
        linarith [Complex.abs_re_le_norm v, le_abs_self v.re, neg_le_abs v.re]
  · have hrea : |v.re| ≤ T+1 := abs_le.mpr ⟨by linarith, by linarith⟩
    have hv : ‖v‖ ≤ 2*k + 3 := by linarith [Complex.norm_le_abs_re_add_abs_im v, hT.2]
    have hu : Real.log (5+‖v‖) ≤ Real.log (2*((k:ℝ)+23)) :=
      Real.log_le_log (by positivity) (by linarith)
    rw [Real.log_mul (by norm_num) (by positivity)] at hu
    linarith [Real.log_two_lt_d9]

private theorem character_square (hp : χ.IsPrimitive) (hχ : χ ≠ 1)
    {k : ℕ} (hk : 23 ≤ k) {T : ℝ} (hT : T ∈ Icc (k:ℝ) (k+1))
    (hgood : ∀ σ ∈ [[(-1 / 2 : ℝ), 3 / 2]],
      (χ.LFunction ((σ : ℂ) + ((T : ℝ) : ℂ) * I) ≠ 0 ∧
       χ.LFunction ((σ : ℂ) + ((-T : ℝ) : ℂ) * I) ≠ 0) ∧
      (‖logDeriv χ.LFunction ((σ : ℂ) + ((T : ℝ) : ℂ) * I)‖ ≤ HkD (BP q) k ∧
       ‖logDeriv χ.LFunction ((σ : ℂ) + ((-T : ℝ) : ℂ) * I)‖ ≤ HkD (BP q) k))
    (hH : 0 ≤ HkD (BP q) k) :
    OnSquare χ.completedLFunction T
      (Real.log q + 12 + 8*Real.log ((k:ℝ)+23) + C3 + HkD (BP q) k) := by
  intro u h1 h2 h3
  have hk' : (23:ℝ) ≤ k := by exact_mod_cast hk
  have hq : 1 ≤ (q:ℝ) := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne q)
  have hlogq := Real.log_nonneg hq
  rcases le_or_gt (-1/2) u.re with hu | hu
  · have huL : χ.LFunction u ≠ 0 ∧ ‖logDeriv χ.LFunction u‖ ≤ C3 + HkD (BP q) k := by
      rcases le_or_gt (3/2) u.re with hr | hr
      · exact ⟨DirichletCharacter.LFunction_ne_zero_of_one_le_re χ (Or.inl hχ) (by linarith),
          (right_logDeriv χ hr).trans (by linarith)⟩
      have him : |u.im| = T := by
        rcases h3 with h | h
        · exact h
        · have hsmall : |u.re-1/2| ≤ 1 := abs_le.mpr ⟨by linarith, by linarith⟩
          linarith [hT.1]
      have hσ : u.re ∈ [[(-1/2 : ℝ),3/2]] := by
        rw [Set.uIcc_of_le (by norm_num)]; exact ⟨hu,hr.le⟩
      obtain ⟨⟨hz1,hz2⟩,hb1,hb2⟩ := hgood u.re hσ
      rcases abs_choice u.im with hsg | hsg <;> rw [hsg] at him
      · have he : u = (u.re : ℂ) + (T:ℂ) * I := by
          apply Complex.ext <;> simp [him]
        rw [he]
        exact ⟨hz1, hb1.trans (by linarith [C3_nonneg])⟩
      · have he : u = (u.re : ℂ) + ((-T:ℝ):ℂ) * I := by
          apply Complex.ext <;> simp
          linarith
        rw [he]
        exact ⟨hz2, hb2.trans (by linarith [C3_nonneg])⟩
    have hb := square_norm hk hT h1 h2 h3
    have hd := completed_norm hχ hu hb.1 huL.1
    exact ⟨hd.1, hd.2.trans (by linarith [huL.2,hb.2])⟩
  · set v := 1-u with hv
    have hv1 : 3/2 ≤ v.re := by rw [hv, sub_re,one_re]; linarith
    have hv2 : 1 ≤ v.re := by linarith
    have e1 : v.re - 1/2 = -(u.re - 1/2) := by rw [hv,sub_re,one_re]; ring
    have e2 : v.im = -u.im := by rw [hv,sub_im,one_im,zero_sub]
    have hb := square_norm hk hT (v := v) (by rw [e1,abs_neg]; exact h1)
      (by rw [e2,abs_neg]; exact h2) (by rw [e2,abs_neg,e1,abs_neg]; exact h3)
    have hi : χ⁻¹ ≠ 1 := inv_ne_one.mpr hχ
    have hL := DirichletCharacter.LFunction_ne_zero_of_one_le_re (χ⁻¹) (Or.inl hi) hv2
    have hd := completed_norm hi (by linarith : -1/2 ≤ v.re) hb.1 hL
    have hn : ‖Complex.log (q:ℂ)‖ = Real.log q := by
      rw [← Complex.natCast_log, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hlogq]
    rw [show u = 1-v by rw [hv]; ring]
    refine ⟨completed_reflected_ne hp hχ hv2, ?_⟩
    rw [logDeriv_reflection hp hχ hv2,norm_neg]
    apply (norm_add_le _ _).trans
    linarith [hd.2,hb.2,right_logDeriv (χ⁻¹) hv1]

theorem character_contours (hp : χ.IsPrimitive) (hχ : χ ≠ 1) :
    SmallContours χ.completedLFunction := by
  obtain ⟨C,hC,hH⟩ := HkD_growth hp hχ
  have hq : 1 ≤ (q:ℝ) := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne q)
  have hlogq := Real.log_nonneg hq
  have hc3 := C3_nonneg
  apply contours_of_growth (C := Real.log q + 20 + C3 + C) (by positivity)
  intro k hk
  obtain ⟨T,hT,hgood⟩ := good_heightD (polyLDatum hp hχ) k
  have h1 := log23_ge_one k
  have h2 := one_le_pow₀ h1 (n := 2)
  have h3 : Real.log ((k:ℝ)+23) ≤ Real.log ((k:ℝ)+23)^2 := by nlinarith
  refine ⟨T,_,hT.1,?_,?_,character_square hp hχ hk hT hgood (hH k).1⟩
  · linarith [(hH k).1]
  · nlinarith only [h2,h3,(hH k).2,mul_le_mul_of_nonneg_left h2 hlogq,
      mul_le_mul_of_nonneg_left h2 hc3]

end GoldbachEnergy.Poisson
