-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib
public import Submission.ArcsTotient

set_option autoImplicit true

/-!
# Uniform rational-arc estimates

Throughout, L = log N, R = ‖1 − 2π i δ‖ and X = q R. On the major
arcs the totient lower bound gives X ≤ 6L². On the minor arcs we apply
Dirichlet approximation at 2.5√N and bound the two components of X
before adding their squares. The large-X principal bound exploits the
factor R in the denominator, including when q itself is small.
-/

open Real

namespace GoldbachEnergy

private theorem phi_cube_real (q : ℕ) :
    (q : ℝ)^3 ≤ 16 * (q.totient : ℝ)^4 := by
  exact_mod_cast totient_cube_le q

private theorem phi_major {q : ℕ} {L : ℝ} (hL : 34 ≤ L) (hq : (q : ℝ) ≤ 1.1 * L^2) :
    (q : ℝ) ≤ 0.375 * L * q.totient := by
  have hL0 : 0 ≤ L := by linarith only [hL]
  have hconst : 16 * (1.1 : ℝ) ≤ 0.375^4 * L^2 := by
    linarith only [pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 34) hL 2]
  apply le_of_pow_le_pow_left₀ (n := 4) (by decide) (by positivity)
  calc
    (q : ℝ)^4 = (q : ℝ)^3 * q := by ring
    _ ≤ 16 * (q.totient : ℝ)^4 * (1.1*L^2) :=
      mul_le_mul (phi_cube_real q) hq (by positivity) (by positivity)
    _ = (16 * 1.1) * (L^2 * (q.totient : ℝ)^4) := by ring
    _ ≤ (0.375^4 * L^2) * (L^2 * (q.totient : ℝ)^4) :=
      mul_le_mul_of_nonneg_right hconst (by positivity)
    _ = _ := by ring

private theorem phi_minor {K c X Y L : ℝ} (hL : 34 ≤ L) (hK : 0 ≤ K)
    (hc : 0 ≤ c) (hY : 0 ≤ Y) (hloss : X^3 ≤ 16 * Y^4)
    (hX : K * L^2 ≤ X) (hconst : 16 ≤ c^4 * K^3 * 34^2) : L ≤ c * Y := by
  have hL0 : 0 < L := by linarith only [hL]
  have hcoeff : 16 ≤ c^4 * K^3 * L^2 := hconst.trans
    (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hL 2) (by positivity))
  apply le_of_pow_le_pow_left₀ (n := 4) (by decide) (mul_nonneg hc hY)
  apply le_of_mul_le_mul_left _ (by norm_num : (0 : ℝ) < 16)
  calc
    16 * L^4 ≤ (c^4 * K^3 * L^2) * L^4 := mul_le_mul_of_nonneg_right hcoeff (by positivity)
    _ = c^4 * (K * L^2)^3 := by ring
    _ ≤ c^4 * (16 * Y^4) := mul_le_mul_of_nonneg_left
      ((pow_le_pow_left₀ (by positivity) hX 3).trans hloss) (by positivity)
    _ = 16 * (c * Y)^4 := by ring

/-- A uniform lower bound on the minor arc denominator when q exceeds the cutoff. -/
public theorem phi_minor_large_q {L : ℝ} {q : ℕ} (hL : 34 ≤ L) (hq : 1.1 * L^2 ≤ q) :
    L ≤ 0.32 * q.totient :=
  phi_minor hL (by norm_num) (by norm_num) (by positivity) (phi_cube_real q) hq (by norm_num)

/-- For a large twisted modulus, q alone does not need to exceed the cutoff. -/
public theorem phi_minor_large_X {L R : ℝ} {q : ℕ} (hL : 34 ≤ L) (hR : 1 ≤ R)
    (hX : 200 * L^2 ≤ q * R) : L ≤ 0.01 * ((q.totient : ℝ) * R) := by
  have hR0 : 0 ≤ R := zero_le_one.trans hR
  apply phi_minor hL (by norm_num) (by norm_num) (by positivity) _ hX (by norm_num)
  rw [mul_pow, mul_pow, ← mul_assoc]
  exact mul_le_mul (phi_cube_real q) (pow_le_pow_right₀ hR (by decide))
    (by positivity) (by positivity)

/-- The tapered central intervals fit in the small-X estimate. -/
public theorem major_twist_size {L δ R : ℝ} {q : ℕ} (hL : 34 ≤ L) (hq : 0 < q)
    (hq' : (q : ℝ) ≤ 1.1 * L^2) (hd : |δ| ≤ 2 * L / q.totient)
    (hR : R ≤ 1 + 2 * π * |δ|) : (q : ℝ) * R ≤ 6 * L^2 := by
  have hL0 : 0 < L := by linarith only [hL]
  have hφ : (0 : ℝ) < q.totient := by exact_mod_cast Nat.totient_pos.mpr hq
  have hx : (q : ℝ) * |δ| ≤ 0.75 * L^2 := by
    calc
      _ ≤ (0.375 * L * (q.totient : ℝ)) * (2 * L / q.totient) :=
        mul_le_mul (phi_major hL hq') hd (abs_nonneg _) (by positivity)
      _ = _ := by field_simp; ring
  calc
    _ ≤ (q : ℝ) * (1 + 2 * π * |δ|) := mul_le_mul_of_nonneg_left hR (by positivity)
    _ = (q : ℝ) + 2 * π * (q * |δ|) := by ring
    _ ≤ 1.1 * L^2 + 6.3 * (0.75 * L^2) := add_le_add hq'
      (mul_le_mul (by linarith only [Real.pi_lt_d6]) hx (by positivity) (by norm_num))
    _ ≤ _ := by linarith only [sq_nonneg L]

/-- The 2.5√N Dirichlet choice yields radius 3.55√N using the Euclidean norm. -/
public theorem dirichlet_twist_size {N δ R : ℝ} {q : ℕ} (hN : 0 < N) (hq : 0 < q)
    (hq' : (q : ℝ) ≤ 2.5 * Real.sqrt N) (hd : |δ| ≤ N / (2.5 * Real.sqrt N * q))
    (hR : R^2 = 1 + (2 * π * δ)^2) : (q : ℝ) * R ≤ 3.55 * Real.sqrt N := by
  have hq0 : (0 : ℝ) < q := by exact_mod_cast hq
  have hsq := Real.sq_sqrt hN.le
  have hx : (q : ℝ) * |δ| ≤ 0.4 * Real.sqrt N := by
    apply le_of_mul_le_mul_left _ (show 0 < 2.5 * Real.sqrt N by positivity)
    have hδ := (le_div_iff₀ (by positivity)).mp hd
    linarith only [hδ, hsq]
  have hy : |(q : ℝ) * (2 * π * δ)| ≤ 2.52 * Real.sqrt N := by
    rw [abs_mul, abs_mul, abs_of_pos hq0, abs_of_pos (show 0 < 2 * π by positivity)]
    calc
      _ = 2 * π * (q * |δ|) := by ring
      _ ≤ 6.3 * (0.4 * Real.sqrt N) :=
        mul_le_mul (by linarith only [Real.pi_lt_d6]) hx (by positivity) (by norm_num)
      _ = _ := by ring
  have hy₂ := pow_le_pow_left₀ (abs_nonneg _) hy 2
  rw [sq_abs] at hy₂
  apply le_of_pow_le_pow_left₀ (n := 2) (by decide) (by positivity)
  rw [mul_pow, hR]
  nlinarith only [pow_le_pow_left₀ hq0.le hq' 2, hy₂, Real.sqrt_nonneg N, sq_nonneg (Real.sqrt N)]

end GoldbachEnergy
