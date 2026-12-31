# Focused primary-source comparison for the counting work

Checked 2026-12-31 by GPT-6.1 Sol Ultra for HuanF. This supplements, not repeats, the day's global B699 audit. It is not a claim that the following search exhausts binomial-inequality literature.

- **Neven Elezović (2015)**, *Asymptotic expansions of gamma and related functions, binomial coefficients, inequalities and means*, J. Math. Inequal. 9(4), 1001–1054, [publisher PDF](https://files.ele-math.com/articles/jmi-09-81.pdf), [DOI](https://doi.org/10.7153/jmi-09-81). §7.8 gives the known rational central-mode estimate used in [the companion note](cayley-exchange.md). Its gamma-ratio framework warns against originality claims for fixed-parameter centered expansions. The finite elementary proof and Lean replay are our implementation/verification work, not a new bound attribution.
- **Vania Mascioni (2012)**, *An inequality for the binary entropy function and an application to binomial coefficients*, J. Math. Inequal. 6(3), 501–507, [publisher PDF](https://files.ele-math.com/articles/jmi-06-47.pdf), [DOI](https://doi.org/10.7153/jmi-06-47). Theorems 1–2 compare a weighted geometric mean with a rational expression; Lemma 3 applies this and Robbins factorial bounds to binomial coefficients, and Theorem 4 bounds partial binomial sums. These are related entropy-scale tools, not a proof of our mixed-mode transport or integer chord certificate as presently written. We make no claim that their methods cannot imply some special cases.
- **Pantelimon Stănică (2001)**, *Good lower and upper bounds on binomial coefficients*, JIPAM 2(3), Article 30, [journal archive PDF](https://ftp5.gwdg.de/pub/EMIS/journals/JIPAM/images/043_00_JIPAM/043_00_www.pdf). Theorem 2.2 uses factorial remainders for scaled binomial coefficients; Theorem 2.5 gives simpler two-sided estimates. These demonstrate that quantitative finite Stirling bounds are well-established. The Kyoto mirror failed in this tool; the EMIS GWDG mirror was read successfully. No proof from this paper is imported as an unchecked Lean axiom.

The relevant searches used the terms binomial coefficient upper/lower bound, gamma ratio, centered expansion, weighted mean, entropy and mode comparison. Publisher/journal originals were read, not AI summaries. No author was contacted and no publication was submitted.

## Evidence classification

- **Known and reused:** Vandermonde, AM–GM, Stirling/Robbins, standard log-concavity, gamma-ratio asymptotics, and the rational central-mode bound above.
- **Independent derivation and formal verification:** the finite rational-product proof and binomial-exchange factorization; these remain known mathematics even though verified independently here.
- **Candidate contribution, priority unconfirmed:** today's exact general-q sharp-potential/equality package, mixed-mode alignment formulation, interval-certified finite comparison and n-aware integer-certificate assembly. They are rigorous local results, not a proven literature novelty or a solution of B699.
- **Not established:** any new full original-problem index, common-prime existence theorem, generic witness algorithm, or publication-ready originality judgment.
