-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridWheel
public import Submission.GridRow

set_option autoImplicit true

@[expose] public section

/-!
Compress the modulus without relying on an unverified list of primes.
For each odd candidate, a set bit gives either membership in a supplied
product or divisibility by one of a short list of small trial divisors.
Induction absorbs repeated small factors.
-/

namespace SmallGoldbach.Grid

private theorem stripe_dvd {d k i : Nat}
    (h : (stripes d k).testBit i = true) : d ∣ i := by
  induction k generalizing i with
  | zero =>
    change (2^0 : Nat).testBit i = true at h
    rw [Nat.testBit_two_pow, decide_eq_true_eq] at h
    exact h ▸ (Nat.dvd_zero d)
  | succ k ih =>
    simp only [stripes, Nat.testBit_or, Bool.or_eq_true] at h
    rcases h with h|h
    · exact ih h
    · rw [Nat.testBit_shiftLeft, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨j,hj⟩ := ih h.2
      refine ⟨j + 2^k, ?_⟩
      rw [Nat.mul_add, Nat.mul_comm d (2^k)]
      omega

def spokes (L : Nat) : Nat → Nat
  | 0 => 0
  | k+1 =>
    let d := 3+2*k
    (stripes d ((L/d).log2+1) <<< k) ||| spokes L k

private theorem spoke_dvd {L k i : Nat} (h : (spokes L k).testBit i = true) :
    ∃ t : Nat, t < k ∧ (3+2*t) ∣ (3+2*i) := by
  induction k with
  | zero => simp [spokes] at h
  | succ k ih =>
    simp only [spokes, Nat.testBit_or, Bool.or_eq_true] at h
    rcases h with h|h
    · rw [Nat.testBit_shiftLeft, Bool.and_eq_true, decide_eq_true_eq] at h
      obtain ⟨j,hj⟩ := stripe_dvd h.2
      refine ⟨k,by omega, 1+2*j, ?_⟩
      rw [Nat.mul_add, Nat.mul_one, Nat.mul_comm (3+2*k) (2*j), Nat.mul_assoc,
        Nat.mul_comm j (3+2*k)]
      omega
    · obtain ⟨t,ht,hd⟩ := ih h
      exact ⟨t,by omega,hd⟩

/-- The two balanced decoders use identical partitions of a packed packet. -/
def packetMask : Nat → Nat → Nat
  | 0, c => 2^(c%65536)
  | k+1, c =>
    let b := 16*2^k
    packetMask k (c % (2^b)) ||| packetMask k (c >>> b)

def packetFactors : Nat → Nat → Nat
  | 0, c => 3+2*(c%65536)
  | k+1, c =>
    let b := 16*2^k
    packetFactors k (c % (2^b)) * packetFactors k (c >>> b)

private theorem packet_dvd {k c i : Nat} (h : (packetMask k c).testBit i = true) :
    (3+2*i) ∣ packetFactors k c := by
  induction k generalizing c with
  | zero =>
    rw [packetMask, Nat.testBit_two_pow, decide_eq_true_eq] at h
    rw [← h, packetFactors]
    exact Nat.dvd_refl _
  | succ k ih =>
    simp only [packetMask, Nat.testBit_or, Bool.or_eq_true] at h
    rw [packetFactors]
    rcases h with h|h
    · exact Nat.dvd_trans (ih h) (Nat.dvd_mul_right _ _)
    · exact Nat.dvd_trans (ih h) (Nat.dvd_mul_left _ _)

def listedMask : List Nat → Nat
  | [] => 0
  | c::cs => packetMask 6 c ||| listedMask cs

def listedProduct : List Nat → Nat
  | [] => 1
  | c::cs => packetFactors 6 c * listedProduct cs

private theorem listed_dvd {cs : List Nat} {i : Nat}
    (h : (listedMask cs).testBit i = true) : (3+2*i) ∣ listedProduct cs := by
  induction cs with
  | nil => simp [listedMask] at h
  | cons c cs ih =>
    rw [listedMask, Nat.testBit_or, Bool.or_eq_true] at h
    rw [listedProduct]
    rcases h with h|h
    · exact Nat.dvd_trans (packet_dvd h) (Nat.dvd_mul_right _ _)
    · exact Nat.dvd_trans (ih h) (Nat.dvd_mul_left _ _)

private theorem absorb {M N D e : Nat}
    (h : ∀ d, 1 < d → d ≤ D → d%2 = 1 →
      d ∣ M ∨ ∃ p, 1 < p ∧ p ∣ N ∧ p ∣ d)
    {d : Nat} (ho : d%2 = 1) (hu : d ≤ D) (he : d ≤ 2^e) :
    d ∣ M * N^e := by
  induction e generalizing d with
  | zero =>
    rw [Nat.pow_zero] at he
    rw [show d = 1 by omega]
    exact Nat.one_dvd _
  | succ e ih =>
    by_cases h1 : 1 < d
    · rcases h d h1 hu ho with hd|⟨p,hp,hn,hd⟩
      · exact Nat.dvd_trans hd (Nat.dvd_mul_right _ _)
      obtain ⟨m,hm⟩ := hd
      have hmo := (odd_factor hm ho).2
      have hle : 2*m ≤ d := by
        rw [hm]
        exact Nat.mul_le_mul_right m hp
      rw [Nat.pow_succ] at he
      have hi := ih hmo (by omega) (by omega)
      rw [hm, Nat.pow_succ, ← Nat.mul_assoc, Nat.mul_comm (M*N^e)]
      exact Nat.mul_dvd_mul hn hi
    · rw [show d = 1 by omega]
      exact Nat.one_dvd _

theorem modulus_of_cover {M D L e k : Nat} (cs : List Nat)
    (hL : D ≤ 2+2*L) (he : D ≤ 2^e)
    (hm : M = listedProduct cs * (oddProduct k 0)^e)
    (h : (listedMask cs ||| spokes L (2^k)) &&& (2^L-1) = 2^L-1) :
    TrialDivisors M D := by
  intro d hd hu ho
  rw [hm]
  refine absorb ?_ ho hu (Nat.le_trans hu he)
  intro x hx hD hodd
  let i := (x-3)/2
  have hxi : x = 3+2*i := by dsimp [i]; omega
  have hbit := bit_full h (j := i) (by omega)
  rw [Nat.testBit_or, Bool.or_eq_true] at hbit
  rw [hxi]
  rcases hbit with hbit|hbit
  · exact Or.inl (listed_dvd hbit)
  · obtain ⟨t,ht,htd⟩ := spoke_dvd hbit
    exact Or.inr ⟨_, by omega, oddProduct_dvd _ _ t (by omega) (by omega), htd⟩

end SmallGoldbach.Grid
