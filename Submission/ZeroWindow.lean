-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.CharacterFormula
public import Submission.TernaryGoldbach.Explicit.ZeroSums

set_option autoImplicit true

@[expose] public section


open Real Complex Finset TernaryGoldbach.Explicit
noncomputable section
namespace GoldbachEnergy

/-- A Jensen bound for the number of zeros, counted with multiplicity, in a disk. -/
def JensenCount (q : ℕ) (Z : Finset ℂ) (ord : ℂ → ℕ) : Prop :=
  ∀ (S : Finset ℂ), S ⊆ Z → ∀ c : ℝ, ∀ {r : ℝ}, 0 < r → r < 10 →
    (∀ s ∈ S, ‖s-(2+c*I)‖ ≤ r) →
    ∑ s ∈ S, (ord s : ℝ) ≤ Real.log (BP q c/0.355)/Real.log (10/r)

theorem character_count {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}
    (hp : χ.IsPrimitive) (hχ : χ ≠ 1) (T : ℝ) : JensenCount q (zerosRect χ T) (multRect χ T) :=
  fun S hS v _ hr hr10 hball => sum_multRect_le hp hχ S hS v hr hr10 hball

end GoldbachEnergy
