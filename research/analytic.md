# One Fourier estimate for both kinds of arc

The target in [SharpFourier](../SharpFourier.lean) is a statement about all odd $N\ge132{,}000{,}000{,}000{,}000$. The hard part was to make the explicit error small enough **at that endpoint**. Raising the transition point makes the analysis easier but extends the range of binary Goldbach that the finite proof must certify.

Write $e(t)=\exp(2\pi i t)$, $L=\log N$, and use the exponentially damped von Mangoldt sum

$$
S_N(\alpha)=\sum_{n\ge1}\Lambda(n)\exp(-n/N)e(n\alpha).
$$

At a reduced fraction $b/q$ with offset $\beta$, put $z=1-2\pi iN\beta$, $r=|z|$ and $X=qr$. Given ordinary RH and primitive Dirichlet GRH, [SharpWave](../SharpWave.lean) proves [SharpWaveAt](../SharpWaveAt.lean) for every real $N\ge 1$ with $L\ge31$. For every such frequency with $X\le3.55\sqrt N$,

$$
\left|S_N(b/q+\beta)-\frac{\mu(q)}{\varphi(q)}\frac{N}{z}\right|
\le 1.045\sqrt{NX}(\log X+4)+580X+7L^2\sqrt X.
$$

The lower logarithmic threshold also covers $N/2$ at the transition. Only frequency zero is needed at that second scale.

## Why a Poisson kernel works

The Mellin transform gives a sum over zeros. An estimate organized by height would require many separate bounds varying with the twist. Instead, one positive kernel controls the full set of critical zeros, with analytic multiplicities.

Let $F$ denote the completed function of a primitive nonprincipal character of conductor $d$, or the entire regularization of the zeta function when $d=1$. Put $u=1/2+R$ for $R\ge1$. Subtract two contour identities, one for each of

$$
\frac{F'(w)}{F(w)(w-u)}\quad\text{and}\quad
\frac{F'(w)}{F(w)(w-(1-u))}.
$$

The difference has a quadratic denominator. On a large square of half-side $T\ge2R$ where the logarithmic derivative is bounded by $M$, [PoissonContour](../PoissonContour.lean) bounds the residual error by $12MR/T$. [PoissonHeights](../PoissonHeights.lean) and [PoissonSquares](../PoissonSquares.lean) supply squares along which it tends to zero. Centering the auxiliary zero-removal disc at 2 avoids putting a possible central zero at its center.

In the real part all relevant zero weights are nonnegative. On the critical line, including the central point, the weight is $P_R(t)=2R/(R^2+t^2)$. [PoissonCount](../PoissonCount.lean) and [PoissonSlope](../PoissonSlope.lean) reduce the bound to a real-axis logarithmic derivative. [PoissonZeros](../PoissonZeros.lean) gives, for any finite subset of critical zeros,

$$
\sum_{\rho} m_\rho P_R(\Im\rho)\le\log(dR)+4.
$$

RH and GRH put every needed nontrivial zero in the scope of that estimate.

### Choosing the radius

At first we took $R=r$. The leading coefficient was $1.254$. [WaveSharpReal](../WaveSharpReal.lean) and [WaveSharpGamma](../WaveSharpGamma.lean) instead take $R=\max(1,5r/6)$ and prove, for $s=1/2+it$,

$$
|\Gamma(s)z^{-s}|\le1.045\sqrt r\,P_R(t).
$$

Write $x=|t|/r$. For $r\ge6/5$, a Taylor lower bound for $\exp x$ gives $5/6+6x^2/5\le(5/6)\exp x$. For $r<6/5$ the radius is 1. When $x\ge1/4$, the useful bound is $1+x^2\le(5/6)\exp x$. The outstanding corner uses the exact identity $|\Gamma(1/2+it)|^2=\pi/\cosh(\pi t)$. Keeping both exponential terms avoids a loss near the real axis.

[SharpCharacter](../SharpCharacter.lean) applies the kernel count to the twisted part and retains the original estimate for the untwisted correction. [SharpContour](../SharpContour.lean) collects the shifted line and origin terms. Character orthogonality, induced Gauss sums and a correction for the prime divisors of $q$ give the full rational-frequency estimate via [FullWaveComparison](../FullWaveComparison.lean) and [SharpWave](../SharpWave.lean).


## From a pointwise estimate to a positive coefficient

For $L\ge32.5$ the major arcs use $q\le1.1L^2$ and $|N\beta|\le2L/\varphi(q)$. [SharpAtoms](../SharpAtoms.lean) proves disjointness and accounts for the interval at each end of the unit period. Dropping one of those intervals would lose part of the principal contribution.

There are two different ways to use the pointwise estimate in [SharpArcs](../SharpArcs.lean).

* On a major arc the pointwise error from replacing the wave by the local model is at most $0.0031N/L$.
* On the complement we use Dirichlet approximation at scale $2.5\sqrt N$. The estimate $q^3\le16\varphi(q)^4$ helps control the principal part as the denominator increases. Splitting according to the size of $X$ is essential. In units of $N/L$ the smaller regime allows $0.36+0.07$ and the larger allows $0.01+0.42$. Each totals $0.43$. Taking the two maxima separately would ruin the bound.

We need a second moment to turn that supremum into a cubic bound. [SharpMass](../SharpMass.lean) estimates the mass at frequency zero using the two scales. [SharpEnergy](../SharpEnergy.lean) then gives

$$
\int_0^1|S_N(\alpha)|^2\,d\alpha\le0.505NL.
$$

This is where the factor of two in the scale matters. Squaring the damped weight changes $\exp(-n/N)$ to $\exp(-2n/N)$. With the supremum on the minor arcs we can now bound the absolute contribution there by $0.21715N^2$.

For odd $N$ the truncated Ramanujan sum has real part at least $1.25$. The main coefficient contains the factor $1/(2e)$ from the exponential weight. [SharpPrincipal](../SharpPrincipal.lean) bounds the truncation error by $0.00112N^2$, leaving more than $0.2287N^2$ for the restricted model. Replacing the cubic model by the actual integral costs at most $0.0071N^2$. [SharpFourier](../SharpFourier.lean) retains a lower bound of $0.22N^2$.

The margin must still pay for proper prime powers, since a nonzero von Mangoldt weight need not come from a prime. [SharpIntegral](../SharpIntegral.lean) uses the upper bound $0.0012N^2$ for that obstruction. The scalar check is

$$
0.22-0.43\cdot0.505-0.0012=0.00165>0.
$$

Consequently the real part of the Fourier coefficient of the cube cannot be accounted for by triples involving a proper prime power. A triple of primes remains. [FromGRH](../FromGRH.lean) joins this result to the [finite proof](finite.md) at their common endpoint.
