-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Lean

set_option autoImplicit true

@[expose] public section

/-! The balanced parser follows the project's FastHex module. Its output is
an ordinary numeral. All properties of that numeral are separately proved. -/

namespace SmallGoldbach.Grid
open Lean Elab Term

private meta partial def parseHex (b : ByteArray) (lo n : Nat) : Option Nat := do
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
    let a ← parseHex b lo half
    let z ← parseHex b (lo+half) (n-half)
    return (a <<< (4*(n-half))) + z

elab "gridHex% " s:str : term => do
  let b := s.getString.toUTF8
  if b.size = 0 then throwErrorAt s "missing hexadecimal literal"
  let some n := parseHex b 0 b.size | throwErrorAt s "invalid hexadecimal literal"
  return mkNatLit n

example : gridHex% "fedcba9876543210abcde" = 0xfedcba9876543210abcde := rfl

end SmallGoldbach.Grid
