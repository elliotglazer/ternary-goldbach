-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.PoissonContour
public import Submission.TernaryGoldbach.Explicit.ExplicitBoundGen

set_option autoImplicit true

@[expose] public section

/-!
# Good heights with polynomial growth

The generic rectangle formula only requires an exponentially growing bound
on L, which by itself is too large for two resolvents. Use the polynomial
bound on the same discs to obtain a boundary estimate of order log² T.
-/

open Complex Set Filter TernaryGoldbach.Explicit
open scoped Real Topology Interval
noncomputable section
namespace GoldbachEnergy.Poisson

theorem log23_ge_one (k : ℕ) : 1 ≤ Real.log ((k:ℝ)+23) := by
  rw [Real.le_log_iff_exp_le (by positivity)]
  linarith [Real.exp_one_lt_d9, Nat.cast_nonneg (α := ℝ) k]

theorem contours_of_growth {f : ℂ → ℂ} {C : ℝ} (hC : 0 < C)
    (h : ∀ k : ℕ, 23 ≤ k → ∃ T M : ℝ, (k:ℝ) ≤ T ∧
      0 ≤ M ∧ M ≤ C * Real.log ((k:ℝ)+23)^2 ∧ OnSquare f T M) :
    SmallContours f := by
  intro A ε hε
  have hlim : Tendsto (fun k : ℕ => Real.log ((k : ℝ) + 23) ^ 2 / (1 * ((k : ℝ) + 23) + 0)) atTop (𝓝 0) :=
    (Real.tendsto_pow_log_div_mul_add_atTop 1 0 2 one_ne_zero).comp
      (tendsto_atTop_add_const_right _ 23 tendsto_natCast_atTop_atTop)
  have hsmall := (tendsto_order.mp hlim).2 (ε / (2*C)) (by positivity)
  obtain ⟨k,hk1,hk2,hk3⟩ := (hsmall.and ((eventually_ge_atTop 23).and
    (eventually_ge_atTop ⌈A⌉₊))).exists
  have hk23 : (23:ℝ) ≤ k := by exact_mod_cast hk2
  obtain ⟨T,M,hT,hM,hb,hs⟩ := h k hk2
  refine ⟨T,M,by linarith, (Nat.le_ceil A).trans ((by exact_mod_cast hk3 : (⌈A⌉₊:ℝ) ≤ k).trans hT),
    hM, ?_, hs⟩
  simp only [one_mul, add_zero] at hk1
  rw [div_lt_iff₀ (by linarith : 0 < T)]
  rw [div_lt_div_iff₀ (by positivity) (by positivity)] at hk1
  nlinarith only [hb, hk1, mul_le_mul_of_nonneg_left (show (k:ℝ)+23 ≤ 2*T by linarith) hε.le]

theorem zeta_contours : SmallContours xiF := by
  apply contours_of_growth (C := C3 + 2714) (by linarith [C3_nonneg])
  intro k hk
  obtain ⟨T,hT,hgood⟩ := good_heightD ldatum_zeta2 k
  refine ⟨T,MX k,hT.1,MX_nonneg k,?_,fun _ h1 h2 h3 =>
    xiF_sq_bound (by omega) hT hgood h1 h2 h3⟩
  have h := one_le_pow₀ (log23_ge_one k) (n := 2)
  nlinarith only [MX_le k, h, mul_le_mul_of_nonneg_left h C3_nonneg]

variable {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}

theorem polyLDatum (hp : χ.IsPrimitive) (hχ : χ ≠ 1) :
    LDatum χ.LFunction (BP q) (Real.log (BP q 22/0.355)) C3 := by
  have d := polyDatum_L hp hχ
  have h := ldatum_L hp hχ
  refine ⟨d.diff, d.center_ge, ?_, d.bound, d.B_ge, d.B_mono, ?_,
    (d.log_pos _).le, h.nz_strip, h.nz_right, h.right_bound⟩
  · intro T
    have h1 := norm_LFunction_two_le χ (s := 2 + T*I) (by simp)
    have h2 := one_le_BP (N := q) T
    have hpi := Real.pi_lt_d2
    nlinarith [Real.pi_pos]
  · intro T
    have h1 := d.log_mono (T := T) (T' := 22+|T|)
      (by rw [abs_of_nonneg (by positivity : (0:ℝ) ≤ 22+|T|)]; linarith)
    have h2 := d.growth 22 |T| (by norm_num) (abs_nonneg _)
    linarith [abs_nonneg T]

private theorem bp_scaling (q k : ℕ) [NeZero q] :
    BP q ((k:ℝ)+1) ≤ BP q 22 * ((k:ℝ)+23)^11 := by
  unfold BP
  rw [abs_of_nonneg (by positivity), abs_of_nonneg (by norm_num : (0:ℝ) ≤ 22),
    show (10:ℝ) = (10:ℕ) by norm_num, Real.rpow_natCast, Real.rpow_natCast]
  have hk : (0:ℝ) ≤ k := by positivity
  calc
    _ ≤ 1400*(q:ℝ)^9*(q+1)*((22+22)*((k:ℝ)+23))*
        ((1.25*(22+11))*((k:ℝ)+23))^10 := by
      gcongr _ * ?_ * ?_ ^ 10 <;> linarith
    _ = _ := by ring

theorem HkD_growth (hp : χ.IsPrimitive) (hχ : χ ≠ 1) :
    ∃ C : ℝ, 0 < C ∧ ∀ k : ℕ, 0 ≤ HkD (BP q) k ∧
      HkD (BP q) k ≤ C * Real.log ((k:ℝ)+23)^2 := by
  let D := Real.log (BP q 22/0.355)+11
  let A := 4/Real.log (10/6)/Real.log 2
  let B := 2/Real.log 2 + 4.8
  have d := polyDatum_L hp hχ
  have ha : 0 < Real.log (10/6) := Real.log_pos (by norm_num)
  have hb : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hD : 0 < D := by dsimp [D]; linarith [d.log_pos 22]
  have hA : 0 < A := by dsimp [A]; positivity
  have hB : 0 < B := by dsimp [B]; positivity
  refine ⟨D*(A*D+B),by positivity,?_⟩
  intro k
  set P := Real.log (BP q ((k:ℝ)+1)/0.355) with hP
  set L := Real.log ((k:ℝ)+23) with hL
  have h1 : 1 ≤ L := log23_ge_one k
  have hL0 : 0 < L := by linarith
  have hP0 : 0 < P := d.log_pos _
  have hbound : P ≤ D*L := by
    have hg : 0 < BP q ((k:ℝ)+1) := lt_of_lt_of_le zero_lt_one (d.B_ge _)
    have hg' : 0 < BP q 22 := lt_of_lt_of_le zero_lt_one (d.B_ge _)
    have hlog := Real.log_le_log (div_pos hg (by norm_num : (0:ℝ) < 0.355))
      (div_le_div_of_nonneg_right (bp_scaling q k) (by norm_num))
    rw [mul_div_right_comm, Real.log_mul (by positivity) (by positivity), Real.log_pow] at hlog
    rw [Nat.cast_ofNat] at hlog
    have hshift := mul_le_mul_of_nonneg_left h1 (d.log_pos 22).le
    rw [hL] at hshift
    dsimp [D]
    rw [hP,hL]
    linarith only [hlog,hshift]
  have he : HkD (BP q) k = P*(A*P+B) := by
    unfold HkD
    dsimp [A,B]
    rw [hP]
    ring
  rw [he]
  refine ⟨by positivity, ?_⟩
  calc
    _ ≤ D*L*((A*D+B)*L) := by
      apply mul_le_mul hbound _ (by positivity) (by positivity)
      nlinarith only [mul_le_mul_of_nonneg_left hbound hA.le, mul_le_mul_of_nonneg_left h1 hB.le]
    _ = _ := by ring

end GoldbachEnergy.Poisson
