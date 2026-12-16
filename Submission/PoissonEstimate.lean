-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.CriticalGamma
public import Mathlib.Analysis.Real.Pi.Bounds

set_option autoImplicit true

@[expose] public section

/-!
# A Poisson majorant for the critical Mellin transform

A weighted count on the critical line gives a uniform estimate at every
rational center and at every offset. Only the real part of a logarithmic
derivative at a point to the right of the pole is needed for the count.
-/

open Real Complex Finset
noncomputable section
namespace GoldbachEnergy

/-- Uniform Mellin estimate in the normalization of the cancelled weight. -/
def PoissonEstimate (q : ℕ) (Z : Finset ℂ) (ord : ℂ → ℕ) : Prop :=
  ∀ (S : Finset ℂ), S ⊆ Z → (∀ s ∈ S, s.re = 1/2) →
  ∀ z : ℂ, 1 ≤ ‖z‖ → 1/‖z‖ ≤ π/2 - |z.arg| →
    ∑ s ∈ S, (ord s : ℝ)*‖Complex.Gamma s*z^(-s)‖ ≤
      1.254 * Real.sqrt ‖z‖ * (Real.log ((q : ℝ)*‖z‖)+4)

/-- Twice the real part of the resolvent at a critical zero. -/
def poissonWeight (r t : ℝ) : ℝ := 2*r/(r^2 + t^2)

/-- This version only involves logarithmic derivatives and zero ordinates. -/
def PoissonCount (q : ℕ) (Z : Finset ℂ) (ord : ℂ → ℕ) : Prop :=
  ∀ (S : Finset ℂ), S ⊆ Z → (∀ s ∈ S, s.re = 1/2) →
  ∀ r : ℝ, 1 ≤ r →
    ∑ s ∈ S, (ord s : ℝ) * poissonWeight r s.im ≤ Real.log ((q : ℝ)*r)+4

private theorem exp_lower {x : ℝ} (hx : 0 ≤ x) : 1+x^2 ≤ Real.exp x := by
  have h := Real.sum_le_exp_of_nonneg hx 4
  norm_num [Finset.sum_range_succ, Nat.factorial] at h
  nlinarith only [h, hx, mul_nonneg hx (sq_nonneg (x-3/2))]

private theorem exp_poisson {r : ℝ} (hr : 0 < r) (t : ℝ) :
    Real.exp (-(|t|/r)) ≤ r^2/(r^2+t^2) := by
  have h := exp_lower (div_nonneg (abs_nonneg t) hr.le)
  rw [div_pow, sq_abs] at h
  rw [Real.exp_neg]
  apply (inv_anti₀ (by positivity) h).trans_eq
  have hr2 : 0 < r^2 + t^2 := by positivity
  field_simp

theorem critical_gamma_poisson {s z : ℂ} (hs : s.re = 1/2) (hz : 1 ≤ ‖z‖)
    (hg : 1/‖z‖ ≤ π/2 - |z.arg|) :
    ‖Complex.Gamma s*z^(-s)‖ ≤
      1.254 * Real.sqrt ‖z‖ * poissonWeight ‖z‖ s.im := by
  have hr : 0 < ‖z‖ := by linarith
  have h := critical_gamma_rate s.im (norm_pos_iff.mp hr)
  have he : critical s.im = s := by apply Complex.ext <;> simp [critical, hs]
  rw [he] at h
  have hx : Real.exp (-((π/2-|z.arg|)*|s.im|)) ≤ ‖z‖^2/(‖z‖^2+s.im^2) := by
    refine (Real.exp_le_exp.mpr ?_).trans (exp_poisson hr s.im)
    have hmul := mul_le_mul_of_nonneg_right hg (abs_nonneg s.im)
    rw [div_mul_eq_mul_div, one_mul] at hmul
    exact neg_le_neg hmul
  have hp : Real.sqrt (2*π) ≤ 2.508 := by
    rw [Real.sqrt_le_left (by norm_num)]; linarith [Real.pi_lt_d6]
  refine h.trans ((mul_le_mul (div_le_div_of_nonneg_right hp (by positivity)) hx
    (Real.exp_pos _).le (by positivity)).trans_eq ?_)
  unfold poissonWeight
  have hsqrt := Real.sqrt_pos.mpr hr
  have hden : 0 < ‖z‖^2 + s.im^2 := by positivity
  field_simp
  rw [Real.sq_sqrt hr.le]
  ring

theorem PoissonCount.estimate {q : ℕ} {Z : Finset ℂ} {ord : ℂ → ℕ}
    (cnt : PoissonCount q Z ord) : PoissonEstimate q Z ord := by
  intro S hS hline z hz hg
  apply le_trans _ (mul_le_mul_of_nonneg_left (cnt S hS hline ‖z‖ hz) (by positivity))
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun s hs => ?_
  have hh := mul_le_mul_of_nonneg_left (critical_gamma_poisson (hline s hs) hz hg)
    (Nat.cast_nonneg (α := ℝ) (ord s))
  exact hh.trans_eq (by ring)

end GoldbachEnergy
