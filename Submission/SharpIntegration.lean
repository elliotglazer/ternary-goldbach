-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.SharpAtoms
public import Submission.PatchedModel

set_option autoImplicit true

/-!
# Integration over the disjoint major windows
-/

public section


open Real MeasureTheory Finset TernaryGoldbach

noncomputable section
namespace GoldbachEnergy

theorem interior_atom_period_sharp {N : ℝ} (hn : 132000000000000 ≤ N) {q b : ℕ}
    (hq : q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb : b ∈ arcNumerators q) (h : q ≠ 1) :
    Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b = arcAtom N q b := by
  have hq0 : 0<q := (Finset.mem_Icc.mp hq).1
  obtain ⟨hbr,hc⟩ := mem_filter.mp hb
  have hbr' := mem_range.mp hbr
  have hb0 : 0<b := by
    by_contra! hh
    have : b=0 := by omega
    subst b; simp_all
  let r := reducedCentre q b hq0 hc
  have hr : (r:ℝ) = (b:ℝ)/q := by rw [Rat.cast_def]; simp [r,reducedCentre]
  have h0 : (0:ℝ)<r := hr.symm ▸ div_pos (by exact_mod_cast hb0) (by exact_mod_cast hq0)
  have h1 : (r:ℝ)<1 := by rw [hr,div_lt_one (by exact_mod_cast hq0)]; exact_mod_cast hbr'
  have hl : (r.den:ℝ) ≤ modulusCutoff N :=
    (Nat.le_floor_iff (by unfold modulusCutoff; positivity)).mp (Finset.mem_Icc.mp hq).2
  have hi := interior_window_sharp hn hl (by exact_mod_cast h0 : 0<r) (by exact_mod_cast h1 : r<1)
  apply Set.inter_eq_right.mpr
  intro x hx
  have hx' : x ∈ window N r := by
    unfold window; rw [hr,show r.den=q by rfl]; simpa only [arcAtom,ite_eq_right h] using hx
  exact ⟨(hi hx').1,(hi hx').2.le⟩

theorem radius_one_small_sharp {N : ℝ} (hn : 132000000000000 ≤ N) : radius N 1 < 1/2 := by
  have hn' : 0<N := lt_of_lt_of_le (by norm_num) hn
  have hl := log_132e12 hn
  have hQ := sharp_cutoff_ge_one hn
  have hs := separation_budget_sharp hn
  have hq2 := pow_le_pow_left₀ zero_le_one hQ 2
  have hh := mul_le_mul_of_nonneg_left hq2 (by linarith : 0≤4*Real.log N)
  simp only [one_pow,mul_one] at hh
  simp only [radius,Nat.totient_one,Nat.cast_one,one_mul]
  apply (div_lt_iff₀ hn').mpr; linarith

theorem endpoint_atom_period_sharp {N : ℝ} (hn : 132000000000000 ≤ N) :
    Set.Ioc (0:ℝ) 1 ∩ arcAtom N 1 0 =
    Set.Ioc 0 (radius N 1) ∪ Set.Icc (1-radius N 1) 1 := by
  have h := radius_one_small_sharp hn
  ext x
  simp only [arcAtom,Set.mem_inter_iff,Set.mem_union,Set.mem_Ioc,Set.mem_Icc]
  constructor
  · rintro ⟨h1,h2|h2⟩
    · exact Or.inl ⟨h1.1,h2.2⟩
    · exact Or.inr h2
  · rintro (h1|h1)
    · exact ⟨⟨h1.1,by linarith [h1.2]⟩,Or.inl ⟨h1.1.le,h1.2⟩⟩
    · exact ⟨⟨by linarith [h1.1],h1.2⟩,Or.inr h1⟩

theorem patched_on_atom_sharp {N : ℕ} (hn : 132000000000000 ≤ N) {q b : ℕ}
    (hq : q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb : b ∈ arcNumerators q)
    {x : ℝ} (hx : x ∈ arcAtom N q b) : patchedModel N x = localModel N q b x := by
  classical
  have hr : (132000000000000 : ℝ) ≤ N := by exact_mod_cast hn
  have vanish {r a : ℕ} (hr' : r ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (ha : a ∈ arcNumerators r)
      (hd : (q,b) ≠ (r,a)) : (arcAtom N r a).indicator (localModel N r a) x=0 := by
    exact Set.indicator_of_notMem (fun h => Set.disjoint_left.mp (indexed_atoms_disjoint_sharp hr hq hb hr' ha hd) hx h) _
  unfold patchedModel
  rw [sum_eq_single_of_mem q hq (fun r hr' hne => sum_eq_zero (fun a ha => vanish hr' ha
    (fun he => hne (congrArg Prod.fst he).symm)))]
  rw [sum_eq_single_of_mem b hb (fun a ha hne => vanish hq ha (fun he => hne (congrArg Prod.snd he).symm)),
    Set.indicator_of_mem hx]

private theorem measure_atom (N : ℝ) (q b : ℕ) : MeasurableSet (arcAtom N q b) := by
  unfold arcAtom; split
  · exact measurableSet_Icc.union measurableSet_Icc
  · exact measurableSet_Icc

/-- Integrate a function over the major set by summing the indexed atoms. -/
theorem integral_major_atoms_sharp {N : ℕ} (hn : 132000000000000 ≤ N) {F : ℝ → ℂ}
    (hi : ∀ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∀ b ∈ arcNumerators q,
      IntegrableOn F (Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b) volume) :
    (∫ x in Set.Ioc (0:ℝ) 1 \ minorArcs N, F x) =
      ∑ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∑ b ∈ arcNumerators q,
        ∫ x in Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b, F x := by
  classical
  have hr : (132000000000000 : ℝ) ≤ N := by exact_mod_cast hn
  let A := fun q b => Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b
  have hm (q b : ℕ) : MeasurableSet (A q b) := measurableSet_Ioc.inter (measure_atom _ _ _)
  have hd {q r b a : ℕ} (hq : q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb : b ∈ arcNumerators q)
      (hr' : r ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (ha : a ∈ arcNumerators r) (hne : (q,b) ≠ (r,a)) :
      Disjoint (A q b) (A r a) :=
    (indexed_atoms_disjoint_sharp hr hq hb hr' ha hne).mono Set.inter_subset_right Set.inter_subset_right
  rw [major_eq_atoms_sharp hr]
  change (∫ x in ⋃ q ∈ _, ⋃ b ∈ arcNumerators q, A q b, F x) = _
  rw [integral_biUnion_finset]
  · apply sum_congr rfl; intro q hq
    apply integral_biUnion_finset
    · exact fun b _ => hm q b
    · intro b hb a ha hne
      exact hd hq hb hq ha (fun e => hne (congrArg Prod.snd e))
    · exact hi q hq
  · exact fun q _ => (arcNumerators q).measurableSet_biUnion (fun b _ => hm q b)
  · intro q hq r hr' hne
    apply Set.disjoint_left.mpr
    intro x hx hy
    obtain ⟨b,hb⟩ := Set.mem_iUnion.mp hx
    obtain ⟨hb,hx⟩ := Set.mem_iUnion.mp hb
    obtain ⟨a,ha⟩ := Set.mem_iUnion.mp hy
    obtain ⟨ha,hy⟩ := Set.mem_iUnion.mp ha
    exact Set.disjoint_left.mp (hd hq hb hr' ha (fun e => hne (congrArg Prod.fst e))) hx hy
  · exact fun q hq => integrableOn_finset_iUnion.mpr (hi q hq)

/-- A uniform error estimate over individual arcs holds on the major set. -/
theorem patched_pointwise_sharp {N : ℕ} (hn : 132000000000000 ≤ N) {E : ℝ}
    (he : ∀ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∀ b ∈ arcNumerators q,
      ∀ x ∈ Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b, ‖wave N x - localModel N q b x‖ ≤ E) :
    ∀ x ∈ Set.Ioc (0:ℝ) 1 \ minorArcs N, ‖wave N x - patchedModel N x‖ ≤ E := by
  have hr : (132000000000000 : ℝ) ≤ N := by exact_mod_cast hn
  intro x hx
  rw [major_eq_atoms_sharp hr] at hx
  simp only [Set.mem_iUnion] at hx
  obtain ⟨q,hq,b,hb,hx⟩ := hx
  rw [patched_on_atom_sharp hn hq hb hx.2]
  exact he q hq b hb x hx

end GoldbachEnergy
