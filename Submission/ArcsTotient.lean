-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Mathlib.Data.Nat.Totient
import Mathlib.Tactic

set_option autoImplicit true

/-!
# A table-free totient bound for rational arcs

In the ratio m³ / φ(m)⁴ only the primes 2 and 3 can cost a factor greater
than one, and only the first time each is adjoined. Recording these factors
gives a short uniform proof that avoids enumerating small denominators.
-/

namespace GoldbachEnergy

private def phiLoss (m : ℕ) : ℕ :=
  (if 2 ∣ m then 8 else 1) * (if 3 ∣ m then 2 else 1)

private theorem phiLoss_dvd {u v : ℕ} (h : u ∣ v) : phiLoss u ≤ phiLoss v := by
  unfold phiLoss
  apply Nat.mul_le_mul
  · by_cases h₂ : 2 ∣ u
    · rw [ite_eq_left h₂, ite_eq_left (h₂.trans h)]
    · rw [ite_eq_right h₂]
      split <;> norm_num
  · by_cases h₃ : 3 ∣ u
    · rw [ite_eq_left h₃, ite_eq_left (h₃.trans h)]
    · rw [ite_eq_right h₃]
      split <;> norm_num

private theorem phiLoss_step {p u : ℕ} (hp : p.Prime) (h : ¬ p ∣ u) :
    p ^ 3 * phiLoss u ≤ phiLoss (p * u) * (p - 1) ^ 4 := by
  by_cases h₂ : p = 2
  · subst p
    unfold phiLoss
    rw [ite_eq_right h, ite_eq_left (dvd_mul_right 2 u)]
    by_cases h₃ : 3 ∣ u
    · rw [ite_eq_left h₃, ite_eq_left (h₃.trans (dvd_mul_left u 2))]
      norm_num
    · rw [ite_eq_right h₃]; split <;> norm_num
  by_cases h₃ : p = 3
  · subst p
    unfold phiLoss
    rw [ite_eq_right h, ite_eq_left (dvd_mul_right 3 u)]
    by_cases h₂' : 2 ∣ u
    · rw [ite_eq_left h₂', ite_eq_left (h₂'.trans (dvd_mul_left u 3))]
      norm_num
    · rw [ite_eq_right h₂']; split <;> norm_num
  have hp4 : 4 ≤ p := by have := hp.two_le; omega
  have hpow : p^3 ≤ (p-1)^4 := by
    obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hp4
    rw [show 4+k-1=3+k by omega]
    nlinarith only [Nat.zero_le k, Nat.zero_le (k^2), Nat.zero_le (k^3), Nat.zero_le (k^4)]
  rw [mul_comm (phiLoss (p * u))]
  exact Nat.mul_le_mul hpow (phiLoss_dvd (dvd_mul_left u p))

private theorem totient_cube_weighted (m : ℕ) :
    m ^ 3 ≤ phiLoss m * m.totient ^ 4 := by
  induction m using Nat.strong_induction_on with
  | ind m ih =>
    by_cases h0 : m = 0
    · simp [h0]
    by_cases h1 : m = 1
    · simp [h1, phiLoss]
    let p := m.minFac
    have hp : p.Prime := Nat.minFac_prime h1
    obtain ⟨u, hu⟩ := Nat.minFac_dvd m
    change m = p*u at hu
    have hu0 : u ≠ 0 := by intro e; apply h0; rw [hu,e,mul_zero]
    have hu' : u < m := by
      have hpu := Nat.mul_le_mul_right u hp.two_le
      omega
    calc
      m ^ 3 = p ^ 3 * u ^ 3 := by rw [hu, mul_pow]
      _ ≤ p ^ 3 * (phiLoss u * u.totient ^ 4) := Nat.mul_le_mul_left _ (ih u hu')
      _ ≤ phiLoss m * m.totient ^ 4 := by
        rw [hu, ← mul_assoc]
        by_cases h : p ∣ u
        · rw [Nat.totient_mul_of_dvd h, mul_pow, ← mul_assoc,
            mul_comm (phiLoss (p * u))]
          exact Nat.mul_le_mul_right _ (Nat.mul_le_mul
            (Nat.pow_le_pow_right hp.pos (by decide)) (phiLoss_dvd (dvd_mul_left u p)))
        · rw [Nat.totient_mul_of_prime_of_not_dvd hp h, mul_pow, ← mul_assoc]
          exact Nat.mul_le_mul_right _ (phiLoss_step hp h)

/-- Equivalent, for a positive modulus, to φ(m) ≥ m^(3/4)/2. -/
public theorem totient_cube_le (m : ℕ) : m ^ 3 ≤ 16 * m.totient ^ 4 := by
  refine (totient_cube_weighted m).trans (Nat.mul_le_mul_right _ ?_)
  unfold phiLoss
  split <;> split <;> norm_num

end GoldbachEnergy
