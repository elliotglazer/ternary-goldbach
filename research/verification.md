# Reproducing and reviewing the solution

The public target is `PalomarTernaryGoldbach.ternary_goldbach`. Start from a clean checkout of this branch. Use Elan to select [the pinned toolchain](../lean-toolchain). The [manifest](../lake-manifest.json) records exact Git revisions, including Mathlib at `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`.

## Independent build targets

```sh
lake exe cache get
lake build +FromGRH
lake build +GoldbachOpenAI
lake build GoldbachSolution
```

The last command is sufficient if only the combined result is of interest. The first two build commands let a reviewer separate the Goldbach argument from the cost of the RH and GRH theorems. For a cold project build use a fresh checkout and skip those intermediate builds. The Mathlib cache is independent of the project.

```sh
printf '%s\n' 'import GoldbachSolution' \
  '#check PalomarTernaryGoldbach.ternary_goldbach' \
  '#print axioms PalomarTernaryGoldbach.ternary_goldbach' \
  | lake env lean --stdin
```

The expected axiom set is `propext`, `Classical.choice` and `Quot.sound`. The theorem quantifies over all natural numbers and allows repetition of primes. In particular an odd value just above five is in scope. No primality hypothesis on the input, bound on the input or extra unproved hypothesis appears in the statement.

## Review boundaries

* [GoldbachChallenge.lean](../GoldbachChallenge.lean) is the comparison statement. Its deliberate placeholder is confined to the challenge. It does not enter the import closure of [GoldbachSolution.lean](../GoldbachSolution.lean).
* [comparator.json](../comparator.json) selects the two roots and the declaration. [formalization.yaml](../formalization.yaml) records attribution, the scope of the result and the use of AI.
* The [finite witness generator](../tools/reproduce_prefix.py) is a separate reproducibility aid. From the repository root run `python3 -B tools/reproduce_prefix.py` to check all seven generated source files. Changing that script has no effect on the proof Lean sees. See [finite.md](finite.md) for the division of work between the search and the proof.
* The project includes the needed OpenAI modules as Lean source. No private object store or precompiled Goldbach or ERH archive is needed. The local development process reused compiled modules between iterations. Its elapsed times cannot predict a fresh runner's total time.

## Interpreting the evidence

During development we compiled the analytic foundation and Goldbach argument separately, checked the public statement and its axiom dependencies, and regenerated the finite certificate. A source build, an axiom audit and independent checking of an exported proof answer different questions. In particular, seeing a checker run is insufficient to record a pass. An external result should identify the immutable commit and link to a completed evaluation.

This branch is an evaluation candidate. It makes no claim of registration. The [notebook](README.md) describes the earlier rehearsal and why we changed the argument. Its measurements belong to a different proof.
