-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.SpectralPrice.Laws
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.Convexity
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.Copy.Cost
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.Entropy
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.FlatLaw
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.Triangle
public import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate.StrictComparison

@[expose] public section

/-!
# Unconditional spectral-space inputs

The tensor rate estimates imply all the spectral comparison laws.
-/

namespace OAI.NumberTheory.ExtendedRiemannHypothesis
open OAI.NumberTheory.ExtendedRiemannHypothesis.TensorRate

attribute [local instance] priceHull labelCopyBound

theorem spectralPrice : SpectralPrice where
  canon := priceCorrespondence
  world := priceHull
  placements := placementRules
  flat := flatLaw_of_jointConvexity jointConvexity triangleWidthLaw
  copy := entropyCopyLaw
  joint := jointConvexity
  triangle := triangleWidthLaw
  cloning := labelCopyBound
  widthScale := widthScale
  spectral := spectralComparison

end OAI.NumberTheory.ExtendedRiemannHypothesis
