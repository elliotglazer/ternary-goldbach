-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PrincipalWave
public import Submission.RegularizedMellin

set_option autoImplicit true

@[expose] public section

noncomputable section
namespace GoldbachEnergy

/-- The allowance from the smaller Poisson radius. -/
def sharpError (N X : ℝ) : ℝ :=
  1.045 * Real.sqrt (N*X) * (Real.log X+4) + 580*X + 7*(Real.log N)^2*Real.sqrt X

def SharpWaveAt (N : ℝ) : Prop :=
  ∀ (q : ℕ) [NeZero q] (β : ℝ) (b : ZMod q), IsUnit b →
    (q:ℝ) * ‖twistRate (N*β)‖ ≤ 3.55 * Real.sqrt N →
    ‖wave N (b.val/q+β) - principalWave N q β‖ ≤ sharpError N ((q:ℝ) * ‖twistRate (N*β)‖)

end GoldbachEnergy
