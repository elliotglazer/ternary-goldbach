-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.SharpCutoff
public import Submission.ArcMeasure

set_option autoImplicit true

/-!
# Separation of reduced windows at the lower cutoff
-/

public section


open Real Set

noncomputable section
namespace GoldbachEnergy

theorem separation_budget_sharp {N : ℝ} (hn : 132000000000000 ≤ N) :
    4 * Real.log N * (modulusCutoff N)^2 < N :=
  sharp_separation_budget_aux hn

theorem disjoint_central_windows_sharp {N : ℝ} (hn : 132000000000000 ≤ N) {r s : ℚ} (hrs : r ≠ s)
    (hr : (r.den:ℝ) ≤ modulusCutoff N) (hs : (s.den:ℝ) ≤ modulusCutoff N) :
    Disjoint (Icc ((r:ℝ)-radius N r.den) ((r:ℝ)+radius N r.den))
      (Icc ((s:ℝ)-radius N s.den) ((s:ℝ)+radius N s.den)) := by
  have hn0 : 0<N := lt_of_lt_of_le (by norm_num) hn
  have hL := Real.log_pos (show 1<N from lt_of_lt_of_le (by norm_num) hn)
  have hden (a : ℚ) : 0<(a.den:ℝ) := by exact_mod_cast a.pos
  have hφ (a : ℚ) : (1:ℝ) ≤ a.den.totient := by exact_mod_cast Nat.totient_pos.mpr a.pos
  have hrad (a : ℚ) : radius N a.den ≤ 2*Real.log N/N := by
    apply div_le_div_of_nonneg_left (by positivity) hn0
    simpa using mul_le_mul_of_nonneg_right (hφ a) hn0.le
  have hsmall : 4*Real.log N/N < 1/((r.den:ℝ)*s.den) := by
    rw [div_lt_div_iff₀ hn0 (mul_pos (hden r) (hden s)),one_mul]
    have hprod := mul_le_mul hr hs (hden s).le ((hden r).le.trans hr)
    exact (mul_le_mul_of_nonneg_left hprod (by positivity)).trans_lt (by simpa [sq] using separation_budget_sharp hn)
  refine Set.disjoint_left.mpr fun t ht hu => ?_
  have hd := rat_distance_lower hrs
  have hd' : |(r:ℝ)-s| ≤ radius N r.den + radius N s.den := by
    apply abs_le.mpr
    exact ⟨by linarith [ht.1,hu.2,ht.2,hu.1],by linarith [ht.1,hu.2,ht.2,hu.1]⟩
  apply (not_lt_of_ge (hd.trans (hd'.trans ((add_le_add (hrad r) (hrad s)).trans_eq (by ring))))) hsmall

theorem sharp_cutoff_ge_one {N : ℝ} (hn : 132000000000000 ≤ N) :
    1 ≤ modulusCutoff N :=
  le_trans (by norm_num) (four_hundred_below_sharp_cutoff hn)

theorem centre_in_unit_sharp {N α : ℝ} (hn : 132000000000000 ≤ N) {r : ℚ}
    (hr : (r.den:ℝ) ≤ modulusCutoff N) (hx : α ∈ Set.Icc (0:ℝ) 1) (ha : α ∈ window N r) :
    0 ≤ r ∧ r ≤ 1 := by
  have hn1 : 1≤N := le_trans (by norm_num) hn
  have hR := radius_nonneg hn1 r.den
  have hR0 := radius_nonneg hn1 1
  constructor
  · by_contra! h
    have h' : (r:ℝ)<0 := by exact_mod_cast h
    exact Set.disjoint_left.mp (disjoint_central_windows_sharp hn h.ne hr (s:=0) (by simpa using sharp_cutoff_ge_one hn))
      (show (0:ℝ) ∈ window N r from ⟨by linarith,le_trans hx.1 ha.2⟩) (by simpa using hR0)
  · by_contra! h
    have h' : 1<(r:ℝ) := by exact_mod_cast h
    exact Set.disjoint_left.mp (disjoint_central_windows_sharp hn h.ne' hr (s:=1) (by simpa using sharp_cutoff_ge_one hn))
      (show (1:ℝ) ∈ window N r from ⟨ha.1.trans hx.2,by linarith⟩) (by simpa using hR0)

/-- A reduced fraction strictly between the endpoints has its whole window inside one period. -/
theorem interior_window_sharp {N : ℝ} (hn : 132000000000000 ≤ N) {r : ℚ}
    (hr : (r.den:ℝ) ≤ modulusCutoff N) (h0 : 0 < r) (h1 : r < 1) :
    window N r ⊆ Ioo 0 1 := by
  have hR := radius_nonneg (le_trans (by norm_num) hn : 1≤N)
  have hd0 := Set.disjoint_left.mp (disjoint_central_windows_sharp hn h0.ne' hr (s:=0) (by simpa using sharp_cutoff_ge_one hn))
  have hd1 := Set.disjoint_left.mp (disjoint_central_windows_sharp hn h1.ne hr (s:=1) (by simpa using sharp_cutoff_ge_one hn))
  have hr0 : 0<(r:ℝ) := by exact_mod_cast h0
  have hr1 : (r:ℝ)<1 := by exact_mod_cast h1
  intro x hx
  constructor
  · by_contra! h
    exact hd0 (show (0:ℝ) ∈ window N r from ⟨hx.1.trans h,by linarith [hR r.den]⟩)
      (by simp [radius_nonneg (le_trans (by norm_num) hn : 1≤N)])
  · by_contra! h
    exact hd1 (show (1:ℝ) ∈ window N r from ⟨by linarith [hR r.den],h.trans hx.2⟩)
      (by simp [radius_nonneg (le_trans (by norm_num) hn : 1≤N)])

end GoldbachEnergy
