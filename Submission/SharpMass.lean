-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.SharpIntegral
public import Submission.SharpWaveAt

set_option autoImplicit true

/-!
# From a uniform majorant to Parseval's bound

At the rational point zero, the principal wave has value exactly N.
Only the error at X = 1 is needed. The lower threshold here also
accommodates the half scale.
-/

@[expose] public section
open Real
noncomputable section
namespace GoldbachEnergy

theorem uniform_error_one {N : ℝ} (hn : 66000000000000 ≤ N) :
    sharpError N 1 ≤ 0.001*N := by
  have hn0 : 0 < N := by linarith
  have hs : (8000000 : ℝ) ≤ √N := Real.le_sqrt_of_sq_le (by linarith)
  have hlog : Real.log N ≤ √N/100 := by
    have hp := Real.sqrt_pos.mpr hn0
    have hh := log_le_sub_one_of_pos (show 0 < √N/1000 by positivity)
    rw [Real.log_div hp.ne' (by norm_num), Real.log_sqrt hn0.le] at hh
    linarith [Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 1000)]
  have hp := Real.log_nonneg (show 1 ≤ N by linarith)
  have hsq := pow_le_pow_left₀ hp hlog 2
  unfold sharpError
  rw [mul_one, Real.log_one, Real.sqrt_one]
  nlinarith only [hs, hsq, Real.sq_sqrt hn0.le, mul_le_mul_of_nonneg_left hs (Real.sqrt_nonneg N)]

theorem mass_of_uniform {N : ℝ} (hn : 66000000000000 ≤ N) (hw : SharpWaveAt N) :
    MassBound N := by
  have hs : (1:ℝ) ≤ √N := Real.le_sqrt_of_sq_le (by linarith)
  have hu : IsUnit (0 : ZMod 1) := by
    rw [Subsingleton.elim (0 : ZMod 1) 1]
    exact isUnit_one
  have eq : (1:ℕ) * ‖twistRate (N*0)‖ = (1:ℝ) := by simp [twistRate]
  have he := hw 1 0 0 hu (by rw [eq]; linarith)
  rw [eq] at he
  have h0 : ‖wave N 0 - principalWave N 1 0‖ ≤ 0.001 * N := by
    simpa using he.trans (uniform_error_one hn)
  have hp : ‖principalWave N 1 0‖ ≤ N := by
    simpa using norm_principal N 1 0 (by linarith) (by decide)
  unfold MassBound
  linarith only [norm_sub_norm_le (wave N 0) (principalWave N 1 0), h0, hp]

theorem energy_of_uniform {N : ℝ} (hn : 132000000000000 ≤ N)
    (hl : 32.5 ≤ Real.log N) (hw : SharpWaveAt N) (hh : SharpWaveAt (N/2)) :
    EnergyBound N :=
  uniform_energy (by linarith) hl (mass_of_uniform (by linarith) hw)
    (mass_of_uniform (by linarith) hh)

end GoldbachEnergy
