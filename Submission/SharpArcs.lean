-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
/-
Released under the Apache 2.0 license as described in the file LICENSE.
-/
module

public import Submission.SharpGeometry
public import Submission.SharpWaveAt
public import Submission.SharpNumerics
public import Submission.PatchedModel
import Mathlib.Data.ZMod.Units

set_option autoImplicit true

/-!
# Rational arcs from the sharpened Fourier estimate

The same error function works near and far from rationals. Choose a
denominator up to 2.5√N on the minor arcs. If its twisted modulus X is
small, the wave error is small. If X is large, the principal wave itself
is small. The major arcs use their prescribed rational centres, with
an explicit period shift at the right endpoint.
-/

open Real Finset TernaryGoldbach

namespace GoldbachEnergy

private theorem arc_twist_norm (δ : ℝ) : 1 ≤ ‖twistRate δ‖ := by
  simpa [twistRate] using Complex.abs_re_le_norm (twistRate δ)

private theorem arc_twist_upper (δ : ℝ) : ‖twistRate δ‖ ≤ 1 + 2 * π * |δ| := by
  unfold twistRate
  apply (norm_sub_le _ _).trans_eq
  rw [norm_one, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs,
    abs_mul, abs_of_pos (show 0 < 2 * π by positivity)]

private theorem arc_twist_square (δ : ℝ) : ‖twistRate δ‖^2 = 1 + (2 * π * δ)^2 := by
  rw [Complex.sq_norm, Complex.normSq_apply]
  simp [twistRate, sq]

private theorem arc_X_lower {q : ℕ} (hq : 0 < q) (δ : ℝ) :
    1 ≤ (q : ℝ) * ‖twistRate δ‖ :=
  one_le_mul_of_one_le_of_one_le (by exact_mod_cast hq) (arc_twist_norm δ)

private theorem arc_wave_add_int (N x : ℝ) (k : ℤ) : wave N (x+k) = wave N x := by
  unfold wave
  apply tsum_congr
  intro n
  have he (m : ℤ) : e (m:ℝ) = 1 := by
    rw [e, show 2*(π:ℂ)*Complex.I*((m:ℝ):ℂ) = m*(2*π*Complex.I) by push_cast; ring]
    exact Complex.exp_int_mul_two_pi_mul_I m
  rw [mul_add,e_add,show (n:ℝ)*(k:ℝ) = ((n*k:ℤ):ℝ) by push_cast; rfl,he,mul_one]

private theorem arc_error_at_rational {N : ℝ} (hw : SharpWaveAt N) (r : ℚ) (β : ℝ)
    (hX : (r.den:ℝ) * ‖twistRate (N*β)‖ ≤ 3.55 * Real.sqrt N) :
    ‖wave N (r+β) - principalWave N r.den β‖ ≤
      sharpError N ((r.den:ℝ) * ‖twistRate (N*β)‖) := by
  let : NeZero r.den := ⟨r.pos.ne'⟩
  let b : ZMod r.den := r.num
  have hb : IsUnit b := by
    apply (ZMod.isUnit_intCast_iff_isCoprime _ _).mpr
    rw [isCoprime_comm,Int.isCoprime_iff_gcd_eq_one]
    exact r.reduced
  have hmod : (b.val:ℤ) = r.num % r.den := ZMod.val_intCast r.num
  have hsplit := Int.emod_add_mul_ediv r.num (r.den:ℤ)
  rw [← hmod] at hsplit
  have hR : (b.val:ℝ)+(r.den:ℝ)*((r.num/r.den:ℤ):ℝ)=(r.num:ℝ) := by exact_mod_cast hsplit
  have decomp : (r:ℝ)+β = ((b.val:ℝ)/r.den+β)+((r.num/r.den:ℤ):ℝ) := by
    rw [Rat.cast_def]
    field_simp [show (r.den:ℝ)≠0 by exact_mod_cast r.pos.ne']
    linarith only [hR]
  rw [decomp,arc_wave_add_int]
  exact hw r.den β b hb hX

private theorem arc_norm_principal_X {N : ℝ} (hn : 0 < N) {q : ℕ} (hq : 0 < q) (β : ℝ) :
    ‖principalWave N q β‖ ≤ N / ((q.totient : ℝ) * ‖twistRate (N*β)‖) := by
  have hpos : 0 < ‖twistRate (N*β)‖ := zero_lt_one.trans_le (arc_twist_norm _)
  rw [← div_div]
  apply norm_principal_of_den hq hn hpos
  have hv : twistRate (N*β) = (((1/N:ℝ):ℂ)-((2*π*β:ℝ):ℂ)*Complex.I)*(N:ℂ) := by
    unfold twistRate
    push_cast
    field_simp [show (N:ℂ) ≠ 0 by exact_mod_cast hn.ne']
  rw [hv,norm_mul,Complex.norm_real,Real.norm_eq_abs,abs_of_pos hn,mul_div_cancel_right₀ _ hn.ne']

private theorem arc_principal_bound {N L D c : ℝ} (hn : 0 < N) (hl : 0 < L)
    (hd : 0 < D) (hc : L ≤ c * D) : N / D ≤ c * N / L := by
  rw [div_le_div_iff₀ hd hl]
  exact (mul_le_mul_of_nonneg_left hc hn.le).trans_eq (by ring)

private theorem arc_principal_small_X {N α c : ℝ} (hN : 1 < N)
    (hc : 0.08 ≤ c) (hcoeff : 16 ≤ c^4 * 1.1^3 * (Real.log N)^2)
    (hα : α ∈ minorArcs N) (r : ℚ) :
    ‖principalWave N r.den (α-r)‖ ≤ c * N / Real.log N := by
  have hn0 := zero_lt_one.trans hN
  have hl := Real.log_pos hN
  by_cases hq : (r.den:ℝ) ≤ modulusCutoff N
  · exact (principal_small_q hN hα.2 hq).trans
      (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right hc hn0.le) hl.le)
  · have hφ : (0:ℝ) < r.den.totient := by exact_mod_cast Nat.totient_pos.mpr r.pos
    exact (norm_principal N _ _ hn0 r.pos).trans
      (arc_principal_bound hn0 hl hφ (sharp_phi_minor_large_q (by linarith only [hc]) hcoeff (le_of_not_ge hq)))

private theorem arc_principal_large_X {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N)
    {q : ℕ} (hq : 0 < q) (β : ℝ)
    (hX : 0.1 * Real.sqrt N ≤ (q:ℝ) * ‖twistRate (N*β)‖) :
    ‖principalWave N q β‖ ≤ 0.01 * N / Real.log N := by
  have hn0 := zero_lt_one.trans hN
  have hφ : (0:ℝ) < q.totient := by exact_mod_cast Nat.totient_pos.mpr hq
  have hr := arc_twist_norm (N*β)
  have hden := sharp_phi_minor_large_X hL hr ((sharper_large_X hN hL).trans hX)
  exact (arc_norm_principal_X hn0 hq β).trans
    (arc_principal_bound hn0 (Real.log_pos hN) (mul_pos hφ (zero_lt_one.trans_le hr)) hden)

private theorem minor_aux {N a b c d : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N)
    (hw : SharpWaveAt N) (hc : 0.08 ≤ c) (hcoeff : 16 ≤ c^4 * 1.1^3 * (Real.log N)^2)
    (hsmall : ∀ {X : ℝ}, 1 ≤ X → X ≤ 0.1 * Real.sqrt N → sharpError N X ≤ a*N/Real.log N)
    (hlarge : ∀ {X : ℝ}, 1 ≤ X → X ≤ 3.55 * Real.sqrt N → sharpError N X ≤ b*N/Real.log N)
    (hac : a+c = d) (hb : b+0.01 = d) :
    ∀ α ∈ minorArcs N, ‖wave N α‖ ≤ d * N / Real.log N := by
  have hn0 := zero_lt_one.trans hN
  have ht : 1 ≤ 2.5 * Real.sqrt N := by
    linarith only [Real.one_le_sqrt.mpr hN.le]
  intro α hα
  obtain ⟨r,hq,hβ⟩ := rational_cover (x := α) ht
  let β := α - (r:ℝ)
  have hd : |N*β| ≤ N / (2.5 * Real.sqrt N * r.den) := by
    rw [abs_mul,abs_of_pos hn0]
    simpa only [mul_one_div] using mul_le_mul_of_nonneg_left hβ hn0.le
  have hX := dirichlet_twist_size hn0 r.pos hq hd (arc_twist_square (N*β))
  have herr := arc_error_at_rational hw r β hX
  rw [show (r:ℝ)+β = α by dsimp [β]; ring] at herr
  have htri := norm_add_le (wave N α - principalWave N r.den β) (principalWave N r.den β)
  rw [sub_add_cancel] at htri
  have hX1 := arc_X_lower r.pos (N*β)
  rcases le_total ((r.den:ℝ) * ‖twistRate (N*β)‖) (0.1 * Real.sqrt N) with hs|hxlarge
  · have he := herr.trans (hsmall hX1 hs)
    have hp := arc_principal_small_X hN hc hcoeff hα r
    exact htri.trans ((add_le_add he hp).trans_eq (by rw [← hac]; ring))
  · have he := herr.trans (hlarge hX1 hX)
    have hp := arc_principal_large_X hN hL r.pos β hxlarge
    exact htri.trans ((add_le_add he hp).trans_eq (by rw [← hb]; ring))

private theorem arc_radius_one {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N) :
    radius N 1 < 1/2 := by
  have hn0 := zero_lt_one.trans hN
  simp only [radius, Nat.totient_one, Nat.cast_one, one_mul]
  rw [div_lt_iff₀ hn0]
  nlinarith only [hL, sharper_large_X hN hL, Real.sq_sqrt hn0.le, hN, sq_nonneg (Real.sqrt N - 1),
    sq_nonneg (Real.log N - 1)]

private theorem arc_major_at_center {N c : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N)
    (hw : SharpWaveAt N)
    (hnum : ∀ {X : ℝ}, 1 ≤ X → X ≤ 6 * (Real.log N)^2 → sharpError N X ≤ c*N/Real.log N)
    {q : ℕ} (hq : 0 < q) (hlim : (q:ℝ) ≤ modulusCutoff N)
    {x : ℝ} (r : ℚ) (hr : r.den = q) (hoff : |x - (r:ℝ)| ≤ radius N q) :
    ‖wave N x - principalWave N q (x-r)‖ ≤ c * N / Real.log N := by
  have hpos := zero_lt_one.trans hN
  let β := x-(r:ℝ)
  have hφ : (q.totient:ℝ) ≠ 0 := by exact_mod_cast (Nat.totient_pos.mpr hq).ne'
  have hs : |N*β| ≤ 2*Real.log N/q.totient := by
    rw [abs_mul,abs_of_pos hpos]
    apply (mul_le_mul_of_nonneg_left hoff hpos.le).trans_eq
    unfold radius
    field_simp [hpos.ne',hφ]
  have hX := sharp_major_twist_size hL hq hlim hs (arc_twist_upper (N*β))
  have hh := arc_error_at_rational hw r β (by rw [hr]; exact hX.trans (sharper_major_X hN hL))
  rw [hr, show (r:ℝ)+β = x by dsimp [β]; ring] at hh
  exact hh.trans (hnum (arc_X_lower hq (N*β)) hX)

private theorem major_aux {N : ℕ} {c : ℝ} (hN : 1 < (N:ℝ)) (hL : 32.5 ≤ Real.log N)
    (hw : SharpWaveAt N)
    (hnum : ∀ {X : ℝ}, 1 ≤ X → X ≤ 6 * (Real.log N)^2 → sharpError N X ≤ c*N/Real.log N) :
    ∀ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∀ b ∈ arcNumerators q,
      ∀ x ∈ Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b,
        ‖wave N x - localModel N q b x‖ ≤ c * N / Real.log N := by
  intro q hq b hb x hx
  have hq0 : 0 < q := (Finset.mem_Icc.mp hq).1
  have hlim : (q:ℝ) ≤ modulusCutoff N :=
    (Nat.le_floor_iff (by unfold modulusCutoff; positivity)).mp (Finset.mem_Icc.mp hq).2
  have hl := arc_major_at_center hN hL hw hnum hq0 hlim (x:=x)
  have ha := hx.2
  by_cases h : q = 1
  · subst q
    have hb0 : b < 1 := mem_range.mp (mem_filter.mp hb).1
    have : b = 0 := by omega
    subst b
    rw [arcAtom, ite_eq_left rfl] at ha
    rcases ha with ha | ha
    · have hh := hl 0 rfl (by simpa [abs_of_nonneg ha.1] using ha.2)
      simpa [localModel,not_lt.mpr ha.2] using hh
    · have hs := arc_radius_one hN hL
      have he : radius N 1 < x := by linarith only [ha.1, hs]
      have hh := hl 1 rfl (by
        rw [Rat.cast_one,abs_of_nonpos (by linarith only [ha.2])]
        linarith only [ha.1])
      simpa [localModel,he] using hh
  · let r := reducedCentre q b hq0 (mem_filter.mp hb).2
    have hr : (r:ℝ) = (b:ℝ)/q := by rw [Rat.cast_def]; simp [r,reducedCentre]
    rw [arcAtom, ite_eq_right h] at ha
    have hh := hl r rfl (by rw [hr,abs_le]; constructor <;> linarith only [ha.1,ha.2])
    simpa only [localModel,h,false_and,ite_false,hr] using hh

/-- Minor arcs at log N ≥ 33. -/
public theorem sharp_minor {N : ℝ} (hN : 1 < N) (hL : 33 ≤ Real.log N)
    (hw : SharpWaveAt N) : ∀ α ∈ minorArcs N, ‖wave N α‖ ≤ 0.39 * N / Real.log N := by
  have hcoeff : 16 ≤ (0.325:ℝ)^4 * 1.1^3 * (Real.log N)^2 := by
    linarith only [pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 33) hL 2]
  exact minor_aux (a := 0.065) (b := 0.38) hN ((by norm_num : (32.5:ℝ) ≤ 33).trans hL) hw (by norm_num) hcoeff
    (fun {_} hX h => sharp_minor_small_budget hN hL hX h)
    (fun {_} hX h => sharp_minor_large_budget hN hL hX h) (by norm_num) (by norm_num)

/-- Major arcs at log N ≥ 33, including the endpoint atom. -/
public theorem sharp_major {N : ℕ} (hN : 1 < (N:ℝ)) (hL : 33 ≤ Real.log N)
    (hw : SharpWaveAt N) :
    ∀ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∀ b ∈ arcNumerators q,
      ∀ x ∈ Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b,
        ‖wave N x - localModel N q b x‖ ≤ 0.0025 * N / Real.log N :=
  major_aux hN ((by norm_num : (32.5:ℝ) ≤ 33).trans hL) hw (fun {_} hX h =>
    sharp_major_budget hN hL hX h)

/-- Minor arcs at log N ≥ 32.5. -/
public theorem sharper_minor {N : ℝ} (hN : 1 < N) (hL : 32.5 ≤ Real.log N)
    (hw : SharpWaveAt N) : ∀ α ∈ minorArcs N, ‖wave N α‖ ≤ 0.43 * N / Real.log N := by
  have hcoeff : 16 ≤ (0.36:ℝ)^4 * 1.1^3 * (Real.log N)^2 := by
    linarith only [pow_le_pow_left₀ (by norm_num : (0:ℝ) ≤ 32.5) hL 2]
  exact minor_aux (a := 0.07) (b := 0.42) hN hL hw (by norm_num) hcoeff
    (fun {_} hX h => sharper_minor_small_budget hN hL hX h)
    (fun {_} hX h => sharper_minor_large_budget hN hL hX h) (by norm_num) (by norm_num)

/-- Major arcs at log N ≥ 32.5, including the endpoint atom. -/
public theorem sharper_major {N : ℕ} (hN : 1 < (N:ℝ)) (hL : 32.5 ≤ Real.log N)
    (hw : SharpWaveAt N) :
    ∀ q ∈ Finset.Icc 1 ⌊modulusCutoff N⌋₊, ∀ b ∈ arcNumerators q,
      ∀ x ∈ Set.Ioc (0:ℝ) 1 ∩ arcAtom N q b,
        ‖wave N x - localModel N q b x‖ ≤ 0.0031 * N / Real.log N :=
  major_aux hN hL hw (fun {_} hX h =>
    sharper_major_budget hN hL hX h)

end GoldbachEnergy
