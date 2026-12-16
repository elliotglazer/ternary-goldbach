-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.SharpSeparation

set_option autoImplicit true

/-!
# Major arc measure and partition at the lower cutoff
-/

public section


open Real Set Finset MeasureTheory

noncomputable section
namespace GoldbachEnergy

theorem major_in_atoms_sharp {N : ℝ} (hn : 132000000000000 ≤ N) :
    Set.Ioc (0:ℝ) 1 \ minorArcs N ⊆
      ⋃ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ⋃ b ∈ arcNumerators q, arcAtom N q b := by
  intro α hα
  have hh : α ∈ centralArcs N := by
    by_contra h; exact hα.2 ⟨hα.1,h⟩
  obtain ⟨⟨r,hr⟩,hx⟩ := mem_iUnion.mp hh
  have hxu : α ∈ Set.Icc (0:ℝ) 1 := ⟨hα.1.1.le,hα.1.2⟩
  have hc := centre_in_unit_sharp hn hr hxu hx
  have hq : r.den ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊ := Finset.mem_Icc.mpr ⟨r.pos,Nat.le_floor hr⟩
  refine mem_iUnion.mpr ⟨r.den,mem_iUnion.mpr ⟨hq,?_⟩⟩
  have hn0 := Rat.num_nonneg.mpr hc.1
  have hcoef : ((r.num.natAbs:ℕ):ℝ) = r.num := by
    have h := congrArg (fun a : ℤ => (a:ℝ)) (Int.natAbs_of_nonneg hn0)
    simpa only [Int.cast_natCast] using h
  have hfrac : (r:ℝ) = (r.num.natAbs:ℝ)/r.den := by rw [Rat.cast_def,hcoef]
  by_cases hd : r.den = 1
  · refine mem_iUnion.mpr ⟨0,mem_iUnion.mpr ⟨by simp [arcNumerators,hd],?_⟩⟩
    simp only [arcAtom,hd,ite_true]
    have hnum : r.num.natAbs ≤ 1 := by
      have h' : (r:ℝ)≤1 := by exact_mod_cast hc.2
      rw [hfrac,hd,Nat.cast_one,div_one] at h'; exact_mod_cast h'
    have hv : r.num.natAbs = 0 ∨ r.num.natAbs = 1 := by omega
    obtain hh|hh := hv
    · left; refine ⟨hxu.1,?_⟩; simpa [hd,hfrac,hh] using hx.2
    · right; refine ⟨?_,hxu.2⟩; simpa [hd,hfrac,hh] using hx.1
  · have hr1 : r<1 := lt_of_le_of_ne hc.2 (fun e => hd (by simp [e]))
    have hbound : r.num.natAbs < r.den := by
      have h' : (r:ℝ)<1 := by exact_mod_cast hr1
      rw [hfrac,div_lt_iff₀ (by exact_mod_cast r.pos),one_mul] at h'
      exact_mod_cast h'
    refine mem_iUnion.mpr ⟨r.num.natAbs,mem_iUnion.mpr ⟨mem_filter.mpr ⟨mem_range.mpr hbound,r.reduced.symm⟩,?_⟩⟩
    simpa only [arcAtom,ite_eq_right hd,← hfrac] using hx

theorem major_length_sharp {N : ℝ} (hn : 132000000000000 ≤ N) :
    volume.real (Set.Ioc (0:ℝ) 1 \ minorArcs N) ≤ 4.4*(Real.log N)^3/N := by
  let Q := ⌊modulusCutoff N⌋₊
  let Iq := Finset.Icc 1 Q
  have hn0 : 0<N := lt_of_lt_of_le (by norm_num) hn
  have hR := radius_nonneg (le_trans (by norm_num) hn : 1≤N)
  have hfin (q b : ℕ) : volume (arcAtom N q b) < ⊤ := by
    unfold arcAtom; split
    · exact measure_union_lt_top measure_Icc_lt_top measure_Icc_lt_top
    · exact measure_Icc_lt_top
  have hlen (q b : ℕ) : volume.real (arcAtom N q b) ≤ 2*radius N q := by
    unfold arcAtom; split
    · rename_i h; subst q
      apply (measureReal_union_le _ _).trans
      rw [Real.volume_real_Icc_of_le (hR _),Real.volume_real_Icc_of_le (by linarith [hR 1])]
      linarith
    · rw [Real.volume_real_Icc_of_le (by linarith [hR q])]; linarith
  have heach (q : ℕ) (hq : q ∈ Iq) : volume.real (⋃ b ∈ arcNumerators q, arcAtom N q b) ≤ 4*Real.log N/N := by
    apply (measureReal_biUnion_finset_le _ _).trans
    apply (sum_le_sum (fun b _ => hlen q b)).trans_eq
    rw [sum_const,nsmul_eq_mul,show (arcNumerators q).card=q.totient from rfl]
    have hf : (q.totient:ℝ)≠0 := by exact_mod_cast (Nat.totient_pos.mpr (Finset.mem_Icc.mp hq).1).ne'
    unfold radius; field_simp; ring
  apply (measureReal_mono (major_in_atoms_sharp hn) (by
    apply ne_of_lt; apply measure_biUnion_lt_top Iq.finite_toSet; intro q _
    exact measure_biUnion_lt_top (arcNumerators q).finite_toSet (fun b _ => hfin q b))).trans
  apply (measureReal_biUnion_finset_le _ _).trans
  apply (sum_le_sum heach).trans
  rw [sum_const,nsmul_eq_mul]
  have hQ : (Q:ℝ) ≤ 1.1*(Real.log N)^2 := Nat.floor_le (by unfold modulusCutoff; positivity)
  have hL := Real.log_pos (show 1<N by linarith)
  simp only [Iq,Nat.card_Icc,Nat.add_sub_cancel]
  calc _ ≤ (1.1*(Real.log N)^2)*(4*Real.log N/N) := mul_le_mul_of_nonneg_right hQ (by positivity)
       _ = _ := by ring

private theorem real_centre (q b : ℕ) (hq : 0<q) (hb : q.Coprime b) :
    ((reducedCentre q b hq hb : ℚ):ℝ) = (b:ℝ)/q := by
  rw [Rat.cast_def]; simp [reducedCentre]

theorem major_eq_atoms_sharp {N : ℝ} (hn : 132000000000000 ≤ N) :
    Set.Ioc (0:ℝ) 1 \ minorArcs N =
      ⋃ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ⋃ b ∈ arcNumerators q, Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b := by
  ext x
  constructor
  · intro hx
    obtain ⟨q,hq⟩ := mem_iUnion.mp (major_in_atoms_sharp hn hx)
    obtain ⟨hq,hidx⟩ := mem_iUnion.mp hq
    obtain ⟨b,hb⟩ := mem_iUnion.mp hidx
    obtain ⟨hb,ha⟩ := mem_iUnion.mp hb
    exact mem_iUnion.mpr ⟨q,mem_iUnion.mpr ⟨hq,mem_iUnion.mpr ⟨b,mem_iUnion.mpr ⟨hb,hx.1,ha⟩⟩⟩⟩
  · intro hx
    obtain ⟨q,hq⟩ := mem_iUnion.mp hx
    obtain ⟨hq,hidx⟩ := mem_iUnion.mp hq
    obtain ⟨b,hb⟩ := mem_iUnion.mp hidx
    obtain ⟨hb,hx,ha⟩ := mem_iUnion.mp hb
    have hlim : (q:ℝ) ≤ modulusCutoff N := (Nat.le_floor_iff (by unfold modulusCutoff; positivity)).mp (Finset.mem_Icc.mp hq).2
    have hq0 : 0<q := (Finset.mem_Icc.mp hq).1
    have hred := (mem_filter.mp hb).2
    have take (r : ℚ) (hr : (r.den:ℝ)≤ modulusCutoff N) (hwin : x ∈ window N r) : x ∈ centralArcs N :=
      mem_iUnion.mpr ⟨⟨r,hr⟩,hwin⟩
    refine ⟨hx,fun hm => hm.2 ?_⟩
    by_cases h : q=1
    · subst q; rw [arcAtom,ite_eq_left rfl] at ha
      have hR := radius_nonneg (le_trans (by norm_num) hn : 1≤N) 1
      rcases ha with ha|ha
      · apply take 0 (by simpa using hlim)
        change x ∈ Set.Icc ((0:ℚ)-radius N (0:ℚ).den) ((0:ℚ)+radius N (0:ℚ).den)
        simp only [Rat.cast_zero,Rat.den_zero,zero_sub,zero_add,Set.mem_Icc]
        exact ⟨by linarith [ha.1],ha.2⟩
      · apply take 1 (by simpa using hlim)
        change x ∈ Set.Icc ((1:ℚ)-radius N (1:ℚ).den) ((1:ℚ)+radius N (1:ℚ).den)
        simp only [Rat.cast_one,Rat.den_one,Set.mem_Icc]
        exact ⟨ha.1,by linarith [ha.2]⟩
    · apply take (reducedCentre q b hq0 hred) hlim
      change x ∈ Set.Icc (_-radius N q) (_+radius N q)
      rw [real_centre]
      simpa only [arcAtom,ite_eq_right h] using ha

/-- Parts of wrapped endpoint atoms belong to one of the rational windows 0 or 1.
For every other atom the rational window is its unique reduced fraction. -/
private theorem atom_witness {N x : ℝ} (hn : 132000000000000 ≤ N) {q b : ℕ}
    (hq : q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb : b ∈ arcNumerators q)
    (hx : x ∈ arcAtom N q b) :
    ∃ r : ℚ, r.den=q ∧ (r.num.natAbs % q)=b ∧ x ∈ window N r := by
  have hp : 0<q := (Finset.mem_Icc.mp hq).1
  obtain ⟨hbr,hc⟩ := mem_filter.mp hb
  have hl := mem_range.mp hbr
  have hR := radius_nonneg (le_trans (by norm_num) hn : 1≤N) q
  by_cases h : q=1
  · subst q
    have he : b=0 := by omega
    subst b; rw [arcAtom,ite_eq_left rfl] at hx
    rcases hx with h|h
    · refine ⟨0,by decide,by decide,?_⟩
      change x ∈ Set.Icc ((0:ℚ)-radius N (0:ℚ).den) ((0:ℚ)+radius N (0:ℚ).den)
      simp only [Rat.cast_zero,Rat.den_zero,zero_sub,zero_add,Set.mem_Icc]
      exact ⟨by linarith [h.1],h.2⟩
    · refine ⟨1,by decide,by decide,?_⟩
      change x ∈ Set.Icc ((1:ℚ)-radius N (1:ℚ).den) ((1:ℚ)+radius N (1:ℚ).den)
      simp only [Rat.cast_one,Rat.den_one,Set.mem_Icc]
      exact ⟨h.1,by linarith [h.2]⟩
  · refine ⟨reducedCentre q b hp hc,rfl,?_,?_⟩
    · simpa [reducedCentre] using Nat.mod_eq_of_lt hl
    · simpa only [window,reducedCentre,Rat.cast_def,Int.cast_natCast,arcAtom,ite_eq_right h] using hx

theorem indexed_atoms_disjoint_sharp {N : ℝ} (hn : 132000000000000 ≤ N) {q q' b b' : ℕ}
    (hq : q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb : b ∈ arcNumerators q)
    (hq' : q' ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊) (hb' : b' ∈ arcNumerators q')
    (hne : (q,b) ≠ (q',b')) : Disjoint (arcAtom N q b) (arcAtom N q' b') := by
  apply Set.disjoint_left.mpr
  intro x ha ha'
  obtain ⟨r,hr,hb1,hx⟩ := atom_witness hn hq hb ha
  obtain ⟨s,hs,hb2,hy⟩ := atom_witness hn hq' hb' ha'
  have hrs : r ≠ s := by
    rintro rfl; apply hne; subst q; subst q'; rw [← hb1,← hb2]
  have hQ : 0 ≤ modulusCutoff N := by unfold modulusCutoff; positivity
  refine Set.disjoint_left.mp (disjoint_central_windows_sharp hn hrs ?_ ?_) hx hy
  · rw [hr]; exact (Nat.le_floor_iff hQ).mp (Finset.mem_Icc.mp hq).2
  · rw [hs]; exact (Nat.le_floor_iff hQ).mp (Finset.mem_Icc.mp hq').2

end GoldbachEnergy
