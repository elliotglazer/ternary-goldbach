-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridSieve

set_option autoImplicit true

@[expose] public section

/-!
Certificates for cohorts of four equally spaced prime anchors.
Each packed base names four primes simultaneously. One shifted table, reused
by every row, therefore does the work of four shifts of the original table.
-/

namespace SmallGoldbach.Grid

/-- A short product tree containing every odd trial divisor in an interval. -/
def oddProduct : Nat → Nat → Nat
  | 0, a => 3 + 2*a
  | k+1, a => oddProduct k a * oddProduct k (a + 2^k)

theorem oddProduct_dvd (k a i : Nat) (hi : a ≤ i) (hj : i < a + 2^k) :
    3+2*i ∣ oddProduct k a := by
  induction k generalizing a with
  | zero =>
    rw [Nat.pow_zero] at hj
    rw [show i = a by omega, oddProduct]
    exact Nat.dvd_refl _
  | succ k ih =>
    rw [oddProduct]
    rw [Nat.pow_succ] at hj
    by_cases hp : i < a + 2^k
    · exact Nat.dvd_trans (ih a hi hp) (Nat.dvd_mul_right _ _)
    · exact Nat.dvd_trans (ih (a+2^k) (by omega) (by omega)) (Nat.dvd_mul_left _ _)

/-- All odd divisors from 3 to D inclusive divide M.
Composites may be included, so M needs no separate factorization proof. -/
def TrialDivisors (M D : Nat) : Prop :=
  ∀ d, 1 < d → d ≤ D → d % 2 = 1 → d ∣ M

theorem trials_of_product (k : Nat) {D M : Nat} (hD : D ≤ 2+2*2^k)
    (hM : M = oddProduct k 0) : TrialDivisors M D := by
  intro d hd hu ho
  rw [hM, show d = 3+2*((d-3)/2) by omega]
  exact oddProduct_dvd _ _ _ (by omega) (by omega)

theorem prime_of_product {M D n ps : Nat} (hm : TrialDivisors M D)
    (h1 : 1 < n) (ho : n % 2 = 1) (hn : n < (D+1)*(D+1)) (hw : n ∣ ps)
    (hg : Nat.gcd M ps = 1) : TrialPrime n := by
  refine ⟨h1, ?_⟩
  intro d hd hs hdiv
  have hu : d ≤ D := by
    by_cases h : d ≤ D
    · exact h
    · have hle : D+1 ≤ d := by omega
      have := Nat.mul_le_mul hle hle
      omega
  obtain ⟨m, hmul⟩ := hdiv
  have hodd := (odd_factor hmul ho).1
  have h := Nat.dvd_gcd (hm _ hd hu hodd) (Nat.dvd_trans (show d ∣ n from ⟨m,hmul⟩) hw)
  rw [hg] at h
  have := Nat.eq_one_of_dvd_one h
  omega

def IsPair (n : Nat) : Prop :=
  ∃ p q, TrialPrime p ∧ TrialPrime q ∧ p + q = n

/-- Every even number in the half-open interval, measured in original units. -/
def Covered (a b : Nat) : Prop :=
  ∀ n, a ≤ n → n < b → n % 2 = 0 → IsPair n

theorem Covered.join {a b c : Nat} (h : Covered a b) (h' : Covered b c) : Covered a c := by
  intro n ha hc he
  by_cases hnb : n < b
  · exact h n ha hnb he
  · exact h' n (by omega) hc he

theorem bit_full {X w : Nat} (h : X &&& (2^w-1) = 2^w-1)
    {j : Nat} (hj : j < w) : X.testBit j = true := by
  have hb := congrArg (fun x : Nat => x.testBit j) h
  change (X &&& (2^w-1)).testBit j = (2^w-1 : Nat).testBit j at hb
  rw [Nat.testBit_and, Nat.testBit_two_pow_sub_one] at hb
  simpa only [hj, decide_true, Bool.and_true] using hb

/-- The four shifted copies are assembled in the kernel without an extra literal. -/
def cluster (S : Nat) : Nat :=
  let t := S ||| (S >>> 105)
  t ||| (t >>> 210)

def quartet (p : Nat) := (p * (p-210)) * ((p-420) * (p-630))

private theorem witness {S p i : Nat} (h : (cluster S).testBit i = true) :
    ∃ u : Nat, u ≤ 315 ∧ S.testBit (i+u) = true ∧ (p-2*u) ∣ quartet p := by
  simp only [cluster, Nat.testBit_or, Nat.testBit_shiftRight, Bool.or_eq_true] at h
  rcases h with (h|h)|(h|h)
  · exact ⟨0, by decide, h, Nat.dvd_trans (Nat.dvd_mul_right _ _) (Nat.dvd_mul_right _ _)⟩
  · exact ⟨105, by decide, by rw [Nat.add_comm]; exact h,
      Nat.dvd_trans (Nat.dvd_mul_left _ _) (Nat.dvd_mul_right _ _)⟩
  · exact ⟨210, by decide, by rw [Nat.add_comm]; exact h,
      Nat.dvd_trans (Nat.dvd_mul_right _ _) (Nat.dvd_mul_left _ _)⟩
  · exact ⟨315, by decide, by rw [show i+315 = 105+(210+i) by omega]; exact h,
      Nat.dvd_trans (Nat.dvd_mul_left _ _) (Nat.dvd_mul_left _ _)⟩

/-- A base uses 18 bits. The next base is unpacked by a right shift. -/
def products (n : Nat) : Nat → Nat → Nat
  | 0, _ => 1
  | k+1, code => quartet (n-3-2*(code%262144)) * products n k (code >>> 18)

def masks (t : Nat) : Nat → Nat → Nat
  | 0, _ => 0
  | k+1, code => (t >>> (code%262144)) ||| masks t k (code >>> 18)

private theorem mask_witness {S n k code j : Nat}
    (h : (masks (cluster S) k code).testBit j = true) :
    ∃ v : Nat, v < 262459 ∧ S.testBit (j+v) = true ∧
      (n-3-2*v) ∣ products n k code := by
  induction k generalizing code with
  | zero => simp [masks] at h
  | succ k ih =>
    rw [masks, Nat.testBit_or, Bool.or_eq_true] at h
    rw [products]
    rcases h with h|h
    · rw [Nat.testBit_shiftRight] at h
      let b := code % 262144
      obtain ⟨u,hu,hb,hd⟩ := witness (p := n-3-2*b) h
      have hb' : b < 262144 := Nat.mod_lt _ (by decide)
      refine ⟨b+u, by omega, ?_, ?_⟩
      · rw [show j+(b+u) = code%262144+j+u by dsimp [b]; omega]
        exact hb
      · rw [show n-3-2*(b+u) = n-3-2*b-2*u by omega]
        exact Nat.dvd_trans hd (Nat.dvd_mul_right _ _)
    · obtain ⟨v,hv,hb,hd⟩ := ih h
      exact ⟨v,hv,hb,Nat.dvd_trans hd (Nat.dvd_mul_left _ _)⟩

def row (t M w n k code : Nat) : Bool :=
  decide (Nat.gcd M (products n k code) = 1) &&
    decide (masks t k code &&& (2^w-1) = 2^w-1)

theorem row_sound {S L M D w n k code : Nat}
    (hs : PrimeTable S L) (hm : TrialDivisors M D)
    (hw : w + 262458 ≤ L) (hn : 524921 < n)
    (hp : n ≤ (D+1)*(D+1)) (he : n % 2 = 0)
    (hc : row (cluster S) M w n k code = true) : Covered n (n+2*w) := by
  intro x ha hb hx
  rw [row, Bool.and_eq_true] at hc
  let j := (x-n)/2
  have hj : j < w := by dsimp [j]; omega
  obtain ⟨v,hv,hbit,hd⟩ := mask_witness (n := n) (bit_full (of_decide_eq_true hc.2) hj)
  have hq := hs _ (by omega) hbit
  have ht := prime_of_product hm (by omega) (by omega) (by omega) hd (of_decide_eq_true hc.1)
  exact ⟨_,_,ht,hq,by dsimp [j]; omega⟩

def rows (t M w : Nat) : Nat → List (Nat × Nat) → Bool
  | _, [] => true
  | n, (k,c)::rs => row t M w n k c && rows t M w (n+2*w) rs

theorem rows_sound {S L M D w n : Nat}
    (hs : PrimeTable S L) (hm : TrialDivisors M D)
    (rs : List (Nat × Nat)) (hw : w + 262458 ≤ L) (hn : 524921 < n)
    (hp : n+rs.length*(2*w) ≤ (D+1)*(D+1)) (he : n % 2 = 0)
    (hc : rows (cluster S) M w n rs = true) : Covered n (n+rs.length*(2*w)) := by
  induction rs generalizing n with
  | nil =>
    intro x ha hb hx
    simp only [List.length_nil, Nat.zero_mul, Nat.add_zero] at hb
    omega
  | cons r rs ih =>
    rcases r with ⟨k,c⟩
    rw [rows, Bool.and_eq_true] at hc
    rw [List.length_cons, Nat.succ_mul rs.length (2*w)] at hp ⊢
    rw [show n+(rs.length*(2*w)+2*w) = n+2*w+rs.length*(2*w) by omega]
    exact Covered.join (row_sound hs hm hw hn (by omega) he hc.1)
      (ih (by omega) (by omega) (by omega) hc.2)

/-- Initial row. Both primes come directly from the small-prime table. -/
def initialMasks (S : Nat) : Nat → Nat → Nat
  | 0, _ => 0
  | k+1, code => (S <<< (code % 65536)) ||| initialMasks S k (code >>> 16)

def allMarked (S : Nat) : Nat → Nat → Bool
  | 0, _ => true
  | k+1, code => S.testBit (code % 65536) && allMarked S k (code >>> 16)

private theorem initialWitness {S k code j : Nat} (ha : allMarked S k code = true)
    (hm : (initialMasks S k code).testBit j = true) :
    ∃ s : Nat, s ≤ j ∧ S.testBit s = true ∧ S.testBit (j-s) = true := by
  induction k generalizing code with
  | zero => simp [initialMasks] at hm
  | succ k ih =>
    rw [allMarked, Bool.and_eq_true] at ha
    rw [initialMasks, Nat.testBit_or, Bool.or_eq_true] at hm
    rcases hm with h|h
    · rw [Nat.testBit_shiftLeft, Bool.and_eq_true, decide_eq_true_eq] at h
      exact ⟨_,h.1,ha.1,h.2⟩
    · exact ih ha.2 h

theorem initial {S L w k code : Nat} (hs : PrimeTable S L) (hw : w ≤ L)
    (ha : allMarked S k code = true)
    (hc : initialMasks S k code &&& (2^w-1) = 2^w-1) : Covered 4 (6+2*w) := by
  intro n hl hu he
  by_cases h4 : n = 4
  · have hp : TrialPrime 2 := by
      refine ⟨by decide, ?_⟩
      intro d hd hs
      have h : 2*2 ≤ d*d := Nat.mul_le_mul hd hd
      omega
    exact ⟨2,2,hp,hp,h4.symm⟩
  · have hj : (n-6)/2 < w := by omega
    obtain ⟨s,hj',ha',hb'⟩ := initialWitness ha (bit_full hc hj)
    exact ⟨_,_,hs _ (by omega) ha',hs _ (by omega) hb',by omega⟩

end SmallGoldbach.Grid
