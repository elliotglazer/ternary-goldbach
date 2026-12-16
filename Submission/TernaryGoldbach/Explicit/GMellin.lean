-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.TernaryGoldbach.Explicit.MellinRotate
public import Mathlib.Analysis.MellinInversion

set_option autoImplicit true

@[expose] public section


/-!
# The twisted Gaussian as a Mellin transform

The identity at `δ = 0` supplies the change of variables for the Gamma bound.
-/

open Complex MeasureTheory Set Filter Asymptotics
open scoped Real Topology

namespace TernaryGoldbach.Explicit

/-- `t² e^{−t²/2} e(δt)`. -/
noncomputable def fδ (δ t : ℝ) : ℂ :=
  ((t ^ 2 * Real.exp (-t ^ 2 / 2) : ℝ) : ℂ) * cexp (2 * π * I * δ * t)

theorem mellin_fδ (δ : ℝ) (s : ℂ) : mellin (fδ δ) s = Gr s δ 0 := by
  rw [Gr_zero_eq, mellin]
  rfl

end TernaryGoldbach.Explicit
