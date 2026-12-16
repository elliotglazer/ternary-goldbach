-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.SharpContour
public import Submission.FullWaveComparison

set_option autoImplicit true

@[expose] public section

/-!
# A uniform Fourier estimate from the Poisson zero majorant

Unlike pointwise tables of heights and conductors, this bound is expressed
only in `N` and the product `q * ‖twistRate (N*β)‖`. In particular the same
statement applies to every rational approximation used on both kinds of arc.
-/

open Real TernaryGoldbach TernaryGoldbach.Explicit
noncomputable section
namespace GoldbachEnergy

private theorem sharp_level_one_eq {d : ℕ} (hd : d=1) (χ : DirichletCharacter ℂ d) (a : ℕ → ℂ) (β : ℝ) :
    Schar χ a β = Schar (1 : DirichletCharacter ℂ 1) a β := by
  subst d
  unfold Schar
  congr 1; ext n
  rw [Subsingleton.elim (n : ZMod 1) 1,map_one,map_one]

/-- Under RH and primitive Dirichlet GRH, the smaller Poisson radius lets us
control all rational approximations in the Laplace window. -/
theorem sharp_wave_error (rh : RiemannHypothesis)
    (grh : ∀ (d : ℕ) [NeZero d] (χ : DirichletCharacter ℂ d), χ.IsPrimitive →
      ∀ s : ℂ, 0 < s.re → s.re < 1 → χ.LFunction s=0 → s.re=1/2)
    {N : ℝ} (hn : 1 ≤ N) (hl : 31 ≤ Real.log N) : SharpWaveAt N := by
  intro q hq β b hb hx
  have hq' : (1:ℝ) ≤ q := by exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne q)
  have hr := PoissonWave.one_le_rate (N*β)
  apply le_trans _ (WaveSharp.collect hn hl hq' hr hx)
  apply wave_from_primitive_characters hn β hb
  intro ψ
  classical
  by_cases h : ψ=1
  · subst ψ
    rw [ite_eq_left rfl,inv_one,sharp_level_one_eq DirichletCharacter.conductor_one]
    apply (WaveSharp.principal_wave_error rh hn β).trans
    exact WaveSharp.char_allowance hn hl (Nat.pos_of_ne_zero (NeZero.ne q))
      (by linarith only [Real.log_nonneg hq']) hx
  · rw [ite_eq_right h,sub_zero]
    let ξ := ψ⁻¹
    let _ : NeZero ξ.conductor := ⟨ξ.conductor_ne_zero⟩
    have hp := ξ.primitiveCharacter_isPrimitive
    have hξ : ξ.primitiveCharacter ≠ 1 := by
      intro e
      have hd : ξ.conductor = 1 := (DirichletCharacter.isPrimitive_def _).mp hp ▸
        (DirichletCharacter.eq_one_iff_conductor_eq_one.mp e)
      have h' := DirichletCharacter.eq_one_iff_conductor_eq_one.mpr hd
      exact h (by simpa [ξ] using h')
    have hdq := Nat.le_of_dvd (Nat.pos_of_ne_zero (NeZero.ne q)) ξ.conductor_dvd_level
    have hd : (1:ℝ) ≤ ξ.conductor := by exact_mod_cast Nat.pos_of_ne_zero ξ.conductor_ne_zero
    apply (WaveSharp.nonprincipal_wave_error hp hξ (grh _ _ hp) hn β).trans
    exact WaveSharp.char_allowance hn hl hdq
      (UniformScalar.log_conductor_bound hd (by exact_mod_cast hdq)) hx


end GoldbachEnergy
