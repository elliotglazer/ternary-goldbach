# Research notebook for the standard runner

[The theorem](../GoldbachSolution.lean) · [Uniform Fourier estimates](analytic.md) · [Finite calculation](finite.md) · [Reproduction and review](verification.md)

Elliot Glazer directed the project and selected the submission target. Codex agents worked on the mathematics, Lean implementation, witness generation, review and integration. This notebook records how the argument changed, including discarded approaches and what the experiments established. The [earlier notebook](https://github.com/elliotglazer/ternary-goldbach/tree/7effd3eb211cae9ad064daa1ce4cdd6d5db11ba9/research) preserves the longer development history. Computational records there refer to the revisions named in those records.

## What the November experiment taught us

The [November candidate](https://github.com/elliotglazer/ternary-goldbach/tree/3ca2fcf7e3dd1897ff242d8e482aa7f82abe263b) put a large binary calculation underneath a proof from GRH. Its binary endpoint was 564,386,325,504. We knew how to split ranges, reuse compiled modules during development and combine the two arguments. The complete theorem imported with just the three ordinary Lean axioms. That still left the cost of rebuilding and checking the solution from source.

A private rehearsal with 32 CPUs, 64 GiB and no swap built the solution in 6,266.44 seconds and exported it in 1,946.365 seconds. The solution export alone occupied 6,079,160,562 bytes. We observed NanoDa and then Lean's checker at work. A scheduled cutoff interrupted comparison before a full verdict. Those observations establish a build and an export. They give no acceptance result or upper bound on the time needed for all checkers.

We saw two quite different bottlenecks. A generated module could finish emitting its Lean artifacts and still spend a long time producing C. Changing the representation of a bitmap brought the corresponding module down to 83 seconds in a later diagnostic. Separately, two interval verifications running together spent most of their time under memory pressure before producing artifacts. Splitting the work into smaller pieces fixed that immediate problem. Neither observation gave us a reason to expect that the exported proof terms would be cheap to replay.

For the next attempt the objective was an ordinary public runner. We chose to reduce the amount of mathematics certified by exhaustive computation. We kept a comparison with the previous architecture so the new proof could be checked a piece at a time.

## Choosing an analytic foundation

[The Artin development](https://github.com/markprizmic1-source/artin-lean/tree/2d3fe54851211576235cba6c82e85b45a2ba8dda) provided an example of using OpenAI's ERH work with Lean 4.36. We first considered proving a bridge through the Dedekind zeta function of a cyclotomic field. That would have required a factorization and a careful zero argument. Reading the available statements saved that detour.

[GoldbachOpenAI](../GoldbachOpenAI.lean) uses an ordinary RH theorem and a theorem for primitive Dirichlet characters directly. In the latter, the exceptional set of trivial zeros consists of integers whose real parts are nonpositive. The positive real part in the open strip excludes each of them, including the possible boundary value zero. This accounts for the only mismatch in the formulations we need. We kept this interface small so the Goldbach argument could be developed and timed without repeatedly rebuilding its analytic foundation.

The OAI directory contains the transitive source dependencies of the imported results from Mark Vladimir Prizmic's port. We keep their module names, organization and notices. [NOTICE](../NOTICE) records attribution. The port and OpenAI's [original work](https://github.com/openai/math/tree/0a7d702ba75db81ba09de7600adeefcd637588c1/lean) have separate histories.

## Working inward from both ends

The large-number and small-number teams shared one quantity, the transition point. Improving either end could make a whole layer of the other end unnecessary.

1. On the large side we pursued an exponentially weighted Fourier sum. A single majorant for the Gamma factor and a Poisson estimate for zeros allow one bound to be used near and far from small-denominator rationals. Optimizing the radius improved the leading constant from 1.254 to 1.045. We also needed a tight second moment. The [analytic notes](analytic.md) give the final error budget and the role of the second scale.
2. On the small side we tried several combinations of a directly checked binary range and ladders of primes. For example, a binary endpoint of 10,737,418,240 took 58,740 ladder rungs in one experiment. Cutting the endpoint to 3,221,225,472 took 194,407. The extra witnesses push back against the savings from a smaller binary calculation.
3. The decisive improvement was to use the sharper short-interval estimate under RH at the new transition point. A gap constant of 46.46 in place of 65.2 lets the same prime-existence argument bridge the entire remaining interval with a binary range of just 536,870,912. The [finite notes](finite.md) explain how to fit it and how the witnesses are checked. We removed the prime ladder.

The ratio of the old and new binary endpoints is about 1,051. That measures how much smaller the target interval is. It is not a prediction for elapsed time. Analytic work, compilation, export and independent kernel replay all have different cost structures.

## Integration decisions

We split the proof at [FromGRH](../FromGRH.lean). A team changing a zero bound, an arc integral or a binary witness can build this target and state exactly which analytic hypotheses remain. [CompletedGoldbach](../CompletedGoldbach.lean) instantiates the two hypotheses. The tiny solution file fixes the public namespace and statement. The challenge is a separate root.

For the release we kept the reachable proof sources, the attribution and the code to reproduce the finite witnesses. Experiments with weaker bounds, discarded ladders, generated object files and machine-specific logs belong outside the evaluation tree. The historical archive, the formulas in these notes and the checked Lean sources distinguish discovery work from the final argument.
