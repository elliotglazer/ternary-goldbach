# Weak Goldbach in LeanEval

This branch packages the proof of [weak Goldbach](https://lean-lang.org/eval/problems/weak_goldbach/) for Lean 4.36.0. Every odd natural number greater than five is the sum of three primes, with repetition allowed.

[Submission.lean](Submission.lean) supplies the exact requested statement.

```lean
theorem weak_goldbach (n : ℕ) (hn : 5 < n) (hodd : Odd n) :
    ∃ p q r : ℕ, p.Prime ∧ q.Prime ∧ r.Prime ∧ n = p + q + r
```

The [adapter](Submission.lean) swaps the two hypotheses and reverses the equality in [the public theorem](Submission/GoldbachSolution.lean). [CompletedGoldbach](Submission/CompletedGoldbach.lean) supplies RH and primitive Dirichlet GRH from [OpenAI's formal proofs](Submission/GoldbachOpenAI.lean). The argument joins a uniform Fourier estimate to a finite proof at 132,000,000,000,000. Its binary computation extends only to 536,870,912.

## Workspace

The [LeanEval template](https://github.com/leanprover/lean-eval/tree/1752da39adc2990e582c665554d250df94c6a433/generated/weak_goldbach) supplies the comparison files. The workspace uses the [approved 4.36.0 environment](https://github.com/leanprover/lean-eval/tree/1752da39adc2990e582c665554d250df94c6a433/toolchains/v4.36.0) and Mathlib commit `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.

With Elan installed, run the following from the root.

```sh
lake update
lake exe cache get
lake build Solution
printf '%s\n' 'import Solution' '#check weak_goldbach' '#print axioms weak_goldbach' | lake env lean --stdin
```

The expected axioms are `propext`, `Classical.choice` and `Quot.sound`. The evaluator takes only [Submission.lean](Submission.lean) and Lean sources under [Submission/](Submission/) into its own workspace. The benchmark's [Challenge.lean](Challenge.lean) is separate from that proof.

## Provenance and research

The [companion source tree](https://github.com/elliotglazer/ternary-goldbach/tree/bfc85f92f9b4bb369dd488316342444b3da4a666) contains the original module layout. For LeanEval the project modules move under `Submission`. Local imports gain that prefix, and the Goldbach modules carry their existing `autoImplicit` option inside the files. Their mathematical statements and proof bodies are unchanged. The [research notes](https://github.com/elliotglazer/ternary-goldbach/tree/bfc85f92f9b4bb369dd488316342444b3da4a666/research) explain the mathematics, witness generation, experiments and agent contributions.

Dmitrii Zinoviev proved an explicit large-number result under GRH. Jean-Marc Deshouillers, Gove Effinger, Herman te Riele and Dmitrii Zinoviev proved the full GRH-conditional theorem in 1997. Harald Andrés Helfgott proved the unconditional theorem. This Lean argument builds on work by Charlie Reams and uses OpenAI's analytic number theory development through Mark Vladimir Prizmic's Lean 4.36 port. Elliot Glazer directed the project with Codex agents.

See [NOTICE](NOTICE), [third-party licenses](THIRD_PARTY/) and the [Apache 2.0 license](LICENSE). This is a candidate package. The existence of this branch does not imply a submission or a verdict from either evaluation service.
