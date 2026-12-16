-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridSieve

set_option autoImplicit true

@[expose] public section

/-!
Sparse sieve. A tag either names a smaller divisor checked earlier, or gives
the depth of an exact progression of ones spaced by d in a bit vector.
The checker verifies the branch, the witness and the covered length.
-/

namespace SmallGoldbach.Grid

def stripes (d : Nat) : Nat → Nat
  | 0 => 1
  | k+1 =>
    let t := stripes d k
    t ||| (t <<< (2^k*d))

theorem stripes_bit (d k j : Nat) (hj : j < 2^k) :
    (stripes d k).testBit (j*d) = true := by
  induction k generalizing j with
  | zero =>
    rw [Nat.pow_zero] at hj
    rw [show j = 0 by omega, Nat.zero_mul, stripes]
    decide
  | succ k ih =>
    rw [Nat.pow_succ] at hj
    rw [stripes]
    simp only [Nat.testBit_or, Bool.or_eq_true]
    by_cases h : j < 2^k
    · exact Or.inl (ih j h)
    · right
      rw [Nat.testBit_shiftLeft, Bool.and_eq_true, decide_eq_true_eq]
      refine ⟨Nat.mul_le_mul_right d (by omega), ?_⟩
      rw [← Nat.mul_sub_right_distrib]
      exact ih _ (by omega)

/-- Every marked table entry is free of the candidate divisor indexed by a. -/
def Excluded (S L a : Nat) : Prop :=
  ∀ i : Nat, i < L → S.testBit i = true →
    (3+2*a)*(3+2*a) ≤ 3+2*i → ¬(3+2*a) ∣ (3+2*i)

def CleanBelow (S L k : Nat) : Prop := ∀ a : Nat, a < k → Excluded S L a

private theorem by_stripes {S L a t : Nat} (hl : L ≤ 2^t*(3+2*a))
    (hb : S &&& (stripes (3+2*a) t <<< (3+3*a)) = 0) : Excluded S L a := by
  intro i hi hs hsq hdiv
  obtain ⟨m, hm⟩ := hdiv
  have ho := (odd_factor hm (by omega)).2
  have hmle : 3+2*a ≤ m := Nat.le_of_mul_le_mul_left (hm ▸ hsq) (by omega)
  let j := (m-3)/2
  have hjm : m = 3+2*j := by dsimp [j]; omega
  have hij : i = 3+3*a + j*(3+2*a) := by
    rw [hjm, Nat.mul_add, Nat.mul_comm (3+2*a) 3, Nat.mul_comm (3+2*a) (2*j),
      Nat.mul_assoc 2 j] at hm
    omega
  have hj : j < 2^t := Nat.lt_of_mul_lt_mul_right (b := j) (a := 3+2*a) (by omega)
  have hc := congrArg (fun n : Nat => n.testBit i) hb
  change (S &&& (stripes (3+2*a) t <<< (3+3*a))).testBit i = Nat.testBit 0 i at hc
  have hg : (stripes (3+2*a) t <<< (3+3*a)).testBit i = true := by
    rw [Nat.testBit_shiftLeft, Bool.and_eq_true]
    refine ⟨decide_eq_true (by omega),?_⟩
    rw [show i - (3+3*a) = j*(3+2*a) by omega]
    exact stripes_bit _ _ _ hj
  rw [Nat.testBit_and, hs, hg, Nat.zero_testBit] at hc
  contradiction

def checkTag (S L a t : Nat) : Bool :=
  if t < 32 then
    decide (L ≤ 2^t*(3+2*a)) &&
    decide (S &&& (stripes (3+2*a) t <<< (3+3*a)) = 0)
  else
    let b := t - 32
    decide (b < a) && decide ((3+2*a) % (3+2*b) = 0)

private theorem tag_sound {S L a t : Nat} (h : checkTag S L a t = true)
    (prior : CleanBelow S L a) : Excluded S L a := by
  unfold checkTag at h
  split at h
  · rw [Bool.and_eq_true] at h
    exact by_stripes (of_decide_eq_true h.1) (of_decide_eq_true h.2)
  · dsimp only at h
    rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq] at h
    intro i hi hs hsq hd
    have hle : 3+2*(t-32) ≤ 3+2*a := by omega
    exact prior (t-32) h.1 i hi hs (Nat.le_trans (Nat.mul_le_mul hle hle) hsq)
      (Nat.dvd_trans (Nat.dvd_of_mod_eq_zero h.2) hd)

def tags (S L a : Nat) : Nat → Nat → Bool
  | 0, _ => true
  | k+1, code => checkTag S L (a+k) (code%256) && tags S L a k (code >>> 8)

theorem tags_sound {S L a k code : Nat} (h : tags S L a k code = true) :
    CleanBelow S L a → CleanBelow S L (a+k) := by
  induction k generalizing code with
  | zero => exact fun h => h
  | succ k ih =>
    rw [tags, Bool.and_eq_true] at h
    intro prior
    have hu := ih h.2 prior
    intro x hx
    by_cases hx' : x < a+k
    · exact hu _ hx'
    · rw [show x = a+k by omega]
      exact tag_sound h.1 hu

theorem table_of_tags {S L k : Nat} (h : CleanBelow S L 0 → CleanBelow S L k)
    (hL : 3 + 2*L ≤ (3+2*k)*(3+2*k)) : PrimeTable S L := by
  intro i hi hb
  refine ⟨by omega, ?_⟩
  intro d hd hs hdiv
  obtain ⟨m, hm⟩ := hdiv
  have ho := (odd_factor hm (by omega)).1
  let a := (d-3)/2
  have had : d = 3+2*a := by dsimp [a]; omega
  have hak : a < k := by
    by_cases he : a < k
    · exact he
    have hle : 3+2*k ≤ d := by omega
    have := Nat.mul_le_mul hle hle
    omega
  rw [had] at hs hm
  exact h (fun j hj => False.elim (by omega)) a hak i hi hb hs ⟨m,hm⟩

end SmallGoldbach.Grid
