-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonSlope
public import Submission.PoissonSquares

set_option autoImplicit true

@[expose] public section

/-!
# Uniform critical-zero estimate for the two exponential Mellin weights

These bounds apply to any finite subfamily of the zeros on the line.
The conversion from a rectangle of all zeros to its critical subfamily is
the step where the caller uses GRH.
-/

open TernaryGoldbach.Explicit
noncomputable section
namespace GoldbachEnergy

theorem poisson_character_count {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}
    (hp : χ.IsPrimitive) (hχ : χ ≠ 1) (T : ℝ) :
    PoissonCount q (zerosRect χ T) (multRect χ T) :=
  Poisson.count_of_entire
    (DirichletCharacter.differentiable_completedLFunction hχ)
    (DirichletCharacter.differentiable_LFunction hχ)
    (Poisson.completed_strip hp hχ) (Poisson.completed_order hχ)
    (Poisson.character_contours hp hχ) (Poisson.character_slope hp hχ) T

theorem poisson_zeta_count (T : ℝ) :
    PoissonCount 1 (zerosRectD zetaF T) (multRectD zetaF T) :=
  Poisson.count_of_entire differentiable_xiF differentiable_zetaF
    (fun _ h => xiF_zero_re h) Poisson.zeta_order
    Poisson.zeta_contours Poisson.zeta_slope T

theorem poisson_zeta_count_large (T : ℝ) (S : Finset ℂ) (hS : S ⊆ zerosRectD zetaF T)
    (hline : ∀ s ∈ S, s.re = 1/2) (r : ℝ) (hr : 10 ≤ r) :
    ∑ s ∈ S, (multRectD zetaF T s : ℝ) * poissonWeight r s.im ≤ Real.log r - 1 :=
  (Poisson.sum_le_slope differentiable_xiF differentiable_zetaF
    (fun _ h => xiF_zero_re h) Poisson.zeta_order Poisson.zeta_contours
    T S hS hline r (by linarith)).trans (Poisson.zeta_slope_large r hr)

theorem poisson_character {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}
    (hp : χ.IsPrimitive) (hχ : χ ≠ 1) (T : ℝ) :
    PoissonEstimate q (zerosRect χ T) (multRect χ T) :=
  (poisson_character_count hp hχ T).estimate

theorem poisson_zeta (T : ℝ) :
    PoissonEstimate 1 (zerosRectD zetaF T) (multRectD zetaF T) :=
  (poisson_zeta_count T).estimate


end GoldbachEnergy
