-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

public import Mathlib
import Submission.OAI.NumberTheory.ExtendedRiemannHypothesis.FormalConjectures

/-!
# The two analytic hypotheses used by ternary Goldbach

The OpenAI theorem for primitive Dirichlet characters excludes an explicit set
of integers. Every point in that set has nonpositive real part.
-/

public section

namespace GoldbachOpenAI

/-- Ordinary RH in Mathlib's formulation. -/
theorem rh : RiemannHypothesis :=
  OAI.NumberTheory.ExtendedRiemannHypothesis.riemannHypothesis

/-- Every open-strip zero of a primitive Dirichlet L-function has real part one half. -/
theorem grh (d : ℕ) [NeZero d] (χ : DirichletCharacter ℂ d) (hχ : χ.IsPrimitive)
    (s : ℂ) (hpos : 0 < s.re) (_hupper : s.re < 1) (hz : χ.LFunction s = 0) :
    s.re = 1 / 2 := by
  refine OAI.NumberTheory.GRH.generalized_riemann_hypothesis d χ hχ s hz ?_
  rintro ⟨m, hm, rfl⟩
  have hm' : m ≤ 0 := by
    unfold OAI.NumberTheory.GRH.trivialZeros at hm
    split_ifs at hm <;> obtain ⟨n, rfl⟩ := hm <;> omega
  rw [← Complex.ofReal_intCast, Complex.ofReal_re] at hpos
  exact (not_lt_of_ge (by exact_mod_cast hm' : (m : ℝ) ≤ 0)) hpos

end GoldbachOpenAI

end
