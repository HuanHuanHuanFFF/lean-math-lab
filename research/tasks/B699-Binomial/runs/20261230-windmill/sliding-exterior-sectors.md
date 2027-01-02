# Exact sector spectrum of rotating binary boxes; a sharp dilute exclusion cost

Consider length-\(N\) words over \(\{0,\ldots,K\}\). Every \(L\)-window must have sum at most \(H\), and every \((L-1)\)-window sum at least \(H-K\); let \(\rho_{L,K}(H)\) be the exponential growth base. These are the [sliding sectors](pascal-sector-entropy.md), \(L\ge2\). Our three results:

* At capacity one the full sector matrix has an exact exterior-power representation. One degree-\(L\) trinomial replaces a matrix of order \(\binom LH\); even and odd sectors require **opposite boundary signs**. Increasing mass by two improves the rate exactly when \(3(H+1)<L+1\).
* As \(L\) grows, the unique maximum is attained at \(H=\lceil L/3\rceil\) for **every** \(L\ge2\), via a separately attributed 2026 theorem; an independent argument proves the large-\(L\) case. The bulk entropy is a Lobachevsky integral. Its peak is the classical Mahler measure of \(1+x+y\), not a new evaluation of a constant.
* For **all** capacities \(K\ge1\), a fixed mass \(H\) has \(L\log\rho_{L,K}(H)=H(\log L-\log\log L+o(1))\), uniformly in capacity. At binary capacity we identify even the leading interaction correction. In particular there is **no universal carry allowance** saturating the repunit family: for any fixed prime and any fixed number of successive allowances, some slopes have a strict jump at each. This describes a fixed-prime Pascal slice, not a solution or a new full indicator of Erdős #699.

## The free exterior power

For \(1\le H\le L\) set \(s=(-1)^{H-1}\) and define \(T_s\) on \(e_0,\ldots,e_{L-1}\) by
\[
 T_s e_0=e_0+s e_{L-1},\qquad T_s e_j=e_{j-1}\quad(j>0).
\]
The binary sector matrix, with source columns, equals \(\bigwedge^H T_s\) in the increasing subset basis. Indeed each occupied place other than 0 shifts left. The particle at 0 can remain only if spot 1 was empty (a repeated wedge vanishes), or wrap to \(L-1\). Wrapping crosses all \(H-1\) other basis vectors; its sign cancels \(s\). The surviving configurations are precisely the rotating-box transitions, with coefficient one. This also handles a fully occupied ring. The empty sector has rate one.

The characteristic polynomial of \(T_s\) is \(z^{L-1}(z-1)-s\) (expand its determinant, or use the cyclic basis). Thus \(\rho_{L,1}(H)\) is the **product of the \(H\) largest root moduli**. More strongly the trace at time \(k\) is the \(H\)-th elementary symmetric polynomial of the \(k\)-th powers of the roots. It counts all marked cyclic binary words of length \(k\), reading short periods repeatedly even when \(k<L\). This is an application of exterior powers / non-intersecting paths. For related restricted-permutation dynamics see [Schmidt–Strasser](https://arxiv.org/abs/1510.01068); no claim of priority for the transfer method.

## Ordering the roots: the exact two-step rule

On \(|z|^{L-1}|z-1|=1\), write \(z=r(\theta)e^{i\theta}\). Every ray crosses exactly once: the radial logarithmic derivative at a crossing is \(L-1+\Re(z/(z-1))>0\). For \(r\ge1\) the added term is nonnegative; when \(r<1\) its absolute value is less than one since \(|z-1|>1\). Every crossing is upwards, and the endpoint values are zero and infinity. The radius strictly decreases for \(0<\theta<\pi\) since the modulus at fixed radius strictly increases there. The lifted phase
\[
 t=(L-1)\theta+\arg(z-1)
\]
strictly increases from \(0\) to \(L\pi\). For instance put \(D=L-1+z/(z-1)\); along the level curve \(d t/d\theta=|D|^2/\Re D>0\). Extend \(f(t)=\log r(\theta(t))\) evenly and \(2L\pi\)-periodically. Then
\[
 \log\rho_{L,1}(H)=\sum_{j=1-H,\,3-H,\ldots,H-1} f(\pi j).
\]
In particular \(\log\rho(H+2)-\log\rho(H)=2f((H+1)\pi)\). Its sign is that of \(L+1-3(H+1)\): the unit circle crossing is \(z=e^{i\pi/3}\), where \(z-1=e^{2i\pi/3}\). This is **exact for every** \(0\le H\le L-2\), including ties. The best sector of each parity collects exactly the positive log-moduli (unit roots do not matter). Its base is therefore the ordinary Mahler measure of the corresponding signed trinomial.

## Bulk law and the winning integer

If \(H/L\to a\), \(0\le a\le1\), then
\[
 \log\rho_{L,1}(H)\longrightarrow
 -\frac1\pi\int_0^{\pi a}\log(2\sin(x/2))\,dx .
\]
Indeed all radii tend uniformly to one: \(r\le g_L\), where \(g_L^{L-1}(g_L-1)=1\), while \(r<1\) gives \(r\ge2^{-1/(L-1)}\). The phase differs from \((L-1)\theta\) by at most \(\pi\). Use \((L-1)f=-\log|z-1|\) in the Riemann sum away from zero. The omitted first \(\epsilon L\) roots contribute at most \(O(\epsilon\log(1/\epsilon)+(\log L)/L)\): the \(j\)-th angular mesh point has distance from 1 at least \(c(j+1)/L\) near zero (use the phase bound except at the first two points, where \(g_L-1\gg1/L\) is the minimum distance). This also proves uniformity in \(H\). The unique maximizer of the limiting integral is \(a=1/3\); the maximum equals \(m(1+x+y)\) by Jensen's formula in one variable and \(\int_0^\pi\log(2\sin(x/2))\,dx=0\). The constant and asymptotics of the *unrestricted* signed-trinomial Mahler measures have prior literature, including [The Mahler measure of trinomials of height 1](https://doi.org/10.1017/S1446788713000633).

Here the finite winning **sector** is more specific. If \(H/L\) stays in a compact neighborhood of \(1/3\),
\[
 \log\rho(H+1)-\log\rho(H)=f((H+\tfrac12)\pi)+O(L^{-3}).
\]
To see this, use the **complement** grid. The sum over each entire parity grid is zero (the constant coefficient of each polynomial has modulus one). Thus minus the sector log is the sum over the midpoint grid of mesh \(2\pi\) on the interval \([H\pi,(2L-H)\pi]\), bounded away from the logarithmic singularity. On this arc \(f^{(j)}=O_j(L^{-j-1})\), \(0\le j\le4\): use \(\log r=-(L-1)^{-1}\log|z-1|\) and \(d\log z/dt=i/D\) repeatedly, with \(|z-1|\) bounded below there. The midpoint Euler–Maclaurin formula is the integral divided by \(2\pi\), a constant times the difference of endpoint first derivatives, and \(O(L^{-4})\); the first-derivative correction changes by \(O(L^{-3})\) as \(H\) changes by one. Taking the difference gives the displayed formula. At \(t_0=(L+1)\pi/3\), \(f=0\) and \(f'(t_0)=-(\sqrt3/2)/((L-1/2)^2+3/4)\). The two-step rule already leaves only the two parity peaks (and possible boundary ties), all a bounded distance from \(t_0/\pi\). There \((H+1/2)\pi\) stays at least \(\pi/6\) away from \(t_0\). Hence for sufficiently large \(L\) the adjacent differences have the sign of \(t_0-(H+1/2)\pi\). The unique winning mass is the nearest integer to \((L+1)/3\), namely \(\lceil L/3\rceil\). Numerically this works from \(L=2\); we do **not** turn that observation into a proof: the external theorem in the next section supplies the finite decision.

## Full finite decision from a 2026 external theorem

The independent asymptotic argument just given has a cutoff. An external result removes it **completely**. [Paul M. Voutier, arXiv:2609.37886v1, Theorem 1.5](https://arxiv.org/html/2609.37886v1), submitted 2026-09-29, proves the Smyth sign criterion for all relevant coprime exponents, not just the asymptotic regime of Flammang. We checked the statement and sign normalization against the original preprint; we did not replay its analytic proof in Lean. Here is the entire reduction.

Let \(M_0=M(1+x+y)\), with multiplicative Mahler measure. The best fixed-parity sector has base \(M(z^L-z^{L-1}-s)\), \(s=(-1)^{H-1}\). Its reciprocal polynomial, up to sign, is \(z^L+s z-s\). Replacing \(z\) by \(-z\) and multiplying by signs where needed yields:

| | odd \(H\) | even \(H\) |
|---|---|---|
| odd \(L\) | \(z^L+z+1\) | \(z^L-z+1\) |
| even \(L\) | \(z^L-z-1\) | \(z^L+z+1\) |

Voutier at \(n=L,k=1\) puts the all-plus polynomial strictly **below** \(M_0\) exactly when \(3\mid L+1\); the other listed polynomial is strictly below exactly when \(3\nmid L+1\). Handle \(L=2\) directly (empty/full rate 1, one-particle rate the golden ratio). Therefore the two parity maxima are on **opposite** sides of \(M_0\); the larger parity is the parity of \(H_*=\lceil L/3\rceil\) (six residues modulo 6). Its momenta through \(\pm(H_*-1)\pi\) lie strictly inside \(t_0=(L+1)\pi/3\), and the next pair \(\pm(H_*+1)\pi\) lie strictly outside. The exact two-step rule proves that \(H_*\) is the **unique maximizer for every \(L\ge2\)**. By the preceding [log-concavity theorem](pascal-sector-entropy.md), each single increment up to that maximum is strictly positive: an earlier zero or negative increment could not be followed by a positive one. Thus the first saturation allowance on the binary repunit ray of length \(L\) is **exactly** \(\lfloor(L-1)/3\rfloor\). This is a consequence of Voutier plus the transfer and sector-access identifications, not a new proof of Smyth's conjecture. [Lean](BinarySectorPeak.lean) checks the finite parity reduction, strict placement of the neighboring labels, and the discrete budget equality; it does not certify Voutier's theorem.

## Dilute law, uniformly in capacity

Write \(N=L-1,\ w_0=N\log g_L\), so \(w_0=\log L-\log\log L+o(1)\). At fixed phase \(t\), define \(w=N\log z\) using the continuous branch from \(t=0\). It solves
\[
 F_N(w)= F_N(w_0)+it,\qquad
 F_N(w)=w+\log w+\log((e^{w/N}-1)/(w/N)).
\]
On every fixed-radius neighborhood of \(w_0\), \(F_N'=1+1/w+O(1/N)\), \(F_N''=-1/w^2+O(1/N^2)\), \(F_N'''=O(w_0^{-3})\). Inverting along the fixed phase interval gives
\(\Re w=w_0-t^2/(2w_0^2)+O_t(w_0^{-3})\). Consequently, for each fixed \(H\ge2\),
\[
 H\log g_L-\log\rho_{L,1}(H)
 \sim \frac{\pi^2 H(H^2-1)}{6(L-1)w_0^2}.
\]
For \(H=1\) there is exactly no loss. The cubic coefficient in \(H\) is the sum of squared phase labels, not a fit to spectral data.

For general \(K\ge1\) the binary language at mass \(H\) is still admissible: raising capacity only relaxes the lower bound. Conversely any admissible word splits into \(H\) labelled binary streams, each with minimum spacing \(L\). In chronological order assign the marks (including multiplicities at the same position) to free streams; the length-\(L\) upper bound guarantees availability, including truncated end windows in words of length at least \(L\). Use the first free label to make the map deterministic; forgetting the labels recovers the entire word. Single-stream growth is \(g_L\) by the last-symbol recurrence. Thus
\[
 \rho_{L,1}(H)\ \le\ \rho_{L,K}(H)\ \le\ g_L^H
\]
for all \(K\ge1,\ L\ge H\), giving the uniform dilute law and even bounding its exclusion cost between zero and the binary loss above. Fix any \(K=p-1\) and \(D\). The exponents for \(H=(d+1)K,\ 0\le d\le D\), are then strictly increasing for all sufficiently large \(L\); apply the previously proved [access-to-sectors rule](rational-ray-depth-jump.md). This is consistent with log-concavity: once saturation occurs on **one** ray it is permanent, but there is no bound on the saturation depth **over all** rays.

**Reproduction.** [Independent integer checker](verify/sliding-exterior-sectors.py) compares 468 cyclic word counts to signed one-body characteristic coefficients, without using a floating eigenvalue or the box transition matrix. Its optional `--numeric` checks the parity comparison through \(L=80\) and illustrates the slowly convergent dilute correction through \(L=10^{30}\). The analytic conclusions above are paper proofs, not Lean certifications.