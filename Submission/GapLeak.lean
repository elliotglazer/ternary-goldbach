-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license. See the file LICENSE.
Adapted from the November 2026 ternary-goldbach source, LocalLeak, ShiftCount, LeakExchange, LeakBound and LeakOutside.
-/
module

public import Submission.GapGaussian
public import Mathlib.NumberTheory.ArithmeticFunction.VonMangoldt
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

set_option autoImplicit true

@[expose] public section

section
/-! Elementary bounds for the Gaussian smoothing of a buffered log interval.
The strict lower and closed upper endpoints match the interval integral in
`TernaryGoldbach.Explicit.gsm`. -/

open Set
open scoped ArithmeticFunction.vonMangoldt

namespace GrhGoldbach.LocalLeak

theorem mem_log_window_iff {x p δ a b z : ℝ} (hx : 0 < x) (hp : 0 < p) (hd : 0 < δ) :
    z ∈ Ioc ((b - Real.log (p / x)) / δ) ((a - Real.log (p / x)) / δ) ↔
      p ∈ Ioc (x * Real.exp (b - δ * z)) (x * Real.exp (a - δ * z)) := by
  rw [mem_Ioc, mem_Ioc, div_lt_iff₀ hd, le_div_iff₀ hd]
  have hpx : 0 < p / x := div_pos hp hx
  have hlo : b - δ * z < Real.log (p / x) ↔ x * Real.exp (b - δ * z) < p := by
    rw [Real.lt_log_iff_exp_lt hpx, lt_div_iff₀ hx, mul_comm]
  have hhi : Real.log (p / x) ≤ a - δ * z ↔ p ≤ x * Real.exp (a - δ * z) := by
    rw [Real.log_le_iff_le_exp hpx, div_le_iff₀ hx, mul_comm]
  rw [← hlo, ← hhi, mul_comm δ z]
  constructor <;> rintro ⟨h₁, h₂⟩ <;> constructor <;> linarith

/-- Every shift of size at most K fits in the hard prime interval. -/
theorem buffered_window_subset {x δ K b z : ℝ} (hx : 0 ≤ x) (hd : 0 ≤ δ)
    (hz : |z| ≤ K) :
    Ioc (x * Real.exp (b - δ * z)) (x * Real.exp (-(K * δ) - δ * z)) ⊆
      Ioc (x * Real.exp (b - K * δ)) x := by
  rcases abs_le.mp hz with ⟨hz₁, hz₂⟩
  have h₁ := mul_le_mul_of_nonneg_left hz₂ hd
  have h₂ := mul_le_mul_of_nonneg_left hz₁ hd
  intro p hp
  refine ⟨lt_of_le_of_lt (mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) hx) hp.1,
    hp.2.trans (mul_le_of_le_one_right hx (Real.exp_le_one_iff.mpr ?_))⟩
  · linarith only [h₁]
  · linarith only [h₂]

/-- A real bound on the length of any shifted log interval. -/
theorem shifted_width_le {x a w δ z : ℝ} (hx : 0 ≤ x) (ha : a ≤ 0)
    (hw : 0 ≤ w) (hd : 0 ≤ δ) :
    x * Real.exp (a - δ * z) - x * Real.exp (a - w - δ * z) ≤
      x * w * Real.exp (δ * |z|) := by
  have he : Real.exp (a - δ * z) ≤ Real.exp (δ * |z|) := by
    apply Real.exp_le_exp.mpr
    have h := mul_le_mul_of_nonneg_left (neg_le_abs z) hd
    linarith only [ha, h]
  have hdiff : 1 - Real.exp (-w) ≤ w := by linarith only [Real.add_one_le_exp (-w)]
  calc
    _ = x * Real.exp (a - δ * z) * (1 - Real.exp (-w)) := by
      rw [show a - w - δ * z = (a - δ * z) + (-w) by ring, Real.exp_add]; ring
    _ ≤ x * Real.exp (a - δ * z) * w := mul_le_mul_of_nonneg_left hdiff (by positivity)
    _ ≤ x * Real.exp (δ * |z|) * w :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left he hx) hw
    _ = _ := by ring

/-- The atom at a positive natural index in the shifted interval. -/
theorem mangoldt_le_for_shift {n : ℕ} {x a δ z : ℝ} (hn : 0 < n) (hx : 0 < x)
    (ha : a ≤ 0) (hd : 0 ≤ δ) (hlog : Real.log x ≤ 63)
    (hupper : (n : ℝ) ≤ x * Real.exp (a - δ * z)) :
    Λ n ≤ 63 * Real.exp (δ * |z|) := by
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  have h := Real.log_le_log hn' hupper
  rw [Real.log_mul hx.ne' (Real.exp_pos _).ne', Real.log_exp] at h
  have hshift := mul_le_mul_of_nonneg_left (neg_le_abs z) hd
  have habs : 0 ≤ δ * |z| := mul_nonneg hd (abs_nonneg _)
  have hmangoldt : Λ n ≤ Real.log (n : ℝ) := ArithmeticFunction.vonMangoldt_le_log
  linarith only [hmangoldt, h, hlog, ha, hshift, habs, Real.add_one_le_exp (δ * |z|)]

/-- Pointwise exponential majorant on the two tails. When integrated against
gpdf, each exponential moment is exp(K²/2). -/
theorem outside_chernoff {δ K z : ℝ} (hK : 2 * δ ≤ K) (hz : K ≤ |z|) :
    Real.exp (2 * δ * |z|) ≤ Real.exp (-(K - 2 * δ) * K) *
      (Real.exp (K * z) + Real.exp (-K * z)) := by
  have h := mul_nonneg (sub_nonneg.mpr hK) (sub_nonneg.mpr hz)
  calc
    _ ≤ Real.exp (-(K - 2 * δ) * K + K * |z|) := Real.exp_le_exp.mpr (by nlinarith only [h])
    _ = Real.exp (-(K - 2 * δ) * K) * Real.exp (K * |z|) := Real.exp_add _ _
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_left _ (Real.exp_pos _).le
      rcases le_or_gt 0 z with hz₀ | hz₀
      · rw [abs_of_nonneg hz₀]; linarith only [Real.exp_pos (-K * z)]
      · rw [abs_of_neg hz₀, mul_neg, neg_mul]; linarith only [Real.exp_pos (K * z)]

theorem chernoff_moment_factor (δ K : ℝ) :
    Real.exp (-(K - 2 * δ) * K) * Real.exp (K ^ 2 / 2) =
      Real.exp (2 * δ ^ 2 - (K - 2 * δ) ^ 2 / 2) := by
  rw [← Real.exp_add]; congr 1; ring

end GrhGoldbach.LocalLeak
end

section
open scoped ArithmeticFunction.vonMangoldt

namespace GrhGoldbach.LocalLeak

theorem card_le_width_add_one {S : Finset ℕ} {l u : ℝ}
    (hl : 0 ≤ l) (hlu : l ≤ u)
    (hS : ∀ n ∈ S, l < (n : ℝ) ∧ (n : ℝ) ≤ u) :
    (S.card : ℝ) ≤ u - l + 1 := by
  have hsub : S ⊆ Finset.Ioc ⌊l⌋₊ ⌊u⌋₊ := by
    intro n hn
    obtain ⟨hnl, hnu⟩ := hS n hn
    exact Finset.mem_Ioc.mpr ⟨(Nat.floor_lt hl).mpr hnl, (Nat.le_floor_iff (hl.trans hlu)).mpr hnu⟩
  have hcard := Finset.card_le_card hsub
  rw [Nat.card_Ioc] at hcard
  have hcast : (S.card : ℝ) ≤ ((⌊u⌋₊ - ⌊l⌋₊ : ℕ) : ℝ) := by exact_mod_cast hcard
  rw [Nat.cast_sub (Nat.floor_mono hlu)] at hcast
  linarith only [hcast, Nat.floor_le (hl.trans hlu), Nat.lt_floor_add_one l]

/-- A uniform bound on the von Mangoldt mass in any finite part of a Gaussian
shift. The additional integer in the cardinality bound is retained. -/
theorem shifted_sum_le {S : Finset ℕ} {x a w δ z : ℝ}
    (hx : 0 < x) (hlog : Real.log x ≤ 63) (ha : a ≤ 0) (hw : 0 ≤ w) (hd : 0 ≤ δ)
    (hS : ∀ n ∈ S, (n : ℝ) ∈ Set.Ioc (x * Real.exp (a - w - δ * z))
                                       (x * Real.exp (a - δ * z))) :
    ∑ n ∈ S, Λ n ≤ 63 * (x * w + 1) * Real.exp (2 * δ * |z|) := by
  have hl : 0 < x * Real.exp (a - w - δ * z) := mul_pos hx (Real.exp_pos _)
  have hlu : x * Real.exp (a - w - δ * z) ≤ x * Real.exp (a - δ * z) :=
    mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by linarith only [hw])) hx.le
  have hc := card_le_width_add_one hl.le hlu hS
  have hwidth := shifted_width_le (z := z) hx.le ha hw hd
  have hmass := Finset.sum_le_sum (s := S) (f := fun n => Λ n)
    (g := fun _ => 63 * Real.exp (δ * |z|)) fun n hn => by
      obtain ⟨hlower, hupper⟩ := hS n hn
      have hnR : 0 < (n : ℝ) := hl.trans hlower
      exact mangoldt_le_for_shift (by exact_mod_cast hnR) hx ha hd hlog hupper
  simp only [Finset.sum_const, nsmul_eq_mul] at hmass
  have hcnt : (S.card : ℝ) ≤ x * w * Real.exp (δ * |z|) + 1 := by
    linarith only [hc, hwidth]
  have he : 1 ≤ Real.exp (δ * |z|) := Real.one_le_exp (mul_nonneg hd (abs_nonneg _))
  have hfactor : (S.card : ℝ) ≤ (x * w + 1) * Real.exp (δ * |z|) := by
    linarith only [hcnt, he]
  calc
    _ ≤ (S.card : ℝ) * (63 * Real.exp (δ * |z|)) := hmass
    _ ≤ ((x * w + 1) * Real.exp (δ * |z|)) * (63 * Real.exp (δ * |z|)) :=
      mul_le_mul_of_nonneg_right hfactor (by positivity)
    _ = _ := by rw [show 2 * δ * |z| = δ * |z| + δ * |z| by ring, Real.exp_add]; ring

/-- Von Mangoldt mass outside the hard interval in a finite shift is
bounded by a sum of two exponential moments, uniformly in the shift. -/
theorem shifted_outside_sum_le {S : Finset ℕ} {x w δ K z : ℝ}
    (hx : 0 < x) (hlog : Real.log x ≤ 63) (hw : 0 ≤ w) (hd : 0 ≤ δ) (hK : 2 * δ ≤ K)
    (hS : ∀ n ∈ S, (n : ℝ) ∈ Set.Ioc (x * Real.exp (-(K * δ) - w - δ * z))
                                       (x * Real.exp (-(K * δ) - δ * z)))
    (hout : ∀ n ∈ S, (n : ℝ) ∉ Set.Ioc (x * Real.exp (-(K * δ) - w - K * δ)) x) :
    ∑ n ∈ S, Λ n ≤ 63 * (x * w + 1) * (Real.exp (-(K - 2 * δ) * K) *
      (Real.exp (K * z) + Real.exp (-K * z))) := by
  by_cases hz : |z| ≤ K
  · have hempty : S = ∅ := Finset.eq_empty_iff_forall_notMem.mpr fun n hn =>
      hout n hn (buffered_window_subset hx.le hd hz (hS n hn))
    rw [hempty, Finset.sum_empty]
    positivity
  · have ha : -(K * δ) ≤ 0 := neg_nonpos.mpr (mul_nonneg (by linarith only [hK, hd]) hd)
    exact (shifted_sum_le hx hlog ha hw hd hS).trans
      (mul_le_mul_of_nonneg_left (outside_chernoff hK (le_of_lt (lt_of_not_ge hz))) (by positivity))

end GrhGoldbach.LocalLeak
end

section
open Set Finset MeasureTheory Filter
open scoped ArithmeticFunction.vonMangoldt Interval
open TernaryGoldbach.Explicit

namespace GrhGoldbach.LocalLeak

/-- Exterior Gaussian mass for every finite collection of positive integer
indices. The density and Mellin smoothing in GaussianSource reproduce the
upstream definitions. -/
theorem finite_gaussian_leak {S : Finset ℕ} {x w δ K : ℝ} (hx : 0 < x)
    (hlog : Real.log x ≤ 63) (hw : 0 ≤ w) (hd : 0 < δ) (hK : 2 * δ ≤ K)
    (hpos : ∀ n ∈ S, 0 < n)
    (hout : ∀ n ∈ S, (n : ℝ) ∉ Ioc (x * Real.exp (-(K * δ) - w - K * δ)) x) :
    ∑ n ∈ S, Λ n * gsm (-(K * δ)) (-(K * δ) - w) δ (n / x) ≤
      126 * (x * w + 1) * Real.exp (2 * δ ^ 2 - (K - 2 * δ) ^ 2 / 2) := by
  classical
  let W (n : ℕ) := Ioc ((-(K * δ) - w - Real.log (n / x)) / δ)
                         ((-(K * δ) - Real.log (n / x)) / δ)
  let A := 63 * (x * w + 1) * Real.exp (-(K - 2 * δ) * K)
  have hfun (n : ℕ) : gsm (-(K * δ)) (-(K * δ) - w) δ (n / x) =
      ∫ z, (W n).indicator gpdf z := by
    rw [integral_indicator measurableSet_Ioc, gsm, intervalIntegral.integral_of_le]
    exact div_le_div_of_nonneg_right (by linarith only [hw]) hd.le
  have hint (n : ℕ) : Integrable (fun z => Λ n * (W n).indicator gpdf z) :=
    (integrable_gpdf.indicator measurableSet_Ioc).const_mul _
  have hpoint (z : ℝ) :
      ∑ n ∈ S, Λ n * (W n).indicator gpdf z ≤
      A * (gpdf z * Real.exp (K * z) + gpdf z * Real.exp (-K * z)) := by
    let F := S.filter (fun n => z ∈ W n)
    have hshift : ∀ n ∈ F, (n : ℝ) ∈
        Ioc (x * Real.exp (-(K * δ) - w - δ * z)) (x * Real.exp (-(K * δ) - δ * z)) := by
      intro n hn
      obtain ⟨hnS, hnW⟩ := Finset.mem_filter.mp hn
      exact (mem_log_window_iff hx (by exact_mod_cast hpos n hnS) hd).mp hnW
    have hbound := shifted_outside_sum_le hx hlog hw hd.le hK hshift
      (fun n hn => hout n (Finset.mem_filter.mp hn).1)
    calc
      _ = ∑ n ∈ F, Λ n * gpdf z := by
        dsimp only [F]
        rw [Finset.sum_filter]
        apply Finset.sum_congr rfl
        intro n _
        by_cases hz : z ∈ W n <;> simp [Set.indicator, hz]
      _ = (∑ n ∈ F, Λ n) * gpdf z := (Finset.sum_mul ..).symm
      _ ≤ _ := by
        have hm := mul_le_mul_of_nonneg_right hbound (gpdf_nonneg z)
        exact hm.trans_eq (by dsimp only [A]; ring)
  have hcalc := integral_mono (integrable_finsetSum _ (fun n _ => hint n))
    (((integrable_gpdf_mul_exp K).add (integrable_gpdf_mul_exp (-K))).const_mul A) hpoint
  rw [integral_finsetSum _ (fun n _ => hint n), integral_const_mul] at hcalc
  simp only [Pi.add_apply] at hcalc
  rw [integral_add (integrable_gpdf_mul_exp K) (integrable_gpdf_mul_exp (-K)),
    integral_gpdf_mul_exp, integral_gpdf_mul_exp, neg_sq] at hcalc
  simp_rw [integral_const_mul, ← hfun] at hcalc
  calc
    _ ≤ A * (Real.exp (K ^ 2 / 2) + Real.exp (K ^ 2 / 2)) := hcalc
    _ = 126 * (x * w + 1) * (Real.exp (-(K - 2 * δ) * K) * Real.exp (K ^ 2 / 2)) := by
      dsimp only [A]; ring
    _ = _ := by rw [chernoff_moment_factor]

end GrhGoldbach.LocalLeak
end

section
open Set Finset
open TernaryGoldbach.Explicit
open scoped ArithmeticFunction.vonMangoldt

namespace GrhGoldbach.LocalLeak

theorem gaussian_leak_tsum {x w δ K : ℝ} (hx : 0 < x)
    (hlog : Real.log x ≤ 63) (hw : 0 ≤ w) (hd : 0 < δ) (hK : 2 * δ ≤ K) :
    (∑' n : ℕ, if 0 < n ∧ (n : ℝ) ∉ Ioc (x * Real.exp (-(K * δ) - w - K * δ)) x
      then Λ n * gsm (-(K * δ)) (-(K * δ) - w) δ (n / x) else 0) ≤
      126 * (x * w + 1) * Real.exp (2 * δ ^ 2 - (K - 2 * δ) ^ 2 / 2) := by
  classical
  apply Real.tsum_le_of_sum_range_le
  · intro n
    split_ifs
    · apply mul_nonneg ArithmeticFunction.vonMangoldt_nonneg
      apply intervalIntegral.integral_nonneg
      · exact div_le_div_of_nonneg_right (by linarith only [hw]) hd.le
      · exact fun z _ => gpdf_nonneg z
    · exact le_rfl
  · intro N
    rw [← Finset.sum_filter]
    refine finite_gaussian_leak hx hlog hw hd hK ?_ ?_
    · exact fun n hn => (Finset.mem_filter.mp hn).2.1
    · exact fun n hn => (Finset.mem_filter.mp hn).2.2

end GrhGoldbach.LocalLeak
end

section
open Set Finset
open TernaryGoldbach.Explicit
open scoped ArithmeticFunction.vonMangoldt

namespace GrhGoldbach.LocalLeak

/-- The finite integral endpoints and the endpoints on the naturals agree. -/
theorem mem_floored_interval {l u : ℝ} (hl : 0 ≤ l) (hu : 0 ≤ u) (n : ℕ) :
    n ∈ Finset.Ioc ⌊l⌋₊ ⌊u⌋₊ ↔ (n : ℝ) ∈ Ioc l u := by
  rw [Finset.mem_Ioc, Set.mem_Ioc, Nat.floor_lt hl, Nat.le_floor_iff hu]

theorem diff_sum_le_exterior {f : ℕ → ℝ} (hzero : f 0 = 0)
    (hnonneg : ∀ n, 0 ≤ f n) {l u : ℝ} (hl : 0 ≤ l) (hu : 0 ≤ u) :
    (∑' n, f n) - ∑ n ∈ Finset.Ioc ⌊l⌋₊ ⌊u⌋₊, f n ≤
      ∑' n : ℕ, if 0 < n ∧ (n : ℝ) ∉ Ioc l u then f n else 0 := by
  classical
  by_cases h : Summable f
  · have H := h.sum_add_tsum_compl (s := Finset.Ioc ⌊l⌋₊ ⌊u⌋₊)
    rw [_root_.tsum_subtype] at H
    have H' : ∀ n : ℕ, ((↑(Finset.Ioc ⌊l⌋₊ ⌊u⌋₊) : Set ℕ)ᶜ).indicator f n =
        (if 0 < n ∧ (n : ℝ) ∉ Ioc l u then f n else 0) := by
      intro n
      rcases Nat.eq_zero_or_pos n with rfl | hn
      · simp [hzero, Set.indicator, Set.mem_compl_iff]
      · simp only [Set.indicator, Set.mem_compl_iff, Finset.mem_coe, mem_floored_interval hl hu, hn, true_and]
    simp_rw [H'] at H
    linarith only [H]
  · rw [tsum_eq_zero_of_not_summable h]
    have hs := Finset.sum_nonneg (s := Finset.Ioc ⌊l⌋₊ ⌊u⌋₊) (f := f) fun n _ => hnonneg n
    have ht : 0 ≤ ∑' n : ℕ, if 0 < n ∧ (n : ℝ) ∉ Ioc l u then f n else 0 :=
      tsum_nonneg fun n => by split_ifs <;> first | exact hnonneg n | exact le_refl _
    linarith only [hs, ht]

end GrhGoldbach.LocalLeak
end
