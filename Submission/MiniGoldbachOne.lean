-- Adapted for LeanEval by Elliot Glazer and Codex. Local modules live under Submission.
module

public import Submission.GridBridge
public import Submission.MiniRowsShard0
public import Submission.MiniRowsShard1
public import Submission.MiniRowsShard2
public import Submission.MiniRowsShard3

set_option autoImplicit true

@[expose] public section

namespace SmallGoldbach.Grid
set_option maxRecDepth 10000
set_option maxHeartbeats 0

theorem MiniGoldbachOneReady : Covered 4 547356678 :=
  (Covered.join (Covered.join MiniRows.beginning MiniRows.shard0) (Covered.join MiniRows.shard1 (Covered.join MiniRows.shard2 MiniRows.shard3)))

theorem miniOne : TernaryGoldbach.BinaryGoldbachUpTo 540000000 :=
  MiniGoldbachOneReady.binary (by decide)


end SmallGoldbach.Grid
