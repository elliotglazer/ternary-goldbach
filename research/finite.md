# The finite interval

We need a prime triple for each odd $n$ with $7 \le n \le H$ where $H = 132{,}000{,}000{,}000{,}000$. The proof uses a binary result only through $B=2^{29}=536{,}870{,}912$. Keeping these two scales separate is the most important change to the finite calculation.

## From two primes to three

In [OneGap.lean](../OneGap.lean), `SmallGoldbach.OneGap.upTo` asks for a binary prefix, RH, and the inequalities

$$
B\ge 500{,}000{,}004,\qquad 46.46\sqrt H+4\le B.
$$

For $n\le B+3$, take $p=3$. In particular, $n=7$ leaves $4=2+2$. Otherwise set $x=n-4$. A prime $p$ in $(x-(B-4),x]$ leaves the even remainder $n-p$ between 4 and $B$. For $x<10^9$ apply Bertrand's postulate at $\lfloor x/2\rfloor$. For larger $x$, `prime_below` gets

$$
x-46.46\sqrt x < p\le x.
$$

We used $\sqrt H \le 11{,}490{,}000$, so $533{,}825{,}404$ is already sufficient. The round power of two leaves some margin. RH is a parameter here and [the final application](../CompletedGoldbach.lean) supplies its proof.

### Where 46.46 comes from

Take $v=\sqrt x$ and smooth an interval of log width $w=28.4/v$ with a Gaussian of standard deviation $\delta=2.1/v$. Leave $K=4.3$ standard deviations on each side. The total log width is $(28.4+2\cdot4.3\cdot2.1)/v=46.46/v$. [GapGaussian](../GapGaussian.lean) supplies the transform of this weight. With $a=-K\delta$ and $b=a-w$ it is

$$
M(s)=e^{\delta^2s^2/2}\int_b^a e^{sz}\,dz.
$$

The [explicit formula](../OneGapFormula.lean) compares the resulting weighted von Mangoldt sum with $xM(1)$. Under RH the factor $x^\rho$ has absolute value $v$ at each nontrivial zero. A bound for the sum of $|M(\rho)|$ over arbitrary finite rectangles therefore controls all heights.

The crucial improvement over bounding the two endpoints separately was to retain the sine in their difference. On $s=1/2+it$,

$$
|e^{sa}-e^{sb}| \le 2|\sin(wt/2)| + w/2.
$$

Use the Poisson kernel at radius $r=0.15v$. At $y=|t|/r$ the sine argument has magnitude $2.13y$. On $0.1\le y\le 0.65$, [OneGapFourier](../OneGapFourier.lean) uses a double-angle estimate at $1.065y$ to get a cubic saving. Below this interval the width suffices. Above it the reciprocal bound and Gaussian decay take over. The resulting factor multiplying the Poisson kernel is at most $2.21$.

[PoissonZeros](../PoissonZeros.lean) bounds the sum of the kernel over the zeros with multiplicities. The bound is $11$ when $v\le 500{,}000$ and $12.6$ over the full range. The following budget keeps the fixed cost of removing prime powers visible.

| Contribution | Bound used |
| --- | ---: |
| Main term from the pole | at least $28.34v$ |
| Nontrivial zeros | at most $24.31v$ or $27.846v$ |
| Left vertical integral | at most $1{,}200$ |
| Leakage outside the chosen interval | at most $0.4v$ |
| Proper prime powers | at most $29{,}750$ |

The smaller range leaves $3.63v-30{,}950$, positive from $v\ge31{,}000$. The larger range leaves $0.094v-30{,}950$, positive above the split. A single worst-case bound for the zeros would fail at the low end. [GapLeak](../GapLeak.lean), [GapPowerCount](../GapPowerCount.lean) and [GapPowers](../GapPowers.lean) justify subtracting the last two rows. A prime remains in $(x\exp(-46.46/v),x]$, which gives the required interval.

## Covering even numbers

A row covers $W=2^{20}$ consecutive **even** numbers. The start is $n$ and the targets are $n+2j$ for $0\le j<W$. We avoid storing an individual decomposition for each $j$.

1. [GridSieve](../GridSieve.lean) and [GridWheel](../GridWheel.lean) check one shared table $S$ with $1{,}311{,}034$ positions. If bit $i$ is set then $3+2i$ is prime. The converse is unnecessary. For each small odd divisor $d=3+2a$ the proper odd multiples begin at $3d$, index $3+3a$, and continue with stride $d$. The certificates either exclude its entire progression or exhibit an already excluded smaller factor.
2. Handle $4$ separately. For $6+2j$, a hit in $S$ shifted left by a marked $s$ supplies $3+2s$ and $3+2(j-s)$. This gives the first interval.
3. For each later row, an 18-bit offset $b$ specifies **four** candidate primes $n-3-2(b+u)$ for $u\in\{0,105,210,315\}$. The spacing 210 keeps their residues the same modulo 2, 3, 5 and 7. To certify all the candidates, multiply them into $P$ and check $\gcd(M,P)=1$. The common modulus $M$ is divisible by every odd integer from 3 through 40,500. Each candidate is odd, greater than one and below $40{,}501^2$, so a composite would contradict this gcd.
4. Form $T$ by taking the bitwise union of the four right shifts of $S$ by $u$. Check that the right shifts of $T$ by the chosen $b$ cover all $W$ low bits. A hit at $j$ gives a marked $3+2(j+b+u)$. Adding the corresponding anchor gives exactly $n+2j$. The largest index is $W-1+262{,}143+315$, so the last hit is still inside the table.
5. [GridRow](../GridRow.lean) concatenates half-open intervals. Four shards of 65 rows, after the initial interval, reach the exclusive endpoint $6+(1+4\cdot65)\cdot2W=547{,}356{,}678$. [GridBridge](../GridBridge.lean) turns the elementary divisor predicate into Mathlib's `Nat.Prime`. [FromGRH](../FromGRH.lean) specializes the stronger coverage statement to $B$.

[GridModulus](../GridModulus.lean) proves the common divisor coverage with $M=A C^{16}$. Here $C$ multiplies the 128 odd integers from 3 through 257. The factors of $A$ come from a packed list of indices. Each remaining odd integer in the range has a factor in $C$. Dividing by such a factor shrinks it by at least half. Induction with 16 copies handles multiplicities as well as distinct factors.

## How to reproduce the witnesses

Run `python3 -B tools/reproduce_prefix.py` from the repository root. The generator uses the Python standard library. We used CPython 3.14.7. It sieves candidates for the four anchors, shuffles using the row start as the seed, favors residue classes modulo 105 that have received little coverage, then greedily covers the individual missing bits when at most 900 remain. It emits 6,279 offsets across 260 rows, representing 25,116 anchor occurrences.

The script compares the table, modulus, four shards and endpoint with the checked-in files. Use `--output NEW_DIRECTORY` to inspect the generated sources separately. It refuses to reuse an existing directory. Search order can affect the witnesses. Lean recomputes the relevant predicates regardless of how the witnesses were chosen.

[GridBlocks](../GridBlocks.lean) expands large hex data into balanced shift-and-add expressions with at most 4,096 bits per literal. The table and modulus are transparent, noncomputable mathematical definitions. This avoids producing executable C for two large constants while preserving kernel reduction. No primality oracle, Python process or `native_decide` proof participates in the theorem.
