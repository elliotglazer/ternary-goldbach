-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.RationalArcs

set_option autoImplicit true

/-!
# Reduced rational windows and the two halves of the endpoint arc
-/

@[expose] public section


open Real Set Finset

noncomputable section
namespace GoldbachEnergy

theorem rat_distance_lower {r s : ℚ} (hrs : r ≠ s) :
    1/((r.den:ℝ)*s.den) ≤ |(r:ℝ)-s| := by
  have hdet : r.num*(s.den:ℤ)-s.num*(r.den:ℤ) ≠ 0 :=
    sub_ne_zero.mpr (fun h => hrs (Rat.eq_iff_mul_eq_mul.mpr h))
  have hInt : (1:ℤ) ≤ |r.num*(s.den:ℤ)-s.num*(r.den:ℤ)| := by
    have hp := abs_pos.mpr hdet
    omega
  have hR : (1:ℝ) ≤ |(r.num:ℝ)*s.den-s.num*r.den| := by exact_mod_cast hInt
  have hr : 0 < (r.den:ℝ) := by exact_mod_cast r.pos
  have hs : 0 < (s.den:ℝ) := by exact_mod_cast s.pos
  rw [div_le_iff₀ (mul_pos hr hs)]
  have he : ((r:ℝ)-(s:ℝ))*((r.den:ℝ)*s.den) = (r.num:ℝ)*s.den-s.num*r.den := by
    rw [Rat.cast_def,Rat.cast_def]
    field_simp
  simpa [← he,abs_mul,abs_of_pos hr,abs_of_pos hs,mul_assoc] using hR

def window (N : ℝ) (r : ℚ) : Set ℝ :=
  Icc ((r:ℝ)-radius N r.den) ((r:ℝ)+radius N r.den)

theorem radius_nonneg {N : ℝ} (hn : 1 ≤ N) (q : ℕ) : 0 ≤ radius N q :=
  div_nonneg (mul_nonneg (by norm_num) (Real.log_nonneg hn))
    (mul_nonneg (Nat.cast_nonneg _) (by linarith))

def arcNumerators (q : ℕ) := (range q).filter (fun b => q.Coprime b)

def arcAtom (N : ℝ) (q b : ℕ) : Set ℝ :=
  if q=1 then Icc (0:ℝ) (radius N 1) ∪ Icc (1-radius N 1) 1
  else Icc ((b:ℝ)/q-radius N q) ((b:ℝ)/q+radius N q)

def reducedCentre (q b : ℕ) (hq : 0 < q) (hb : q.Coprime b) : ℚ :=
  ⟨(b:ℤ),q,hq.ne',by simpa using hb.symm⟩

end GoldbachEnergy
