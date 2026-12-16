-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridHex

set_option autoImplicit true

@[expose] public section

/-!
An export-friendly representation of a large natural number.
Each leaf is a literal of at most 4096 bits. Interior nodes are applications
of Nat.shiftLeft and Nat.add. The kernel computes and validates the result.
-/

namespace SmallGoldbach.Grid
open Lean Elab Term

private meta partial def leafHex (b : ByteArray) (lo n : Nat) : Option Nat := do
  if n ≤ 16 then
    let mut result := 0
    for i in [lo:lo+n] do
      let c := b[i]!.toNat
      let k ← if 48 ≤ c && c ≤ 57 then some (c-48)
        else if 97 ≤ c && c ≤ 102 then some (c-87) else none
      result := (result <<< 4) + k
    return result
  else
    let half := n / 2
    let a ← leafHex b lo half
    let z ← leafHex b (lo+half) (n-half)
    return (a <<< (4*(n-half))) + z

private meta partial def treeHex (b : ByteArray) (lo n : Nat) : Option Expr := do
  if n ≤ 1024 then
    return mkNatLit (← leafHex b lo n)
  else
    let lowSize := ((n + 1023) / 2048) * 1024
    let highSize := n - lowSize
    let high ← treeHex b lo highSize
    let low ← treeHex b (lo + highSize) lowSize
    let shifted := mkApp2 (mkConst ``Nat.shiftLeft) high (mkNatLit (4*lowSize))
    return mkApp2 (mkConst ``Nat.add) shifted low

elab "gridBlocks% " s:str : term => do
  let b := s.getString.toUTF8
  if b.size = 0 then throwErrorAt s "missing hexadecimal literal"
  let some e := treeHex b 0 b.size | throwErrorAt s "invalid hexadecimal literal"
  return e

example : gridBlocks% "fedcba9876543210abcde" = 0xfedcba9876543210abcde := rfl

end SmallGoldbach.Grid
