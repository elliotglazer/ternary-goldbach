-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonEstimate
public import Submission.PoissonContour
public import Submission.TernaryGoldbach.Explicit.ZeroFree

set_option autoImplicit true

@[expose] public section

/-!
# Transfer from the two completed logarithmic derivatives

Only zeros on the critical line require a multiplicity comparison. Every
other zero in the large square contributes with a favorable sign.
-/

open Complex Set Metric Filter TernaryGoldbach.Explicit
open scoped Real Topology ComplexConjugate

noncomputable section
namespace GoldbachEnergy.Poisson

/-- The logarithmic derivative combination on the real axis. -/
def slope (f : ℂ → ℂ) (s : ℂ) : ℝ := (logDeriv f s).re - (logDeriv f (1-s)).re

def SlopeBound (q : ℕ) (f : ℂ → ℂ) : Prop :=
  ∀ r : ℝ, 1 ≤ r → slope f ((1/2+r : ℝ) : ℂ) ≤ Real.log ((q : ℝ)*r) + 4

private theorem transfer {f g : ℂ → ℂ} (hf : Differentiable ℂ f) (hg : Differentiable ℂ g)
    {T t : ℝ} (ht : t ≤ T) (hT : 8 ≤ T) {u : ℂ}
    (hu : u ∈ zerosRectD g t) (hord : analyticOrderAt f u = analyticOrderAt g u) :
    u ∈ innerZeros f T ∧ order f T u = multRectD g t u := by
  obtain ⟨hin,h1,h2,h3,h4⟩ := Finset.mem_filter.mp hu
  simp only [zT_re,zT_im,wT_re,wT_im] at h1 h2 h3 h4
  have hmem := mem_zerosIn hin
  have huR : u ∈ closedBall (2:ℂ) (RT t) := by
    rw [mem_closedBall, dist_eq_norm]; linarith [norm_nonneg (u - 2), hmem.1]
  have hnorm : ‖u-2‖ < 8*T/2 := by
    refine (Complex.norm_le_abs_re_add_abs_im _).trans_lt ?_
    norm_num only [sub_re, sub_im, Complex.re_ofNat, Complex.im_ofNat, sub_zero]
    have ax : |u.re - 2| < 3 := abs_lt.mpr ⟨by linarith, by linarith⟩
    have ay : |u.im| < t := abs_lt.mpr ⟨h3,h4⟩
    linarith
  have huT : u ∈ closedBall (2:ℂ) (8*T) := by
    rw [mem_closedBall, dist_eq_norm]; linarith
  have han : AnalyticOnNhd ℂ f (closedBall 2 (8*T)) := fun v _ => hf.analyticAt v
  have hgn : AnalyticOnNhd ℂ g (closedBall 2 (RT t)) := fun v _ => hg.analyticAt v
  have hmul : divB f 2 (8*T) u = divB g 2 (RT t) u := by
    rw [divB, divB, MeromorphicOn.AnalyticOnNhd.divisor_apply han huT,
      MeromorphicOn.AnalyticOnNhd.divisor_apply hgn huR, hord]
  constructor
  · rw [innerZeros, Finset.mem_filter, zerosIn, Finset.mem_filter, Set.Finite.mem_toFinset,
      Function.mem_support]
    simp only [sqZ_re, sqZ_im, sqW_re, sqW_im]
    exact ⟨⟨hmul.trans_ne hmem.2, hnorm⟩, by linarith, by linarith, by linarith, by linarith⟩
  · unfold order multRectD
    rw [hmul]

private theorem weight_eq_phi {r : ℝ} {u : ℂ} (hu : u.re = 1/2) :
    poissonWeight r u.im = Phi ((1/2+r : ℝ) : ℂ) u := by
  rw [Phi_eq, ofReal_re, ofReal_im, hu]
  simp only [add_sub_cancel_left, sub_self, sub_zero, add_zero, zero_sub, neg_sq]
  unfold poissonWeight
  ring

private theorem resolvent_re (f : ℂ → ℂ) (T : ℝ) {s : ℂ} (hs : conj s = s) :
    (resolventSum f T s - resolventSum f T (1-s)).re =
      slope f s - ∑ u ∈ innerZeros f T, (order f T u : ℝ) * Phi s u := by
  unfold resolventSum slope
  rw [Complex.sub_re, Complex.add_re, Complex.add_re, Complex.re_sum, Complex.re_sum]
  have h : ∑ u ∈ innerZeros f T, (order f T u : ℝ) * Phi s u =
      (∑ u ∈ innerZeros f T, ((order f T u : ℂ) * (u - (1-s))⁻¹).re) -
      ∑ u ∈ innerZeros f T, ((order f T u : ℂ) * (u-s)⁻¹).re := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun u _ => ?_
    have he := re_inv_conj_shift s u
    rw [hs] at he
    rw [Phi, show u-s = -(s-u) by ring, inv_neg]
    simp only [Complex.mul_re, Complex.natCast_re, Complex.natCast_im,
      zero_mul, sub_zero, Complex.neg_re, he]
    ring
  rw [h]
  ring

theorem sum_le_slope {f g : ℂ → ℂ}
    (hf : Differentiable ℂ f) (hg : Differentiable ℂ g)
    (hstrip : ∀ u, f u = 0 → 0 < u.re ∧ u.re < 1)
    (hord : ∀ u : ℂ, u.re = 1/2 → analyticOrderAt f u = analyticOrderAt g u)
    (hcontours : SmallContours f) (t : ℝ) (S : Finset ℂ) (hS : S ⊆ zerosRectD g t)
    (hline : ∀ s ∈ S, s.re = 1/2) (r : ℝ) (hr : 1 ≤ r) :
    ∑ s ∈ S, (multRectD g t s : ℝ) * poissonWeight r s.im ≤ slope f ((1/2+r : ℝ) : ℂ) := by
  set s : ℂ := ((1/2+r : ℝ) : ℂ) with hs
  have hs1 : 1 < s.re := by rw [hs, ofReal_re]; linarith
  have hsn : ‖s-1/2‖ = r := by
    rw [hs, show ((1/2+r : ℝ) : ℂ)-1/2 = (r:ℂ) by push_cast; ring,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos (by linarith : 0 < r)]
  have hsc : conj s = s := by rw [hs, Complex.conj_ofReal]
  have hc : f 2 ≠ 0 := by
    intro h
    have h' := (hstrip 2 h).2
    norm_num at h'
  have hfs : f s ≠ 0 := fun h => (not_lt.mpr hs1.le) (hstrip s h).2
  have hfr : f (1-s) ≠ 0 := by
    intro h
    have h' := (hstrip (1-s) h).1
    rw [sub_re, one_re] at h'
    linarith
  have hr0 : 0 < r := by linarith
  apply le_of_forall_pos_le_add
  intro ε hε
  obtain ⟨T,M,hT8,hT,hM,hMT,bd⟩ := hcontours (max t (2*r)) (ε/(12*r)) (by positivity)
  have ht : t ≤ T := (le_max_left _ _).trans hT
  have hnear : ‖s-1/2‖ ≤ T/2 := by rw [hsn]; linarith [le_trans (le_max_right _ _) hT]
  have hres := two_resolvents hf hc hT8 hM bd hnear hfs hfr
  have herr : 12*M*‖s-1/2‖/T ≤ ε := by
    rw [hsn,show 12*M*r/T = M/T*(12*r) by ring]
    exact ((lt_div_iff₀ (by positivity)).mp hMT).le
  have hbound := (Complex.abs_re_le_norm _).trans (hres.trans herr)
  rw [resolvent_re f T hsc] at hbound
  have hh : ∀ u ∈ S, u ∈ innerZeros f T ∧ order f T u = multRectD g t u :=
    fun u hu => transfer hf hg ht hT8 (hS hu) (hord u (hline u hu))
  calc
    _ = ∑ u ∈ S, (order f T u : ℝ) * Phi s u := by
      refine Finset.sum_congr rfl fun u hu => ?_
      rw [(hh u hu).2, weight_eq_phi (hline u hu)]
    _ ≤ ∑ u ∈ innerZeros f T, (order f T u : ℝ) * Phi s u := by
      apply Finset.sum_le_sum_of_subset_of_nonneg (fun u hu => (hh u hu).1)
      intro u hu _
      have hu0 := eq_zero_of_mem_zerosIn hf (Finset.mem_filter.mp hu).1
      have hU := hstrip u hu0
      exact mul_nonneg (by positivity) (Phi_nonneg hs1 hU.1 hU.2)
    _ ≤ _ := by linarith only [(abs_le.mp hbound).1]

theorem count_of_entire {q : ℕ} {f g : ℂ → ℂ}
    (hf : Differentiable ℂ f) (hg : Differentiable ℂ g)
    (hstrip : ∀ u, f u = 0 → 0 < u.re ∧ u.re < 1)
    (hord : ∀ u : ℂ, u.re = 1/2 → analyticOrderAt f u = analyticOrderAt g u)
    (hcontours : SmallContours f) (hslope : SlopeBound q f) (t : ℝ) :
    PoissonCount q (zerosRectD g t) (multRectD g t) := by
  intro S hS hline r hr
  exact (sum_le_slope hf hg hstrip hord hcontours t S hS hline r hr).trans (hslope r hr)

end GoldbachEnergy.Poisson
