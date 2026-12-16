-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.SharpFourier
import Submission.MiniGoldbachOne
import Submission.OneGap
import Submission.SharpWave

set_option autoImplicit true

/-!
# From RH and primitive Dirichlet GRH to ternary Goldbach

At the transition both arguments cover the endpoint. The small argument
uses an RH prime-interval theorem and a checked binary prefix. The circle
method uses the same uniform error bound on every arc and at both scales.
-/

namespace GoldbachFinite

public theorem small (rh : RiemannHypothesis) :
    TernaryGoldbach.TernaryGoldbachUpTo 132000000000000 :=
  SmallGoldbach.OneGap.upTo132e12 rh (SmallGoldbach.Grid.MiniGoldbachOneReady.binary (by decide))

public theorem ternary_of_grh (rh : RiemannHypothesis)
    (grh : ∀ (d : ℕ) [NeZero d] (χ : DirichletCharacter ℂ d), χ.IsPrimitive →
      ∀ s : ℂ, 0 < s.re → s.re < 1 → χ.LFunction s = 0 → s.re = 1 / 2) :
    TernaryGoldbach.Statement :=
  TernaryGoldbach.statement_of_upTo_of_from (small rh)
    (GoldbachEnergy.ternary_of_uniform_fourier
      (fun hn hl => GoldbachEnergy.sharp_wave_error rh grh hn hl))

end GoldbachFinite
