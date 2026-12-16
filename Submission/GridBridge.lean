-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridRow
public import Submission.TernaryGoldbach.Statement

set_option autoImplicit true

@[expose] public section

namespace SmallGoldbach.Grid

theorem TrialPrime.prime {n : ℕ} (h : TrialPrime n) : n.Prime := by
  refine Nat.prime_def_le_sqrt.mpr ⟨h.1, ?_⟩
  intro d hd hle
  exact h.2 d hd (Nat.le_sqrt.mp hle)

theorem Covered.binary {b bound : ℕ} (h : Covered 4 b) (hu : bound < b) :
    TernaryGoldbach.BinaryGoldbachUpTo bound := by
  intro n he hl hn
  obtain ⟨k,hk⟩ := he
  obtain ⟨p,q,hp,hq,heq⟩ := h n hl (by omega) (by omega)
  exact ⟨p,q,hp.prime,hq.prime,heq⟩


end SmallGoldbach.Grid
