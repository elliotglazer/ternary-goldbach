-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.FourierEnergy

set_option autoImplicit true

/-!
# Energy from the zero Fourier coefficient

At two scales we bound the entire second moment by using only the mass at zero.
The inequalities are uniform in the scale and do not involve a numerical grid.
-/

@[expose] public section

open MeasureTheory Real Finset Filter ArithmeticFunction TernaryGoldbach
open scoped ArithmeticFunction Topology
noncomputable section
namespace GoldbachEnergy

def MassBound (N : ℝ) : Prop := ‖wave N 0‖ ≤ 1.001 * N

private theorem amp_ge_zero (N : ℝ) (n : ℕ) : 0 ≤ amp N n :=
  mul_nonneg vonMangoldt_nonneg (exp_pos _).le

theorem sum_amp_of_mass {N : ℝ} (hn : 0 < N) (hm : MassBound N) (s : Finset ℕ) :
    ∑ n ∈ s, amp N n ≤ 1.001 * N := by
  have hx : wave N 0 = ((∑' n, amp N n : ℝ) : ℂ) := by
    simp only [wave, mul_zero, e_zero, mul_one, Complex.ofReal_tsum]
  unfold MassBound at hm
  rw [hx, Complex.norm_real, Real.norm_eq_abs] at hm
  exact ((amp_summable N hn).sum_le_tsum s (fun n _ => amp_ge_zero N n)).trans
    ((le_abs_self _).trans hm)

private theorem mass_weight_point (N : ℝ) (hN : 0<N) (n : ℕ) (hn : 0<n) :
    Λ n^2*exp (-2*n/N) ≤ Real.log N*(Λ n*exp (-(2/N))^n) +
      0.14*(Λ n*exp (-(1/N))^n) := by
  let t := (n:ℝ)/N
  have ht : 0<t := by dsimp [t]; positivity
  have hlog := Real.log_le_sub_one_of_pos ht
  dsimp only [t] at hlog
  rw [Real.log_div (by positivity) hN.ne'] at hlog
  have hΛ : (Λ n:ℝ) ≤ Real.log N + (t-1) := by dsimp [t]; linarith [vonMangoldt_le_log (n := n)]
  have he2 : exp (-2) ≤ (0.14:ℝ) := by
    rw [Real.exp_neg,show (2:ℝ) = (2:ℕ)*1 by norm_num,Real.exp_nat_mul,inv_le_comm₀ (by positivity) (by norm_num)]
    nlinarith [pow_le_pow_left₀ (by norm_num : (0:ℝ)≤2.7) (show (2.7:ℝ) ≤ exp 1 by linarith [Real.exp_one_gt_d9]) 2]
  have hlin : t-1 ≤ exp (t-2) := by linarith [Real.add_one_le_exp (t-2)]
  have he : (t-1)*exp (-2*t) ≤ 0.14*exp (-t) := by
    calc _ ≤ exp (t-2)*exp (-2*t) := mul_le_mul_of_nonneg_right hlin (exp_pos _).le
         _ = exp (-2)*exp (-t) := by rw [← exp_add,← exp_add]; congr 1; ring
         _ ≤ _ := mul_le_mul_of_nonneg_right he2 (exp_pos _).le
  have h1 : Λ n*exp (-2*t) ≤ Real.log N*exp (-2*t)+0.14*exp (-t) := by
    linarith [mul_le_mul_of_nonneg_right hΛ (exp_pos (-2*t)).le]
  have hmul := mul_le_mul_of_nonneg_left h1 (vonMangoldt_nonneg (n := n))
  rw [← exp_nat_mul,← exp_nat_mul]
  rw [show (n:ℝ)*(-(2/N)) = -2*t by dsimp [t]; ring,
    show (n:ℝ)*(-(1/N)) = -t by dsimp [t]; ring,
    show -2*(n:ℝ)/N = -2*t by dsimp [t]; ring]
  linarith

theorem partial_fourier_energy {N : ℝ} (hn : 0 < N) (hl : 32.5 ≤ Real.log N)
    (hm : MassBound N) (hh : MassBound (N/2)) (k : ℕ) :
    ∫ α in Set.Ioc (0:ℝ) 1, ‖expSum k (fun n => (amp N n:ℂ)) α‖^2 ≤
      0.505*N*Real.log N := by
  rw [setIntegral_norm_sq_expSum]
  have hpt (n : ℕ) : ‖(amp N n : ℂ)‖^2 ≤
      Real.log N * amp (N/2) n + 0.14 * amp N n := by
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (amp_ge_zero _ _)]
    rcases n.eq_zero_or_pos with rfl | hp
    · simp [amp]
    have h := mass_weight_point N hn n hp
    rw [← exp_nat_mul, ← exp_nat_mul] at h
    unfold amp
    rw [mul_pow, ← Real.exp_nat_mul]
    convert h using 1 <;> push_cast <;> ring_nf
  have h := sum_le_sum (s := range (k+1)) (fun i _ => hpt i)
  rw [sum_add_distrib, ← mul_sum, ← mul_sum] at h
  have h1 := mul_le_mul_of_nonneg_left (sum_amp_of_mass (by positivity) hh (range (k+1)))
    (show 0 ≤ Real.log N by linarith)
  have h2 := sum_amp_of_mass hn hm (range (k+1))
  linarith only [h, h1, h2, mul_le_mul_of_nonneg_left hl hn.le, hn]

/-- A common L² budget for both the major and the minor arcs. -/
theorem uniform_energy {N : ℝ} (hn0 : 0 < N) (hl : 32.5 ≤ Real.log N)
    (hm : MassBound N) (hh : MassBound (N/2)) :
    ∫ α in Set.Ioc (0:ℝ) 1, ‖wave N α‖^2 ≤ 0.505*N*Real.log N := by
  let s := Set.Ioc (0:ℝ) 1
  let P := fun (k : ℕ) => expSum k (fun n => (amp N n:ℂ))
  have hp (k : ℕ) : Continuous (P k) := continuous_expSum _ _
  have pointwise (α : ℝ) : Tendsto (fun k => P k α) atTop (𝓝 (wave N α)) := by
    have hs : Summable (fun n : ℕ => (amp N n : ℂ)*e (n*α)) := by
      apply Summable.of_norm_bounded (amp_summable N hn0)
      intro n; simp [norm_e, Real.norm_eq_abs, abs_of_nonneg (amp_ge_zero N n)]
    exact hs.hasSum.tendsto_sum_nat.comp (tendsto_add_atTop_nat 1)
  have bound (k : ℕ) (α : ℝ) : ‖P k α‖ ≤ 1.001*N := by
    unfold P expSum
    apply le_trans (norm_sum_le ..)
    simpa only [norm_mul, norm_e, mul_one, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (amp_ge_zero _ _)] using sum_amp_of_mass hn0 hm (range (k+1))
  have ht := tendsto_integral_of_dominated_convergence (μ := volume.restrict s)
    (F := fun k α => ‖P k α‖^2) (f := fun α => ‖wave N α‖^2)
    (fun _ => (1.001*N)^2)
    (fun k => ((hp k).norm.pow 2).aestronglyMeasurable)
    (by dsimp [s]; exact integrableOn_const measure_Ioc_lt_top.ne)
    (fun k => ae_of_all _ fun α => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
      exact pow_le_pow_left₀ (norm_nonneg _) (bound k α) 2)
    (ae_of_all _ fun α => (pointwise α).norm.pow 2)
  exact le_of_tendsto ht (Eventually.of_forall (partial_fourier_energy hn0 hl hm hh))

end GoldbachEnergy
