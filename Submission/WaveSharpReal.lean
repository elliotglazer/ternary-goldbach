-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib

set_option autoImplicit true

@[expose] public section

/-!
# Improving the Poisson radius

The main bound uses the radius `r` itself. A smaller radius gives
a better constant in front of the largest error term. The Poisson
identity needs radius at least one, so we choose `max 1 (5*r/6)`.
The extra lower bound on the hyperbolic cosine handles the small
ordinates where the radius has been clipped to one.
-/

open Real
noncomputable section
namespace GoldbachEnergy.WaveSharp

def radius (r : ℝ) : ℝ := max 1 (5*r/6)

theorem one_le_radius (r : ℝ) : 1 ≤ radius r := le_max_left _ _

theorem radius_le {r : ℝ} (hr : 1 ≤ r) : radius r ≤ r :=
  max_le hr (by linarith only [hr])

private theorem exp_lower {x : ℝ} (hx : 0 ≤ x) :
    5/6 + 6/5*x^2 ≤ 5/6*Real.exp x := by
  have h := Real.sum_le_exp_of_nonneg hx 5
  norm_num [Finset.sum_range_succ, Nat.factorial] at h
  have hs : 0 ≤ x*(x-7/4)^2*(x/24+5/16) := by positivity
  linarith only [h,hs,hx,sq_nonneg x]

private theorem exp_lower_quarter {x : ℝ} (hx : 1/4 ≤ x) :
    1 + x^2 ≤ 5/6*Real.exp x := by
  have hx0 : 0 ≤ x := by linarith only [hx]
  have h := Real.sum_le_exp_of_nonneg hx0 4
  norm_num [Finset.sum_range_succ, Nat.factorial] at h
  have hs : 0 ≤ (x-1/4)*((x-2)^2/6 + x/120 + 0.16875) :=
    mul_nonneg (sub_nonneg.mpr hx) (by positivity)
  linarith only [h,hs]

theorem scale {r : ℝ} (hr : 1 ≤ r) (t : ℝ)
    (h : 6/5 ≤ r ∨ 1/4 ≤ |t|/r) :
    (radius r)^2+t^2 ≤ 5/6*(r*radius r)*Real.exp (|t|/r) := by
  have hr0 : 0 < r := by linarith only [hr]
  let x := |t|/r
  have hx : 0 ≤ x := by dsimp [x]; positivity
  have hx2 : r^2*x^2 = t^2 := by
    dsimp only [x]
    rw [← mul_pow, mul_div_cancel₀ _ hr0.ne', sq_abs]
  rcases le_total (6/5) r with hlarge|hsmall
  · rw [radius, max_eq_right (by linarith only [hlarge] : 1 ≤ 5*r/6)]
    linarith only [hx2, mul_le_mul_of_nonneg_left (exp_lower hx) (sq_nonneg r)]
  · by_cases hh : 6/5 ≤ r
    · rw [radius, max_eq_right (by linarith only [hh] : 1 ≤ 5*r/6)]
      linarith only [hx2, mul_le_mul_of_nonneg_left (exp_lower hx) (sq_nonneg r)]
    have hx' : 1/4 ≤ x := h.resolve_left hh
    rw [radius, max_eq_left (by linarith only [hsmall] : 5*r/6 ≤ 1)]
    rcases le_total (r*x^2) 1 with h1|h1
    · linarith only [hx2, mul_le_mul_of_nonneg_left (exp_lower_quarter hx') hr0.le,
        mul_nonneg (sub_nonneg.mpr hr) (sub_nonneg.mpr h1)]
    · linarith only [hx2, mul_le_mul_of_nonneg_left (exp_lower hx) hr0.le,
        mul_nonneg (sub_nonneg.mpr hsmall) (sub_nonneg.mpr
          (by linarith only [h1] : 5/6 ≤ r*x^2))]

theorem scale_small {r t : ℝ} (hr : 1 ≤ r) (hs : r ≤ 6/5)
    (ht : |t|/r ≤ 1/4) : 1+t^2 ≤ 17/16*r := by
  have hr0 : 0 < r := by linarith only [hr]
  have hs' := (div_le_iff₀ hr0).mp ht
  have h := pow_le_pow_left₀ (abs_nonneg _) hs' 2
  rw [sq_abs] at h
  linarith only [h, mul_nonneg (sub_nonneg.mpr hr)
    (sub_nonneg.mpr (by linarith only [hs] : r ≤ 16))]

theorem hyperbolic_lower {r θ : ℝ} (hr : 1 ≤ r) (hs : r ≤ 6/5)
    (hg : 1/r ≤ π/2 - |θ|) (t : ℝ) :
    5/3 * Real.exp (2*θ*t) ≤ 2 * Real.cosh (π*t) := by
  have hr0 : 0 < r := by linarith only [hr]
  let x := |t| / r
  have hx : 0 ≤ x := div_nonneg (abs_nonneg _) hr0.le
  have he : |t| = r*x := (mul_div_cancel₀ |t| hr0.ne').symm
  have hx' := mul_le_mul_of_nonneg_right hg (abs_nonneg t)
  rw [div_mul_eq_mul_div,one_mul] at hx'
  have hθ := (le_abs_self (θ*t)).trans_eq (abs_mul θ t)
  have ht : π*|t| ≤ 4*x := by
    rw [he, ← mul_assoc]
    exact mul_le_mul_of_nonneg_right
      ((mul_le_mul Real.pi_lt_d6.le hs hr0.le (by norm_num)).trans (by norm_num)) hx
  have e₁ : 1+2*x ≤ Real.exp (π*|t|-2*θ*t) := by
    rw [add_comm]
    exact (Real.add_one_le_exp _).trans
      (Real.exp_le_exp.mpr (by linarith only [hθ,hx']))
  have e₂ : 2-6*x ≤ 3*Real.exp (-(π*|t|)-2*θ*t) := by
    have h := mul_le_mul_of_nonneg_right Real.exp_one_lt_three.le
      (Real.exp_pos (-(π*|t|)-2*θ*t)).le
    rw [← Real.exp_add] at h
    apply le_trans _ h
    apply le_trans _ (Real.add_one_le_exp _)
    linarith only [hθ,hx',ht]
  have he' : 5/3 ≤ Real.exp (π*|t|-2*θ*t) + Real.exp (-(π*|t|)-2*θ*t) :=
    by linarith only [e₁,e₂]
  apply (mul_le_mul_of_nonneg_right he' (Real.exp_pos (2*θ*t)).le).trans_eq
  rw [add_mul, ← Real.exp_add, ← Real.exp_add, sub_add_cancel, sub_add_cancel,
    ← Real.cosh_abs (π*t), abs_mul, abs_of_pos Real.pi_pos, Real.cosh_eq]
  ring

end GoldbachEnergy.WaveSharp
