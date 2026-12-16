-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.OAI.NumberTheory.Transcendence.Schanuel.TensorHeight.Obstruction
import Submission.OAI.NumberTheory.Transcendence.Arith.Geometry.Transference
import Submission.OAI.NumberTheory.Transcendence.Schanuel.TensorPrice.Square
import Submission.OAI.NumberTheory.Transcendence.Schanuel.TensorHeight.Existence
import Submission.OAI.NumberTheory.Transcendence.Schanuel.Cube.Amplification
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.DiskPanel
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.DiskRouting
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.Final
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.GrammarStep
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.HostSimulate
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.PatchFinish
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.PhaseA
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.PhaseBOutput
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.SeparatorConstruction
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.SeparatorMeso
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.SeparatorNumeric
import Submission.OAI.NumberTheory.Transcendence.Tensor.Diagonal.SeparatorTree
import Submission.OAI.NumberTheory.Transcendence.Tensor.Robust.Final
import Submission.OAI.NumberTheory.Transcendence.Tensor.Tropical.Crossing
import Submission.OAI.NumberTheory.Transcendence.Tensor.WireGeometry.Crossing
import Submission.OAI.NumberTheory.Transcendence.Tensor.WireGeometry.Kirsz

/-!
# A tensor profile with a height obstruction

Combine the diagonal estimates with the geometric price bounds and
transference. Cube amplification then provides the height obstruction.
-/

namespace OAI.NumberTheory.ExtendedRiemannHypothesis.Price.Height

open OAI.NumberTheory.Transcendence Tensor Diagonal WireGeometry
open OAI.NumberTheory.Transcendence.Schanuel

private theorem noCrossing : NoCrossing := by
  have panels := @HasPanelCert.assemblyStep HasNames.assemblyStep
  have compression := @PatchImpliesCompression.assemblyStep panels
    HasOpenLift.assemblyStep SparseGenus.assemblyStep HasSeparator.assemblyStep
  have meso := @HasMeso.assemblyStep Graded.Numeric.assemblyStep
  have phaseA := @CompressionImpliesPhaseA.assemblyStep SparseGenus.assemblyStep meso
  exact NoCrossing.assemblyStep Host.assemblyStep CrossingImpliesPatch.assemblyStep
    compression phaseA Recut.assemblyStep

/-- A tight conic profile with a height obstruction on each number field containing `i`. -/
public theorem heightObstruction : TensorHeight.HeightObstruction := by
  have block := @Tropical.assemblyStepBlock PriceGeometry.assemblyStep
    MetricResults.assemblyStep noCrossing
  have laws := @TensorPrice.of_estimates Arith.TransferLaws.assemblyStep
    (@RobustPrice.assemblyStep block) PriceGeometry.assemblyStep
  exact TensorHeight.HeightObstruction.of_estimates laws (@Cube.of_estimates laws)

end OAI.NumberTheory.ExtendedRiemannHypothesis.Price.Height
