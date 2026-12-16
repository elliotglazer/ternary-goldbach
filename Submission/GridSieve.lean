-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Init

set_option autoImplicit true

@[expose] public section

/-!
A certificate for a table of small primes. We eliminate all odd composite
entries in parallel using the exact binary digits of a geometric sum.
The only semantic property needed by a row is that each marked entry is prime.
-/

namespace SmallGoldbach.Grid

/-- A form of primality that uses only Lean's core library. -/
def TrialPrime (n : Nat) : Prop :=
  1 < n ∧ ∀ d : Nat, 1 < d → d*d ≤ n → ¬d ∣ n

def PrimeTable (S L : Nat) : Prop :=
  ∀ i : Nat, i < L → S.testBit i = true → TrialPrime (3 + 2*i)

private def accum (d : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => accum d k * 2^d + 1

private theorem accum_eq (d k : Nat) :
    accum d k * (2^d-1) = 2^(d*k)-1 := by
  induction k with
  | zero => simp [accum]
  | succ k ih =>
    have h : 0 < 2^d := Nat.pow_pos (by decide)
    have hk : 0 < 2^(d*k) := Nat.pow_pos (by decide)
    rw [accum, Nat.add_mul, Nat.one_mul, Nat.mul_right_comm, ih, Nat.mul_sub_right_distrib,
      Nat.one_mul, Nat.mul_succ, Nat.pow_add]
    have hle := Nat.mul_le_mul_right (2^d) hk
    rw [Nat.one_mul] at hle
    omega

def geometric (d k : Nat) : Nat := (2^(d*k)-1) / (2^d-1)

private theorem accum_bit {d k : Nat} (hd : 0 < d)
    (j : Nat) (hj : j < k) : (accum d k).testBit (j*d) = true := by
  have h : 1 < 2^d := Nat.lt_of_le_of_lt hd (Nat.lt_pow_self (by decide))
  induction k generalizing j with
  | zero => omega
  | succ k ih =>
    cases j with
    | zero =>
      obtain ⟨e,rfl⟩ : ∃ e, d = e + 1 := ⟨d-1, by omega⟩
      rw [Nat.zero_mul, Nat.testBit_zero, accum, Nat.pow_succ, ← Nat.mul_assoc]
      simp [Nat.add_mod]
    | succ j =>
      have div : (accum d k * 2^d + 1) / 2^d = accum d k := by
        rw [Nat.add_comm, Nat.add_mul_div_right _ _ (by omega), Nat.div_eq_of_lt h, Nat.zero_add]
      rw [Nat.succ_mul, Nat.testBit_add, accum, div]
      exact ih j (by omega)

private theorem geometric_bit {d k : Nat} (hd : 0 < d)
    (j : Nat) (hj : j < k) : (geometric d k).testBit (j*d) = true := by
  have h : 1 < 2^d := Nat.lt_of_le_of_lt hd (Nat.lt_pow_self (by decide))
  rw [geometric, ← accum_eq, Nat.mul_div_cancel _ (by omega)]
  exact accum_bit hd j hj

/-- Odd proper multiples 3d, 5d, 7d, ... with d = 3 + 2a.
Their source positions start at 3 + 3a and have stride d. -/
def multiples (L a : Nat) : Nat :=
  let d := 3 + 2*a
  geometric d (L/d+1) <<< (3+3*a)

def sieve (S L a : Nat) : Nat → Bool
  | 0 => true
  | k+1 => decide (S &&& multiples L (a+k) = 0) && sieve S L a k

def Clear (S L a b : Nat) : Prop :=
  ∀ t, a ≤ t → t < b → S &&& multiples L t = 0

theorem sieve_clear {S L a k : Nat} (h : sieve S L a k = true) :
    Clear S L a (a+k) := by
  induction k with
  | zero =>
    intro t ha hb
    omega
  | succ k ih =>
    rw [sieve, Bool.and_eq_true] at h
    intro t ha hb
    by_cases ht : t = a+k
    · exact ht.symm ▸ of_decide_eq_true h.1
    · exact ih h.2 t ha (by omega)

theorem Clear.join {S L a b c : Nat} (h : Clear S L a b) (h' : Clear S L b c) :
    Clear S L a c := by
  intro t ha hc
  by_cases htb : t < b
  · exact h t ha htb
  · exact h' t (by omega) hc

theorem odd_factor {d m n : Nat} (h : n = d*m) (hn : n % 2 = 1) :
    d % 2 = 1 ∧ m % 2 = 1 := by
  rw [h, Nat.mul_mod] at hn
  by_cases hd : d % 2 = 0
  · simp [hd] at hn
  · have : d % 2 = 1 := by omega
    simp [this] at hn
    exact ⟨this,hn⟩

theorem table_of_clear {S L k : Nat} (h : Clear S L 0 k)
    (hL : 3 + 2*L ≤ (3+2*k)*(3+2*k)) : PrimeTable S L := by
  intro i hi hb
  refine ⟨by omega, ?_⟩
  intro d hd hs hdiv
  obtain ⟨m, hm⟩ := hdiv
  obtain ⟨hod,hom⟩ := odd_factor hm (by omega)
  have hmle : d ≤ m := Nat.le_of_mul_le_mul_left (hm ▸ hs) (by omega)
  let a := (d-3)/2
  let j := (m-3)/2
  have had : d = 3+2*a := by dsimp [a]; omega
  have hjm : m = 3+2*j := by dsimp [j]; omega
  have hak : a < k := by
    by_cases he : a < k
    · exact he
    have hle : 3+2*k ≤ d := by omega
    have := Nat.mul_le_mul hle hle
    omega
  have hij : i = 3+3*a + j*d := by
    rw [hjm, Nat.mul_add, Nat.mul_comm d 3, Nat.mul_comm d (2*j), Nat.mul_assoc 2 j d] at hm
    omega
  have hj : j ≤ L / d := (Nat.le_div_iff_mul_le (by omega)).2 (by omega)
  have hc := congrArg (fun n : Nat => n.testBit i) (h a (by omega) hak)
  change (S &&& multiples L a).testBit i = Nat.testBit 0 i at hc
  have hg : (multiples L a).testBit i = true := by
    unfold multiples
    dsimp only
    rw [← had, Nat.testBit_shiftLeft, Bool.and_eq_true]
    refine ⟨decide_eq_true (by omega),?_⟩
    rw [show i - (3+3*a) = j*d by omega]
    exact geometric_bit (by omega) _ (by omega)
  rw [Nat.testBit_and, hb, hg, Nat.zero_testBit] at hc
  contradiction

end SmallGoldbach.Grid
