-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license. See the file LICENSE.
-/
module

public import Submission.OneGapFormula
public import Submission.GapLeak
public import Submission.GapPowers
public import Submission.TernaryGoldbach.Statement
public import Mathlib.NumberTheory.Bertrand
public import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit true

/-!
# Numerical margins for the RH prime interval

All estimates use only the lower bound on the square root. The upper
bound was used in the zero contribution to bound the logarithm.
-/

@[expose] public section

open Real TernaryGoldbach.Explicit

namespace SmallGoldbach.OneGap

theorem main_term {v : ℝ} (hv : 31000 ≤ v) :
    28.34*v ≤ exp ((2.1/v)^2/2) * (exp (-9.03/v) - exp (-37.43/v)) * v^2 := by
  have hv0 : 0 < v := by linarith only [hv]
  have e : exp (-9.03/v) - exp (-37.43/v) =
      exp (-37.43/v) * (exp (28.4/v) - 1) := by
    rw [mul_sub, ← Real.exp_add, mul_one]
    rw [show -37.43 / v + 28.4 / v = -9.03 / v by ring]
  have hb : 0.998 ≤ exp (-37.43/v) := by
    refine le_trans ?_ (Real.add_one_le_exp _)
    have : -0.002 ≤ -37.43/v := (le_div_iff₀ hv0).mpr (by linarith only [hv])
    linarith only [this]
  have hw : 28.4/v ≤ exp (28.4/v) - 1 := by linarith only [Real.add_one_le_exp (28.4/v)]
  have hδ : 1 ≤ exp ((2.1/v)^2/2) := Real.one_le_exp_iff.mpr (by positivity)
  rw [e]
  calc
    _ ≤ 28.3432*v := by linarith only [hv]
    _ = 1 * (0.998 * (28.4/v)) * v^2 := by field_simp; ring
    _ ≤ _ := mul_le_mul_of_nonneg_right
      (mul_le_mul hδ (mul_le_mul hb hw (by positivity) (Real.exp_pos _).le)
        (by positivity) (Real.exp_pos _).le) (sq_nonneg v)

theorem leak_factor {v : ℝ} (hv : 31000 ≤ v) :
    126 * (v^2 * (28.4/v) + 1) * exp (2*(2.1/v)^2 - (4.3 - 2*(2.1/v))^2/2) ≤ 0.4*v := by
  have hv0 : 0 < v := by linarith only [hv]
  have hd : 2.1/v ≤ 0.001 := (div_le_iff₀ hv0).2 (by linarith only [hv])
  have hsmall : 2*(2.1/v)^2 - (4.3 - 2*(2.1/v))^2/2 ≤ -9.2 := by
    linarith only [hd]
  have hlarge : 9200 ≤ exp 9.2 := by
    rw [show (9.2:ℝ) = (9:ℕ) * (1:ℝ) + 0.2 by norm_num, Real.exp_add, Real.exp_nat_mul]
    have h1 : 2.71 ≤ exp 1 := by linarith only [Real.exp_one_gt_d9]
    have h2 : 1.2 ≤ exp 0.2 := by linarith only [Real.add_one_le_exp 0.2]
    refine le_trans ?_ (mul_le_mul (pow_le_pow_left₀ (by positivity) h1 9) h2
      (by norm_num) (by positivity))
    norm_num
  have htail : exp (-9.2) ≤ 1 / 9200 := by
    rw [Real.exp_neg, ← one_div]
    exact one_div_le_one_div_of_le (by norm_num) hlarge
  have he := (Real.exp_le_exp.mpr hsmall).trans htail
  rw [show v^2 * (28.4/v) = 28.4*v by field_simp]
  exact (mul_le_mul_of_nonneg_left he (by positivity)).trans (by linarith only [hv])

private theorem contour_coefficient :
    (2 / log 2 + 4.8) * 82.6 * √(2 * π) / (2 * π) ≤ 350 := by
  have hl : 2 / log 2 ≤ 3.2 := by
    apply (div_le_iff₀ (Real.log_pos (by norm_num))).mpr
    linarith only [Real.log_two_gt_d9]
  have hs : √(2 * π) ≤ 3 :=
    Real.sqrt_le_iff.mpr ⟨by norm_num, by linarith only [Real.pi_lt_d6]⟩
  have hp : 6 ≤ 2 * π := by linarith only [Real.pi_gt_d6]
  calc
    _ ≤ (3.2 + 4.8 : ℝ) * 82.6 * 3 / 6 := by gcongr
    _ ≤ _ := by norm_num

theorem vertical_error {x : ℝ} (hx : 0 < x) (hv : 31000 ≤ √x) :
    x ^ (-(1 / 2) : ℝ) * Vg (-9.03/√x) (-37.43/√x) (2.1/√x) / (2*π) ≤ 1200 := by
  have hv0 : 0 < √x := Real.sqrt_pos.2 hx
  have hs : x ^ (-(1/2):ℝ) = 1 / √x := by
    rw [Real.rpow_neg hx.le, ← Real.sqrt_eq_rpow, one_div]
  let C := (2 / log 2 + 4.8) * 82.6 * √(2 * π) / (2 * π)
  have hc : C ≤ 350 := contour_coefficient
  have he : exp (4.515/√x) ≤ 3 := by
    refine le_trans (Real.exp_le_exp.mpr (show 4.515/√x ≤ 1 from
      (div_le_iff₀ hv0).mpr (by linarith only [hv]))) ?_
    linarith only [Real.exp_one_lt_d9]
  have he' : exp (18.715/√x) ≤ 3 := by
    refine le_trans (Real.exp_le_exp.mpr (show 18.715/√x ≤ 1 from
      (div_le_iff₀ hv0).mpr (by linarith only [hv]))) ?_
    linarith only [Real.exp_one_lt_d9]
  have hd := exp_tiny hv
  unfold Vg
  rw [hs, show -(-9.03/√x/2) = 4.515/√x by ring,
    show -(-37.43/√x/2) = 18.715/√x by ring]
  calc
    _ = C * exp ((2.1/√x)^2/8) * (exp (4.515/√x) + exp (18.715/√x))/2.1 := by
      dsimp [C]
      field_simp
    _ ≤ 350 * 1.001 * (3 + 3) / 2.1 := by gcongr
    _ ≤ _ := by norm_num


open GrhGoldbach.LocalLeak
open scoped ArithmeticFunction.vonMangoldt

theorem leak_bound {x : ℝ} (hx : 0 < x) (hv : 31000 ≤ √x) (hhi : x ≤ 10^15) :
    (∑' n : ℕ, Λ n * gsm (-9.03/√x) (-37.43/√x) (2.1/√x) (n/x)) -
    ∑ n ∈ Finset.Ioc ⌊x * exp (-(46.46/√x))⌋₊ ⌊x⌋₊,
      Λ n * gsm (-9.03/√x) (-37.43/√x) (2.1/√x) (n/x) ≤ 0.4*√x := by
  have hv0 : 0 < √x := Real.sqrt_pos.2 hx
  have hd : 0 < 2.1/√x := by positivity
  have hab : -37.43/√x ≤ -9.03/√x := div_le_div_of_nonneg_right (by norm_num) hv0.le
  have hlog : log x ≤ 63 := by
    have h := Real.log_le_log hx hhi
    rw [Real.log_pow, Real.log_ten_eq] at h
    norm_num only [Nat.cast_ofNat] at h
    linarith only [h, Real.log_two_lt_d9, Real.log_five_lt_d9]
  have hK : 2 * (2.1/√x) ≤ 4.3 := by
    rw [← mul_div_assoc, div_le_iff₀ hv0]
    linarith only [hv]
  have h := gaussian_leak_tsum hx hlog (by positivity : 0 ≤ 28.4/√x) hd hK
  rw [show -(4.3 * (2.1/√x)) - 28.4/√x - 4.3*(2.1/√x) = -(46.46/√x) by ring,
    show -(4.3 * (2.1/√x)) - 28.4/√x = -37.43/√x by ring,
    show -(4.3 * (2.1/√x)) = -9.03/√x by ring] at h
  have h' := leak_factor hv
  rw [Real.sq_sqrt hx.le] at h'
  refine le_trans ?_ (h.trans h')
  exact diff_sum_le_exterior (f := fun n : ℕ =>
    Λ n * gsm (-9.03/√x) (-37.43/√x) (2.1/√x) (n/x))
    (by simp) (fun _ => mul_nonneg ArithmeticFunction.vonMangoldt_nonneg
      (gsm_nonneg hd hab _)) (by positivity) hx.le

theorem inner_mass (rh : RiemannHypothesis) {x : ℝ} (hlo : 10^9 ≤ x)
    (hhi : x ≤ 132000000000000) :
    29750 < ∑ n ∈ Finset.Ioc ⌊x * exp (-(46.46/√x))⌋₊ ⌊x⌋₊,
      Λ n * gsm (-9.03/√x) (-37.43/√x) (2.1/√x) (n/x) := by
  have hx : 0 < x := by linarith only [hlo]
  have hv : 31000 ≤ √x :=
    (Real.le_sqrt (by norm_num) hx.le).mpr (by linarith only [hlo])
  have hvb : √x ≤ 11490000 :=
    Real.sqrt_le_iff.mpr ⟨by norm_num, by linarith only [hhi]⟩
  have hm := main_term hv
  rw [Real.sq_sqrt hx.le] at hm
  have hvrt := vertical_error hx hv
  have hd : 0 < 2.1/√x := by positivity
  have hab : -37.43/√x ≤ -9.03/√x := div_le_div_of_nonneg_right (by norm_num) (Real.sqrt_nonneg _)
  have he := (abs_le.mp (explicit_error_of_mellin rh hx hd hab (mellin_sum rh hv hvb))).1
  have hl := leak_bound hx hv (by linarith only [hhi])
  split at he
  · linarith only [hv, hm, hvrt, he, hl]
  · rename_i hn
    linarith only [hn, hm, hvrt, he, hl]

/-- A prime below each point in the designated range, via an RH estimate
with no tables of zeros and no arithmetic certificates. -/
theorem prime_below (rh : RiemannHypothesis) {x : ℝ} (hlo : 10^9 ≤ x)
    (hhi : x ≤ 132000000000000) :
    ∃ p : ℕ, p.Prime ∧ x - 46.46 * √x < p ∧ (p : ℝ) ≤ x := by
  have h0 : 0 < x := by linarith only [hlo]
  have hv := Real.sqrt_pos.2 h0
  let A := ⌊x * exp (-(46.46/√x))⌋₊
  let B := ⌊x⌋₊
  let w : ℕ → ℝ := fun n => gsm (-9.03/√x) (-37.43/√x) (2.1/√x) (n/x)
  have hw : ∀ n, w n ≤ 1 := fun _ =>
    gsm_le_one (by positivity) (div_le_div_of_nonneg_right (by norm_num) hv.le) _
  have hnon : ∑ n ∈ (Finset.Ioc A B).filter (fun n => ¬n.Prime), Λ n * w n ≤ 29750 := by
    have h := GrhGoldbach.LocalPowers.gaussian_nonprime_mass_le (x := x)
      (by linarith only [hlo]) (by linarith only [hhi]) w hw
    have hsub : ⌊x * exp (-(65.2/√x))⌋₊ ≤ A := by
      unfold A
      apply Nat.floor_mono
      gcongr
      norm_num
    apply le_trans _ h
    apply Finset.sum_le_sum_of_subset_of_nonneg
    · intro n hn
      obtain ⟨h₁,h₂⟩ := Finset.mem_filter.mp hn
      exact Finset.mem_filter.mpr ⟨Finset.mem_Ioc.mpr
        ⟨hsub.trans_lt (Finset.mem_Ioc.mp h₁).1, (Finset.mem_Ioc.mp h₁).2⟩, h₂⟩
    · intro n _ _
      exact mul_nonneg ArithmeticFunction.vonMangoldt_nonneg
        (gsm_nonneg (by positivity) (div_le_div_of_nonneg_right (by norm_num) hv.le) _)
  have hex : ∃ p ∈ Finset.Ioc A B, Nat.Prime p := by
    by_contra! h
    have heq : (Finset.Ioc A B).filter (fun n => ¬ n.Prime) = Finset.Ioc A B :=
      Finset.filter_true_of_mem h
    change ∑ n ∈ (Finset.Ioc A B).filter (fun n => ¬n.Prime), Λ n * w n ≤ _ at hnon
    rw [heq] at hnon
    exact (not_lt_of_ge hnon) (inner_mass rh hlo hhi)
  obtain ⟨p, hpm, hpp⟩ := hex
  obtain ⟨ha, hb⟩ := Finset.mem_Ioc.mp hpm
  have hl := mul_le_mul_of_nonneg_left (Real.add_one_le_exp (-(46.46/√x))) h0.le
  have hre : x * (-(46.46/√x) + 1) = x - 46.46 * √x := by
    field_simp [hv.ne']
    nlinarith only [Real.sq_sqrt h0.le]
  rw [hre] at hl
  have ha' : x * exp (-(46.46/√x)) < p := (Nat.floor_lt (by positivity)).mp ha
  exact ⟨p, hpp, hl.trans_lt ha', (Nat.le_floor_iff h0.le).mp hb⟩


open TernaryGoldbach

theorem upTo (rh : RiemannHypothesis) {B H : ℕ}
    (bin : BinaryGoldbachUpTo B) (hb : 500000004 ≤ B)
    (ht : H ≤ 132000000000000) (hw : 46.46 * √(H : ℝ) + 4 ≤ B) :
    TernaryGoldbachUpTo H := by
  intro n hn hn5 hnH
  obtain ⟨p, hp, hodd, hup, hlo⟩ :
      ∃ p : ℕ, p.Prime ∧ Odd p ∧ p + 4 ≤ n ∧ n ≤ p + B := by
    by_cases h : n ≤ B + 3
    · exact ⟨3, by decide, by decide, by rw [Nat.odd_iff] at hn; omega, by omega⟩
    let x : ℕ := n - 4
    have hb' : B ≤ x := by omega
    by_cases hmid : x < 10^9
    · obtain ⟨p,hp,hlo,hhi⟩ :=
        Nat.exists_prime_lt_and_le_two_mul (x / 2) (by omega)
      exact ⟨p, hp, hp.odd_of_ne_two (by omega), by omega, by omega⟩
    have hlo : 10^9 ≤ (x : ℝ) := by exact_mod_cast le_of_not_gt hmid
    have hxh : x ≤ H := by omega
    have hhi : (x : ℝ) ≤ 132000000000000 := by exact_mod_cast hxh.trans ht
    obtain ⟨p, hp, hleft, hright⟩ := prime_below rh hlo hhi
    have hw' : 46.46 * √(x : ℝ) + 4 ≤ B := by
      refine le_trans ?_ hw
      exact add_le_add (mul_le_mul_of_nonneg_left
        (Real.sqrt_le_sqrt (by exact_mod_cast hxh)) (by norm_num)) le_rfl
    have hu : p ≤ x := by exact_mod_cast hright
    have hl : x + 4 < p + B := by
      exact_mod_cast (show (x : ℝ) + 4 < (p : ℝ) + B from by linarith only [hw',hleft])
    exact ⟨p, hp, hp.odd_of_ne_two (by omega), by omega, by omega⟩
  have hev : Even (n - p) := by
    rw [Nat.odd_iff] at hn hodd
    rw [Nat.even_iff]
    omega
  obtain ⟨q,r,hq,hr,hqr⟩ := bin (n-p) hev (by omega) (by omega)
  exact ⟨p,q,r,hp,hq,hr,by omega⟩

theorem upTo132Bound (rh : RiemannHypothesis) {B : ℕ}
    (hb : 533825404 ≤ B) (bin : BinaryGoldbachUpTo B) : TernaryGoldbachUpTo 132000000000000 := by
  have hb' : (533825404 : ℝ) ≤ B := by exact_mod_cast hb
  refine upTo rh bin (by omega) (by decide) ?_
  have hs : √(132000000000000 : ℝ) ≤ 11490000 := by
    rw [Real.sqrt_le_iff]
    norm_num
  norm_num only [Nat.cast_ofNat]
  linarith only [hs,hb']

theorem upTo132e12 (rh : RiemannHypothesis)
    (bin : BinaryGoldbachUpTo 536870912) : TernaryGoldbachUpTo 132000000000000 :=
  upTo132Bound rh (by decide) bin

end SmallGoldbach.OneGap
