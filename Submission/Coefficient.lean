-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.FourierEnergy
public import Submission.TernaryGoldbach.Helfgott.NonPrime

set_option autoImplicit true

@[expose] public section


open MeasureTheory TernaryGoldbach TernaryGoldbach.Helfgott Real Finset ArithmeticFunction
open scoped ArithmeticFunction
namespace GoldbachEnergy

noncomputable def integrand (N : ℕ) (x : ℝ) : ℂ := wave N x ^ 3 * e (-(N*x))

theorem coefficient (N : ℕ) (hn : 0<N) :
    (∫ x in Set.Ioc (0:ℝ) 1, integrand N x).re = tri (amp N) (amp N) (amp N) N := by
  let a := fun n : ℕ => (amp N n : ℂ)
  have hnon (n : ℕ) : 0 ≤ amp N n := mul_nonneg vonMangoldt_nonneg (Real.exp_pos _).le
  have ha : Summable (fun n => ‖a n‖) := by
    simpa [a, Real.norm_eq_abs, abs_of_nonneg (hnon _)] using
      amp_summable N (by exact_mod_cast hn)
  have hx := (circle_identity_tsum N ha ha ha).2
  have hi : (∫ x in Set.Ioc (0:ℝ) 1, integrand N x) =
      ∑ i ∈ range (N+1), ∑ j ∈ range (N+1), ∑ k ∈ range (N+1),
       if i+j+k=N then a i*a j*a k else 0 := by
    simpa only [integrand, wave, expTsum, pow_succ, pow_zero, one_mul, a] using hx
  rw [hi]
  simp [tri, a, ← Complex.ofReal_mul, apply_ite Complex.re]

private noncomputable def bad (n : ℕ) : ℝ := if n.Prime then 0 else Λ n
private theorem bad_nonneg (n : ℕ) : 0 ≤ bad n := by unfold bad; split <;> positivity

private theorem bad_sum (N : ℕ) :
    ∑ n ∈ range (N+1), bad n = Chebyshev.psi N - Chebyshev.theta N := by
  rw [Chebyshev.psi_sub_theta_eq_sum_not_prime, Nat.floor_natCast, sum_filter,
    Nat.range_succ_eq_Icc_zero, ← Finset.Ioc_insert_left (Nat.zero_le N), sum_insert (by simp)]
  simp [bad, Finset.mem_Ioc, ite_not]

private theorem all_sum (N : ℕ) :
    ∑ n ∈ range (N+1), Λ n = Chebyshev.psi N := by
  simp [Chebyshev.psi_eq_sum_Icc, Nat.range_succ_eq_Icc_zero]

theorem small_nonprime_sharp {N : ℕ} (hN : 132000000000000 ≤ N) (h : ¬IsSumOfThreePrimes N) :
    tri (amp N) (amp N) (amp N) N ≤ 12 * (N:ℝ) * √(N:ℝ) * Real.log N^2 := by
  classical
  let f := fun n : ℕ => (Λ n : ℝ)
  have hf (n : ℕ) : 0 ≤ f n := vonMangoldt_nonneg
  have ha (n : ℕ) : amp N n ≤ f n := by
    apply mul_le_of_le_one_right (hf n)
    exact Real.exp_le_one_iff.mpr (div_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (Nat.cast_nonneg _)) (Nat.cast_nonneg _))
  have ha0 (n : ℕ) : 0 ≤ amp N n := mul_nonneg (hf _) (exp_pos _).le
  have hp (i j k : ℕ) (hs : i+j+k=N) :
      amp N i*amp N j*amp N k ≤ bad i*f j*f k + f i*bad j*f k + f i*f j*bad k := by
    have hprod := mul_le_mul (mul_le_mul (ha i) (ha j) (ha0 j) (hf i)) (ha k) (ha0 k)
      (mul_nonneg (hf i) (hf j))
    have b1 := mul_nonneg (mul_nonneg (bad_nonneg i) (hf j)) (hf k)
    have b2 := mul_nonneg (mul_nonneg (hf i) (bad_nonneg j)) (hf k)
    have b3 := mul_nonneg (mul_nonneg (hf i) (hf j)) (bad_nonneg k)
    refine hprod.trans ?_
    by_cases hi : i.Prime
    · by_cases hj : j.Prime
      · have hk : ¬k.Prime := fun hp => h ⟨i,j,k,hi,hj,hp,hs⟩
        simp only [bad, hk, if_false, f] at *; linarith
      · simp only [bad, hj, if_false, f] at *; linarith
    · simp only [bad, hi, if_false, f] at *; linarith
  have hu : tri (amp N) (amp N) (amp N) N ≤
      tri bad f f N + tri f bad f N + tri f f bad N := by
    unfold tri
    simp only [← sum_add_distrib]
    refine sum_le_sum fun i _ => sum_le_sum fun j _ => sum_le_sum fun k _ => ?_
    by_cases hs : i+j+k=N <;> simp [hs, hp]
  have hNat : 1 ≤ N := by omega
  have hR : 1 ≤ (N:ℝ) := by exact_mod_cast hNat
  have hnR : (132000000000000:ℝ) ≤ N := by exact_mod_cast hN
  have hL := Real.log_nonneg hR
  have hup (n : ℕ) (hn : n ≤ N) : f n ≤ Real.log N := vonMangoldt_le_log_of_le hNat hn
  have h1 := tri_le bad_nonneg hf hf hup
  have h2 := tri_le hf bad_nonneg hf hup
  rw [tri_swap23 f f bad] at hu
  rw [bad_sum, show (∑ n ∈ range (N+1), f n) = Chebyshev.psi N from all_sum N] at h1 h2
  have hb := Chebyshev.psi_sub_theta_le hR
  have hall : Chebyshev.psi N ≤ 2*(N:ℝ) := by linarith [psi_affine (show 0 ≤ (N:ℝ) by positivity)]
  have hb0 : 0 ≤ 2*√(N:ℝ)*Real.log N := by positivity
  have hr := mul_le_mul_of_nonneg_right (mul_le_mul hb hall (Chebyshev.psi_nonneg _) hb0) hL
  rw [mul_comm (Chebyshev.psi N) (Chebyshev.psi N - Chebyshev.theta N)] at h2
  linarith
end GoldbachEnergy
