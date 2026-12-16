-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.UniformCharacter
public import Submission.WaveSharpGamma
public import Submission.PoissonZeros

set_option autoImplicit true

@[expose] public section

/-!
# Primitive character bounds using the smaller Poisson radius

Only the twisted critical-line contribution needs the improved estimate.
We keep the untwisted correction and the origin bound from the main proof.
The two zero estimates used here come directly from the proved counts
for the completed Dirichlet and zeta functions.
-/

open Real Complex Finset MeasureTheory Filter TernaryGoldbach TernaryGoldbach.Explicit
open scoped Topology
noncomputable section
namespace GoldbachEnergy.WaveSharp

def residueBound (q : ℕ) (N δ : ℝ) : ℝ :=
  Real.log (BP q 0/0.355)/Real.log (10/2)*‖Complex.log (N:ℂ)-Complex.log (twistRate δ)‖ +
    (Real.sqrt N * (1.045 * Real.sqrt ‖twistRate δ‖ * (Real.log ((q:ℝ)*‖twistRate δ‖)+4)) +
      1.254 * (Real.log q + 4))

private theorem rectangle {q : ℕ} [NeZero q] {Z : Finset ℂ} {ord : ℂ → ℕ}
    (cnt : JensenCount q Z ord) (po : PoissonCount q Z ord) (cls : ∀ s ∈ Z, s=0 ∨ s.re=1/2)
    {N : ℝ} (hn : 1 ≤ N) (δ : ℝ) :
    ‖∑ s ∈ Z, (ord s:ℂ)*(mellin (cancelledWeight N δ) s*(N:ℂ)^s)‖ ≤
      residueBound q N δ := by
  classical
  let S := Z.filter (fun s => s ≠ 0)
  let O := Z.filter (fun s => s = 0)
  let F := fun s : ℂ => (ord s:ℝ)*‖mellin (cancelledWeight N δ) s*(N:ℂ)^s‖
  have hS : S ⊆ Z := filter_subset _ _
  have hline (s : ℂ) (hs : s ∈ S) : s.re = 1/2 :=
    (cls s (hS hs)).resolve_left (mem_filter.mp hs).2
  have htw := sharp_of_count po S hS hline (twistRate δ) (PoissonWave.one_le_rate δ) (PoissonWave.inverse_norm_le_gap δ)
  have hone := po.estimate S hS hline (1:ℂ) (by simp) (by simp; linarith [Real.pi_gt_three])
  simp only [Complex.one_cpow,mul_one,norm_one,Real.sqrt_one] at hone
  have hc : ∑ s ∈ S, F s ≤
      Real.sqrt N * (1.045 * Real.sqrt ‖twistRate δ‖ * (Real.log ((q:ℝ)*‖twistRate δ‖)+4)) +
      1.254 * (Real.log q + 4) := by
    calc _ ≤ ∑ s ∈ S, (ord s:ℝ)*(Real.sqrt N*‖Complex.Gamma s*twistRate δ^(-s)‖+‖Complex.Gamma s‖) :=
          sum_le_sum fun s hs => mul_le_mul_of_nonneg_left (PoissonWave.critical_residue hn δ (hline s hs)) (by positivity)
         _ = Real.sqrt N*(∑ s ∈ S, (ord s:ℝ)*‖Complex.Gamma s*twistRate δ^(-s)‖)+
               ∑ s ∈ S, (ord s:ℝ)*‖Complex.Gamma s‖ := by
           simp_rw [mul_add, mul_left_comm (ord _:ℝ) (Real.sqrt N)]
           rw [sum_add_distrib,← mul_sum]
         _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left htw (Real.sqrt_nonneg _)) hone
  have hcount := cnt O (filter_subset _ _) 0 (r:=2) (by norm_num) (by norm_num)
    (fun s hs => by rw [(mem_filter.mp hs).2]; norm_num)
  have hO : ∑ s ∈ O, F s ≤ (Real.log (BP q 0/0.355)/Real.log (10/2))*‖Complex.log (N:ℂ)-Complex.log (twistRate δ)‖ := calc
    _ = ∑ s ∈ O, (ord s:ℝ)*‖Complex.log (N:ℂ)-Complex.log (twistRate δ)‖ := by
      apply sum_congr rfl; intro s hs; rw [(mem_filter.mp hs).2]
      simp [F,cancelled_mellin_zero hn]
    _ ≤ _ := by rw [← sum_mul]; exact mul_le_mul_of_nonneg_right hcount (norm_nonneg _)
  apply (norm_sum_le _ _).trans
  change ∑ s ∈ Z, _ ≤ _
  simp only [norm_mul (ord _:ℂ),Complex.norm_natCast]
  change ∑ s ∈ Z, F s ≤ _
  rw [← sum_filter_add_sum_filter_not Z (fun s => s=0)]
  exact add_le_add hO hc

def characterBound (q : ℕ) (D N δ : ℝ) : ℝ :=
  residueBound q N δ + PoissonWave.contourBudget D N δ/(2*π) + 7

private theorem close_contour {X I₀ : ℂ} {V R : ℝ}
    (h : ‖-X-(1/(2*π):ℂ)*I₀‖ ≤ R) (hi : ‖I₀‖ ≤ V) : ‖X‖ ≤ R+V/(2*π) := by
  let A := (1/(2*π):ℂ)*I₀
  have ha : ‖A‖ ≤ V/(2*π) := by
    dsimp only [A]; rw [norm_mul,norm_div,norm_one,norm_mul,Complex.norm_ofNat,Complex.norm_real,
      Real.norm_eq_abs,abs_of_pos Real.pi_pos,div_mul_eq_mul_div,one_mul]
    exact div_le_div_of_nonneg_right hi (by positivity)
  change ‖-X-A‖ ≤ R at h
  calc ‖X‖ = ‖-X-A+A‖ := by rw [sub_add_cancel,norm_neg]
       _ ≤ _ := (norm_add_le _ _).trans (add_le_add h ha)

theorem nonprincipal_wave_error {q : ℕ} [NeZero q] {χ : DirichletCharacter ℂ q}
    (hp : χ.IsPrimitive) (hχ : χ ≠ 1)
    (grh : ∀ s : ℂ, 0 < s.re → s.re < 1 → χ.LFunction s=0 → s.re=1/2)
    {N : ℝ} (hn : 1 ≤ N) (β : ℝ) :
    ‖Schar χ (fun n => (amp N n:ℂ)) β‖ ≤ characterBound q (DN q) N (N*β) := by
  let δ := N*β
  obtain ⟨T,_,hl⟩ := cancelled_character_formula hp hχ hn δ
  have hb := le_of_tendsto' ((continuous_norm.tendsto _).comp hl)
    (fun k => rectangle (character_count hp hχ (T k)) (poisson_character_count hp hχ (T k))
      (fun _ hs => critical_or_zero hp hχ grh hs) hn δ)
  have h := close_contour hb (cancelled_left_integral hp hχ hn δ)
  rw [Schar_sub_unit χ (by linarith : 0<N) β] at h
  let X := Schar χ (fun n => (amp N n:ℂ)) β
  let U := Schar χ (fun n => (amp 1 n:ℂ)) 0
  change ‖X-U‖ ≤ _ at h
  have hu := unit_character_bound χ
  change ‖U‖ ≤ 6 at hu
  have ht := norm_add_le (X-U) U
  rw [sub_add_cancel] at ht
  change ‖X‖ ≤ _
  unfold characterBound PoissonWave.contourBudget
  linarith only [ht,h,hu]

theorem principal_wave_error (rh : RiemannHypothesis) {N : ℝ} (hn : 1≤N) (β : ℝ) :
    ‖Schar (1 : DirichletCharacter ℂ 1) (fun n => (amp N n:ℂ)) β-principalWave N 1 β‖ ≤
      characterBound 1 3 N (N*β) := by
  let δ := N*β
  obtain ⟨T,_,hl⟩ := cancelled_zeta_formula hn β
  have hb := le_of_tendsto' ((continuous_norm.tendsto _).comp hl)
    (fun k => rectangle (zeta_count (T k)) (poisson_zeta_count (T k))
      (fun _ hs => zeta_critical_or_zero rh hs) hn δ)
  let X := Schar (1 : DirichletCharacter ℂ 1) (fun n => (amp N n:ℂ)) β
  let U := Schar (1 : DirichletCharacter ℂ 1) (fun n => (amp 1 n:ℂ)) 0
  let P := principalWave N 1 β
  rw [Schar_sub_unit _ (by linarith : 0<N) β] at hb
  change ‖P-1-(X-U)-_‖ ≤ _ at hb
  rw [show P-1-(X-U) = -((X-P)-(U-1)) by ring] at hb
  have h := close_contour hb (cancelled_zeta_left_integral hn δ)
  have hu := unit_character_bound (1 : DirichletCharacter ℂ 1)
  change ‖U‖ ≤ 6 at hu
  have hU : ‖U-1‖ ≤ 7 := by have h' := norm_sub_le U 1; rw [norm_one] at h'; linarith
  have ht := norm_add_le ((X-P)-(U-1)) (U-1)
  rw [sub_add_cancel] at ht
  change ‖X-P‖ ≤ _
  unfold characterBound PoissonWave.contourBudget
  linarith only [ht,h,hU]

end GoldbachEnergy.WaveSharp
