-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.ArcMeasure
public import Submission.ArcTranslation

set_option autoImplicit true

/-!
# The local and piecewise principal models
-/

@[expose] public section


open Real MeasureTheory Finset TernaryGoldbach

noncomputable section
namespace GoldbachEnergy

def localModel (N q b : ℕ) (x : ℝ) : ℂ :=
  if q=1 ∧ radius N 1 < x then principalWave N 1 (x-1)
  else principalWave N q (x-(b:ℝ)/q)

def patchedModel (N : ℕ) (x : ℝ) : ℂ :=
  ∑ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∑ b ∈ arcNumerators q,
    (arcAtom N q b).indicator (localModel N q b) x

theorem continuous_translatedCube {N : ℕ} (hn : 0<N) (q : ℕ) (a : ℝ) :
    Continuous (translatedCube N q a) := by
  have hp : Continuous (principalWave N q) := by
    unfold principalWave
    apply Continuous.div continuous_const
    · fun_prop
    · intro x h
      have hr := congrArg Complex.re h
      simp [Nat.ne_of_gt hn] at hr
  unfold translatedCube
  exact ((hp.comp (continuous_id.sub continuous_const)).pow 3).mul
    (continuous_e.comp (continuous_const.mul continuous_id).neg)

end GoldbachEnergy
