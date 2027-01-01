# Problem map · 按原问题查看

这里回答两个不同的问题：哪些结论可拿走，原题还缺什么。原题面的题设、历史批次和验收记录保留在原处。若从另一门学科来，请走[数学对象索引](README.md)。

## F1

**A071999 的已知行列式恒等式。** 全 n 的矩阵恒等式已有 Lean 证明；配对分块可望推广属于研究设想，不是已发布的一般定理。

- [用配对分块求 A071999 整数矩阵的行列式](linear-algebra/paired-index-determinant.md) · Determinant of the A071999 paired-index matrix · *Lean-checked · library module*

[题面与历史入口](../research/tasks/F1-A071999/README.md)

## M1

**均匀线性超梳的强独立集。** 递推闭式、旧分解式误差与部分代数证书已核验；从具体超图到全部 n,ℓ 的对数凹/单峰没有完整的 Lean 证明链。

- [超梳递推的边界修正与连续子式闭式](enumerative-combinatorics/continuant-boundary-correction.md) · A boundary correction for the hypercomb continuant · *Lean-checked · research artifact*
- [旧递推分解式遗漏的边界项](enumerative-combinatorics/recurrence-factorization-error.md) · A missing term in a second-order recurrence factorization · *Counterexample · restricted claim*
- [由复根扇区到超梳单峰性的候选论证](enumerative-combinatorics/sector-route-to-unimodality.md) · From a root sector to hypercomb unimodality: candidate route · *Candidate paper proof · partial Lean*

[题面与历史入口](../research/tasks/M1-Hypercomb/README.md)

## B677

**等长不交区间的最小公倍数。** 小高度的全量证书与一般整除引理可复用。给 Dusart 前提可以排除两个无界区域；一般高起点、远间隔仍未全部排除。

- [等长不交区间的公共最小公倍数整除差值窗 LCM](arithmetic-combinatorics/interval-lcm-difference-window.md) · An equal interval LCM divides a short difference-window LCM · *Lean-checked · library module*
- [短素数区间假设下排除 LCM 碰撞的两个无界区域](arithmetic-combinatorics/interval-lcm-dusart-regions.md) · Two infinite interval-LCM regions conditional on a short-prime theorem · *Conditional theorem · Lean-checked*
- [后起点小于 89693 的区间 LCM 不相等](arithmetic-combinatorics/interval-lcm-small-height.md) · Noncollision of interval LCMs below 89,693 · *Lean-checked · bounded certificate*
- [素数幂锚点、共同斜率与跨度排除](arithmetic-combinatorics/prime-power-anchors-and-span.md) · Prime-power anchors and a span obstruction for interval LCMs · *Author paper proof · not independently replayed*

[题面与历史入口](../research/tasks/B677-Lcm/README.md)

## B686

**连续整数乘积之比为四。** 短间隙排除、每个固定间隙的有效有限性不是全题有限化。两素数集中子族的纸证还依赖其采样输入；一般长度、间隙与高度仍可无界。

- [连续乘积比为四时，固定额外间隙只剩有限三元组](arithmetic-combinatorics/fixed-gap-consecutive-products.md) · A fixed excess gap leaves finitely many ratio-four product triples · *Lean-checked · research artifact*
- [连续乘积比为四的反射和不能是素数幂的两倍](arithmetic-combinatorics/reflected-sum-twice-prime-power.md) · The reflected sum cannot be twice a prime power · *Lean-checked · research artifact*
- [反射和集中于两个素数时的子族有限性](arithmetic-combinatorics/two-prime-cofactor-finiteness.md) · Two-prime concentration gives subfamily finiteness for ratio-four products · *Author paper proof · not independently replayed*

[题面与历史入口](../research/tasks/B686-Four/README.md)

## B699

**二项式系数的公共大素因子。** Lean 对全部合法 n,j 接受的完整指标是 {1,2,11,29}∪[35,30000]；另有有限高度与特殊行族。2026 年 10 月本仓历史纸面前沿 R7 为 {3,…,9}，不是当前外部声明的剩余清单。若 [Plasma AI 的主张](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai)及所依赖证明全部成立，未全域排除的指标为 {3,4,5,6,8}；这不改变本仓 Lean 已验收集合。见[公开来源及证据层级](../research/tasks/B699-Binomial/runs/20261230-windmill/frontier.md)。无界高尾没有完整的无条件 Lean 供应。新移植链只重新接受 {1,2}。

- [非对称 Padé 析取约束给出绝对高度，而非全域排除](arithmetic-combinatorics/asymmetric-pade-height.md) · Asymmetric Padé constraints give absolute heights, not exhaustive exclusions · *Author paper proof · not independently replayed*
- [互素余因子迫使两个二项式系数有公共大素因子](arithmetic-combinatorics/binomial-coprime-cofactors.md) · Coprime cofactors force a common large binomial prime · *Lean-checked · library module*
- [以 n−i 为高度的公共素因子结论](arithmetic-combinatorics/binomial-finite-height.md) · A height cutoff for a common prime divisor of two binomial coefficients · *Lean-checked · research artifact*
- [公共大素因子：哪些指标对全部合法 n,j 已验收](arithmetic-combinatorics/binomial-index-coverage.md) · Common large binomial primes: complete index ranges · *Lean-checked · research artifact*
- [共同素因子问题中 n=4j 的全斜率子族](arithmetic-combinatorics/binomial-slope-four.md) · A full slope-four subfamily for common binomial primes · *Author paper proof · not independently replayed*
- [如何从高度界走到七个低指标的全 n,j 纸面证书](arithmetic-combinatorics/bounded-rows-to-seven-indices.md) · From explicit height bounds to coverage of seven whole binomial indices · *Author paper proof · not independently replayed*
- [固定插值源空间中的高次不可约因子数上界](arithmetic-combinatorics/projective-directions-degree-bound.md) · A projective-direction check bounds high-degree factors in a fixed interpolation system · *Paper proof · AI-reviewed*
- [三光滑四项窗口中的同一素数与多指标整除](arithmetic-combinatorics/smooth-window-simultaneous-prime.md) · One prime for many binomial coefficients on a smooth four-term window · *Lean-checked · research artifact*
- [有限整数区间内的短素数间隔证书](prime-distribution/certified-short-prime-interval.md) · A certified nearby prime on a finite integer interval · *Lean-checked · bounded certificate*
- [无界 ψ 预算与有限桥如何接回高指标二项式问题](prime-distribution/conditional-chebyshev-to-binomial.md) · Which prime-distribution inputs would close the high-index binomial tail? · *Conditional theorem · Lean-checked*
- [短区间内 ψ−θ 的素数幂增量上界](prime-distribution/local-chebyshev-prime-powers.md) · Local growth of ψ−θ from higher prime powers · *Lean-checked · research artifact*
- [移植证明的验收范围不等于旧证明的验收范围](proof-engineering/portable-binomial-replay.md) · Replaying a packaged proof is not the same as inheriting its earlier certificate · *Partial replay · not a new theorem*

[题面与历史入口](../research/tasks/B699-Binomial/OVERVIEW.md)

## B156

**极大强 Sidon 集。** 成对提升的合法性不等于覆盖；把非基底漏点统一压到 O(p) 和对所有足够大 N 的转移仍是义务。固定 513 的证书不是无界估计。

- [区间 [1,513] 上 17 点极大强 Sidon 集的有限证书](additive-combinatorics/maximal-sidon-513.md) · A certified 17-point maximal strong Sidon set in [1,513] · *Finite check · fixed scope*
- [成对整数提升保持强 Sidon 性的充要条件](additive-combinatorics/paired-sidon-lift.md) · When does a two-point integer lift preserve a strong Sidon set? · *Paper proof · AI-reviewed*
- [随机单层 Singer 提升为何留下许多可加点](additive-combinatorics/random-singer-lift-holes.md) · Random single-layer Singer lifts leave many addable points · *Paper proof · AI-reviewed*
- [非基底漏点若线性有界即可小规模极大补全](additive-combinatorics/small-maximal-sidon-conditional.md) · Few nonbase holes suffice for a small maximal Sidon completion · *Conditional · paper argument*

[题面与历史入口](../research/tasks/B156-Sidon/OVERVIEW.md)

## B25

**激活同余系统的对数密度。** 有限整数中心子类成立。一般无界中心系统未解；有条件的超额抽取不提供反例，UF 也仍是猜想。

- [周期密度能否控制激活后有限调和质量？](logarithmic-density/finite-harmonic-majorant.md) · Does periodic density dominate the activated finite harmonic mass? · *Open direction · not proved*
- [有限个整数中心保证剩余集的对数密度存在](logarithmic-density/finite-integer-centers.md) · Logarithmic density for forbidden residues with finitely many centers · *Paper proof · AI-reviewed*
- [有限单剩余类系统的调和预算不等式](logarithmic-density/finite-modulus-budget.md) · A harmonic budget for the density of a finite union of residue classes · *Paper proof · AI-reviewed*
- [塔族反驳只按密度给首次删除点收费](logarithmic-density/first-kill-tower.md) · A tower obstructing density-only first-hit charging · *Counterexample · restricted claim*
- [从超过有限头极限的超额抽出振荡子系统](logarithmic-density/head-excess-extraction.md) · Extracting an oscillating subsystem from excess over all finite heads · *Conditional · paper argument*
- [零中心不一定最大化有限截断下的调和质量](logarithmic-density/zero-centering-harmonic-counterexample.md) · Zero-centering does not maximize finite activated harmonic mass · *Counterexample · restricted claim*

[题面与历史入口](../research/tasks/B25-LogDensity/OVERVIEW.md)

## B128

**无三角图的稀疏半集。** 一般界 C₊ 仍高于 1/50；Clebsch 吹胀反驳的是整邻域模板，不是稀疏半集猜想。

- [Clebsch 图最稀疏半集的整数 Gram 证书](extremal-graph-theory/clebsch-half-gram.md) · An integer Gram certificate for the sparsest Clebsch half · *Paper proof · AI-reviewed*
- [无三角图稀疏半集的显式边数上界](extremal-graph-theory/triangle-free-half-density.md) · An explicit sparse-half bound for triangle-free graphs · *Paper proof · AI-reviewed*
- [保留整邻域的模板为何达不到稀疏半集阈值](extremal-graph-theory/whole-neighborhood-barrier.md) · Keeping an entire neighborhood obstructs a sparse-half template · *Counterexample · restricted claim*

[题面与历史入口](../research/tasks/B128-SparseHalf/OVERVIEW.md)
