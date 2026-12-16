-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.XiPartial

set_option autoImplicit true

@[expose] public section

/-!
# Two resolvents on an expanding square

This extends the square argument in `TernaryGoldbach.Explicit.XiPartial`.
A character need not be self-dual, and its completed L-function may vanish
at the center. We subtract two residue identities for the same function.
The boundary integrand then decays quadratically. The auxiliary Jensen
ball is centered at 2, where every completed function used here is nonzero.
-/

open Complex Set Metric Filter TernaryGoldbach.Explicit
open scoped Real Interval Topology

noncomputable section
namespace GoldbachEnergy.Poisson

def innerZeros (f : ℂ → ℂ) (T : ℝ) : Finset ℂ :=
  (zerosIn f 2 (8*T) (8*T/2)).filter
    (fun u => (sqZ T T).re < u.re ∧ u.re < (sqW T T).re ∧
      (sqZ T T).im < u.im ∧ u.im < (sqW T T).im)

def order (f : ℂ → ℂ) (T : ℝ) (u : ℂ) : ℕ := (divB f 2 (8*T) u).toNat

def OnSquare (f : ℂ → ℂ) (T M : ℝ) : Prop :=
  ∀ u : ℂ, |u.re - 1/2| ≤ T → |u.im| ≤ T →
    (|u.im| = T ∨ |u.re - 1/2| = T) → f u ≠ 0 ∧ ‖logDeriv f u‖ ≤ M

def SmallContours (f : ℂ → ℂ) : Prop :=
  ∀ A ε : ℝ, 0 < ε → ∃ T M : ℝ, 8 ≤ T ∧ A ≤ T ∧ 0 ≤ M ∧ M/T < ε ∧ OnSquare f T M

def resolventSum (f : ℂ → ℂ) (T : ℝ) (s : ℂ) : ℂ :=
  logDeriv f s + ∑ u ∈ innerZeros f T, (order f T u : ℂ) * (u-s)⁻¹

set_option maxHeartbeats 900000 in
theorem two_resolvents {f : ℂ → ℂ} (hf : Differentiable ℂ f) (hc : f 2 ≠ 0)
    {T M : ℝ} (hT8 : 8 ≤ T) (hM : 0 ≤ M) (bd : OnSquare f T M) {s : ℂ}
    (hs : ‖s-1/2‖ ≤ T/2) (hfs : f s ≠ 0) (hfr : f (1-s) ≠ 0) :
    ‖resolventSum f T s - resolventSum f T (1-s)‖ ≤ 12*M*‖s-1/2‖/T := by
  have hT0 : 0 < T := by linarith
  set z := sqZ T T with hz
  set w := sqW T T with hw
  have hzre : z.re = 1 / 2 - T := sqZ_re T T
  have hzim : z.im = -T := sqZ_im T T
  have hwre : w.re = 1 / 2 + T := sqW_re T T
  have hwim : w.im = T := sqW_im T T
  have hsre : |s.re - 1 / 2| ≤ T / 2 := by
    have := Complex.abs_re_le_norm (s - 1 / 2); simp at this; linarith
  have hsim : |s.im| ≤ T / 2 := by
    have := Complex.abs_im_le_norm (s - 1 / 2); simp at this; linarith
  -- boundary points
  have side1 : ∀ x ∈ [[z.re, w.re]], |((x : ℂ) + z.im * I).re - 1 / 2| ≤ T ∧ |((x : ℂ) + z.im * I).im| ≤ T ∧
      (|((x : ℂ) + z.im * I).im| = T ∨ |((x : ℂ) + z.im * I).re - 1 / 2| = T) := by
    intro x hx
    rw [hzre, hwre, Set.uIcc_of_le (by linarith)] at hx
    have e1 : ((x : ℂ) + z.im * I).re = x := by simp
    have e2 : ((x : ℂ) + z.im * I).im = -T := by simp [hzim]
    rw [e1, e2, abs_neg, abs_of_pos hT0]
    exact ⟨abs_le.2 ⟨by linarith [hx.1], by linarith [hx.2]⟩, le_rfl, Or.inl rfl⟩
  have side2 : ∀ x ∈ [[z.re, w.re]], |((x : ℂ) + w.im * I).re - 1 / 2| ≤ T ∧ |((x : ℂ) + w.im * I).im| ≤ T ∧
      (|((x : ℂ) + w.im * I).im| = T ∨ |((x : ℂ) + w.im * I).re - 1 / 2| = T) := by
    intro x hx
    rw [hzre, hwre, Set.uIcc_of_le (by linarith)] at hx
    have e1 : ((x : ℂ) + w.im * I).re = x := by simp
    have e2 : ((x : ℂ) + w.im * I).im = T := by simp [hwim]
    rw [e1, e2, abs_of_pos hT0]
    exact ⟨abs_le.2 ⟨by linarith [hx.1], by linarith [hx.2]⟩, le_rfl, Or.inl rfl⟩
  have side3 : ∀ y ∈ [[z.im, w.im]], |((w.re : ℂ) + y * I).re - 1 / 2| ≤ T ∧ |((w.re : ℂ) + y * I).im| ≤ T ∧
      (|((w.re : ℂ) + y * I).im| = T ∨ |((w.re : ℂ) + y * I).re - 1 / 2| = T) := by
    intro y hy
    rw [hzim, hwim, Set.uIcc_of_le (by linarith)] at hy
    have e1 : ((w.re : ℂ) + y * I).re - 1 / 2 = T := by simp [hwre]
    have e2 : ((w.re : ℂ) + y * I).im = y := by simp
    rw [e1, e2, abs_of_pos hT0]
    exact ⟨le_rfl, abs_le.2 ⟨hy.1, hy.2⟩, Or.inr rfl⟩
  have side4 : ∀ y ∈ [[z.im, w.im]], |((z.re : ℂ) + y * I).re - 1 / 2| ≤ T ∧ |((z.re : ℂ) + y * I).im| ≤ T ∧
      (|((z.re : ℂ) + y * I).im| = T ∨ |((z.re : ℂ) + y * I).re - 1 / 2| = T) := by
    intro y hy
    rw [hzim, hwim, Set.uIcc_of_le (by linarith)] at hy
    have e1 : ((z.re : ℂ) + y * I).re - 1 / 2 = -T := by simp [hzre]
    have e2 : ((z.re : ℂ) + y * I).im = y := by simp
    rw [e1, e2, abs_neg, abs_of_pos hT0]
    exact ⟨le_rfl, abs_le.2 ⟨hy.1, hy.2⟩, Or.inr rfl⟩
  -- distance from the boundary to `s` and `1 − s`
  have far : ∀ u : ℂ, (|u.im| = T ∨ |u.re - 1 / 2| = T) → ∀ p : ℂ, ‖p - 1 / 2‖ ≤ T / 2 → T / 2 ≤ ‖u - p‖ := by
    intro u hu p hp
    have h1 : T ≤ ‖u - 1 / 2‖ := by
      rcases hu with h | h
      · have := Complex.abs_im_le_norm (u - 1 / 2); simp at this; linarith
      · have := Complex.abs_re_le_norm (u - 1 / 2); simp at this; linarith
    have := norm_sub_norm_le (u - 1 / 2) (p - 1 / 2)
    rw [show u - 1 / 2 - (p - 1 / 2) = u - p by ring] at this
    linarith
  have hs' : ‖(1 - s) - 1 / 2‖ ≤ T / 2 := by
    rw [show (1 - s) - 1 / 2 = -(s - 1 / 2) by ring, norm_neg]; exact hs
  have hne : ∀ u : ℂ, (|u.im| = T ∨ |u.re - 1 / 2| = T) → u ≠ s ∧ u ≠ 1 - s := by
    intro u hu
    have a := far u hu s hs
    have b := far u hu (1 - s) hs'
    refine ⟨fun h => ?_, fun h => ?_⟩
    · rw [h, sub_self, norm_zero] at a; linarith
    · rw [h, sub_self, norm_zero] at b; linarith
  set G : ℂ → ℂ := fun v => logDeriv f v * (v - s)⁻¹ with hG
  set H : ℂ → ℂ := fun v => logDeriv f v * (v - (1-s))⁻¹ with hH
  have cG : ∀ u : ℂ, |u.re - 1/2| ≤ T → |u.im| ≤ T → (|u.im| = T ∨ |u.re - 1/2| = T) →
      ContinuousAt G u ∧ ContinuousAt H u := by
    intro u h1 h2 h3
    have hu := bd u h1 h2 h3
    have hn := hne u h3
    have ld : ContinuousAt (logDeriv f) u :=
      (hf.analyticAt u).deriv.continuousAt.div hf.continuous.continuousAt hu.1
    exact ⟨ld.mul ((continuousAt_id.sub continuousAt_const).inv₀ (sub_ne_zero.2 hn.1)),
      ld.mul ((continuousAt_id.sub continuousAt_const).inv₀ (sub_ne_zero.2 hn.2))⟩
  have rG : RectIntegrable G z w :=
    rectIntegrable_of_continuousAt (fun x hx => (cG _ (side1 x hx).1 (side1 x hx).2.1 (side1 x hx).2.2).1)
      (fun x hx => (cG _ (side2 x hx).1 (side2 x hx).2.1 (side2 x hx).2.2).1)
      (fun x hx => (cG _ (side3 x hx).1 (side3 x hx).2.1 (side3 x hx).2.2).1)
      (fun x hx => (cG _ (side4 x hx).1 (side4 x hx).2.1 (side4 x hx).2.2).1)
  have rG' : RectIntegrable H z w :=
    rectIntegrable_of_continuousAt (fun x hx => (cG _ (side1 x hx).1 (side1 x hx).2.1 (side1 x hx).2.2).2)
      (fun x hx => (cG _ (side2 x hx).1 (side2 x hx).2.1 (side2 x hx).2.2).2)
      (fun x hx => (cG _ (side3 x hx).1 (side3 x hx).2.1 (side3 x hx).2.2).2)
      (fun x hx => (cG _ (side4 x hx).1 (side4 x hx).2.1 (side4 x hx).2.2).2)
  -- Subtract the reflected resolvent before estimating the boundary.
  have hHb : ∀ u : ℂ, |u.re - 1 / 2| ≤ T → |u.im| ≤ T → (|u.im| = T ∨ |u.re - 1 / 2| = T) →
      ‖G u + (-1) * H u‖ ≤ M * (8 * ‖s - 1 / 2‖ / T ^ 2) := by
    intro u h1 h2 h3
    have hu := bd u h1 h2 h3
    have hn := hne u h3
    have hus : u - s ≠ 0 := sub_ne_zero.2 hn.1
    have hus' : u - (1 - s) ≠ 0 := sub_ne_zero.2 hn.2
    have e : G u + (-1) * H u = logDeriv f u * ((2 * s - 1) * ((u - s)⁻¹ * (u - (1 - s))⁻¹)) := by
      simp only [hG,hH]
      field_simp
      ring
    rw [e, norm_mul, norm_mul, norm_mul, norm_inv, norm_inv]
    have a := far u h3 s hs
    have b := far u h3 (1 - s) hs'
    have h12 : ‖2 * s - (1 : ℂ)‖ = 2 * ‖s - 1 / 2‖ := by
      rw [show 2 * s - (1 : ℂ) = 2 * (s - 1 / 2) by ring, norm_mul]; simp
    rw [h12]
    have hT2 : 0 < T / 2 := by linarith
    have i1 : ‖u - s‖⁻¹ ≤ (T / 2)⁻¹ := inv_anti₀ hT2 a
    have i2 : ‖u - (1 - s)‖⁻¹ ≤ (T / 2)⁻¹ := inv_anti₀ hT2 b
    have hM' : 0 ≤ M := (norm_nonneg _).trans hu.2
    calc ‖logDeriv f u‖ * (2 * ‖s - 1 / 2‖ * (‖u - s‖⁻¹ * ‖u - (1 - s)‖⁻¹))
        ≤ M * (2 * ‖s - 1 / 2‖ * ((T / 2)⁻¹ * (T / 2)⁻¹)) := by
          gcongr
          exact hu.2
      _ = M * (8 * ‖s - 1 / 2‖ / T ^ 2) := by field_simp; ring
  have hint := norm_rectInt_le (G := fun v => G v + (-1) * H v) (z := z) (w := w)
    (by rw [hzre, hwre]; linarith) (by rw [hzim, hwim]; linarith)
    (fun x hx => hHb _ (side1 x (Set.Icc_subset_uIcc hx)).1 (side1 x (Set.Icc_subset_uIcc hx)).2.1
      (side1 x (Set.Icc_subset_uIcc hx)).2.2)
    (fun x hx => hHb _ (side2 x (Set.Icc_subset_uIcc hx)).1 (side2 x (Set.Icc_subset_uIcc hx)).2.1
      (side2 x (Set.Icc_subset_uIcc hx)).2.2)
    (fun x hx => hHb _ (side3 x (Set.Icc_subset_uIcc hx)).1 (side3 x (Set.Icc_subset_uIcc hx)).2.1
      (side3 x (Set.Icc_subset_uIcc hx)).2.2)
    (fun x hx => hHb _ (side4 x (Set.Icc_subset_uIcc hx)).1 (side4 x (Set.Icc_subset_uIcc hx)).2.1
      (side4 x (Set.Icc_subset_uIcc hx)).2.2)
  rw [rectInt_add' rG (rG'.const_mul (-1)), rectInt_const_mul, hzre, hwre, hzim, hwim] at hint
  have hrect : [[z.re, w.re]] ×ℂ [[z.im, w.im]] ⊆ ball (2 : ℂ) (8*T/2) := by
    intro u hu
    rw [mem_reProdIm, hzre, hwre, hzim, hwim, Set.uIcc_of_le (by linarith), Set.uIcc_of_le (by linarith)] at hu
    rw [mem_ball, dist_eq_norm]
    refine lt_of_le_of_lt (Complex.norm_le_abs_re_add_abs_im _) ?_
    norm_num only [sub_re, sub_im, Complex.re_ofNat, Complex.im_ofNat, sub_zero]
    have hax := abs_le.2 (⟨by linarith [hu.1.1], by linarith [hu.1.2]⟩ :
      -(T+2) ≤ u.re - 2 ∧ u.re - 2 ≤ T+2)
    have hay := abs_le.2 (⟨hu.2.1, hu.2.2⟩ : -T ≤ u.im ∧ u.im ≤ T)
    linarith
  have hbd : NoZerosOnSides f z w :=
    ⟨fun x hx => (bd _ (side1 x hx).1 (side1 x hx).2.1 (side1 x hx).2.2).1,
      fun x hx => (bd _ (side2 x hx).1 (side2 x hx).2.1 (side2 x hx).2.2).1,
      fun y hy => (bd _ (side3 y hy).1 (side3 y hy).2.1 (side3 y hy).2.2).1,
      fun y hy => (bd _ (side4 y hy).1 (side4 y hy).2.1 (side4 y hy).2.2).1⟩
  have res : ∀ p : ℂ, ‖p-1/2‖ ≤ T/2 → f p ≠ 0 →
      rectInt (fun v => logDeriv f v * (v-p)⁻¹) z w = 2 * π * I * resolventSum f T p := by
    intro p hnear hfp
    have hpre : |p.re - 1/2| ≤ T/2 := by
      have := Complex.abs_re_le_norm (p-1/2); simp at this; linarith
    have hpim : |p.im| ≤ T/2 := by
      have := Complex.abs_im_le_norm (p-1/2); simp at this; linarith
    exact rectInt_logDeriv_inv_sub hf (by linarith : (0:ℝ) < 8*T) hc
      (by rw [hzre, hwre]; linarith) (by rw [hzim, hwim]; linarith) hrect hbd
      (p := p) (by rw [hzre]; linarith [(abs_le.1 hpre).1]) (by rw [hwre]; linarith [(abs_le.1 hpre).2])
      (by rw [hzim]; linarith [(abs_le.1 hpim).1]) (by rw [hwim]; linarith [(abs_le.1 hpim).2]) hfp
  have hnorm : rectInt G z w + -1 * rectInt H z w =
      2 * π * I * (resolventSum f T s - resolventSum f T (1-s)) := by
    rw [hG, hH, res s hs hfs, res (1-s) hs' hfr]
    ring
  have hpi : ‖(2 : ℂ) * π * I‖ = 2 * π := by
    rw [norm_mul, norm_mul, Complex.norm_I, Complex.norm_real, Real.norm_eq_abs, abs_of_pos Real.pi_pos]
    simp
  rw [hnorm, norm_mul, hpi] at hint
  have hpi3 := Real.pi_gt_three
  set X := ‖resolventSum f T s - resolventSum f T (1-s)‖
  have hX0 : 0 ≤ X := norm_nonneg _
  have key : 2 * π * X ≤ 2 * (1 / 2 + T - (1 / 2 - T) + (T - -T)) * (M * (8 * ‖s - 1 / 2‖ / T ^ 2)) :=
    hint
  have e2 : 2 * (1 / 2 + T - (1 / 2 - T) + (T - -T)) * (M * (8 * ‖s - 1 / 2‖ / T ^ 2)) =
      64 * (M * ‖s - 1 / 2‖ / T) := by field_simp; ring
  rw [e2] at key
  have hq : 0 ≤ M * ‖s - 1 / 2‖ / T := by positivity
  rw [show 12 * M * ‖s - 1 / 2‖ / T = 12 * (M * ‖s - 1 / 2‖ / T) by ring]
  nlinarith

end GoldbachEnergy.Poisson
