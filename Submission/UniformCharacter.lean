-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.UniformResidues
public import Submission.ZetaCount
public import Submission.LeftIntegral
public import Submission.TwistedWeights

set_option autoImplicit true

@[expose] public section

/-!
# Bound for the shifted line integral
-/

open Real Complex MeasureTheory Filter TernaryGoldbach TernaryGoldbach.Explicit
open scoped Topology
noncomputable section
namespace GoldbachEnergy.PoissonWave

def contourBudget (D N δ : ℝ) : ℝ :=
  leftCoeff D*Real.sqrt (2*π)*(Real.sqrt ‖twistRate δ‖+Real.sqrt N)*N^(-(1/2):ℝ)*
    (2/gapAngle (twistRate δ))

end GoldbachEnergy.PoissonWave
