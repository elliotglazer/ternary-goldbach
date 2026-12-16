-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.Spec
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.Bound
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.TwistMain
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.CapacityMain
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.FitUnfoldProof
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.FitAddProof
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror.MeanWidth
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.SpectralPrice.Existence

@[expose] public section

/-!
# The mirror bound

Unconditional synthesis.
-/

namespace OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror

open scoped OAI.NumberTheory.ExtendedRiemannHypothesis.SpectralPrice

theorem mirrorBound : MirrorBound := by
  have := OAI.NumberTheory.ExtendedRiemannHypothesis.spectralPrice
  have := widLaw_of_rates SpectralPrice.triangle SpectralPrice.flat
  exact @mirrorBound_of _ _ unfold_pages
    (Twist.statement SpectralPrice.copy (Capacity.controlledVectors add_point))

end OAI.NumberTheory.ExtendedRiemannHypothesis.Reflection.Mirror
