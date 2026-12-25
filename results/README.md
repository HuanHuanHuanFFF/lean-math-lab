# Results by mathematical object · 按数学对象检索

不知道题号也可以从这里找结论。每条有可单独引用的路径、双语标题、适用条件、推导与限制，以及固定版本的证明或证书。这个目录选取可复用条目，不把所有历史草稿重新包装成成果。未列入不代表不存在。

**从一个问题开始：** [同一素数能同时服务多个下标吗？](arithmetic-combinatorics/smooth-window-simultaneous-prime.md) · [两个 Sidon 提升单独合法，一起也合法吗？](additive-combinatorics/paired-sidon-lift.md) · [局部最省边的模板为何会失效？](extremal-graph-theory/whole-neighborhood-barrier.md)

[按原问题看已知与未解](by-problem.md) · [机器目录与本地搜索](../catalog/README.md) · [可导入的 Lean API](../docs/REUSE.md) · [完整原始记录](../research/README.md)

**证据怎么读。** “Lean-checked” 只指原记录中已核验的明确声明；其中 library module 在库入口中，research artifact 不在默认构建里。“Conditional” 的结论只在所列输入给定时成立。纸面 AI 审读、作者原报告、有限重放、候选证明和猜想分别标注。反例卡会写明被否定的命题。这里不作人类审稿、全球首创或本次重新验算的声明。

## 线性代数 · Linear algebra

- [用配对分块求 A071999 整数矩阵的行列式](linear-algebra/paired-index-determinant.md) · Determinant of the A071999 paired-index matrix · *Lean-checked · library module*

## 枚举组合 · Enumerative combinatorics

- [超梳递推的边界修正与连续子式闭式](enumerative-combinatorics/continuant-boundary-correction.md) · A boundary correction for the hypercomb continuant · *Lean-checked · research artifact*
- [旧递推分解式遗漏的边界项](enumerative-combinatorics/recurrence-factorization-error.md) · A missing term in a second-order recurrence factorization · *Counterexample · restricted claim*
- [由复根扇区到超梳单峰性的候选论证](enumerative-combinatorics/sector-route-to-unimodality.md) · From a root sector to hypercomb unimodality: candidate route · *Candidate paper proof · partial Lean*

## 算术组合 · Arithmetic combinatorics

- [非对称 Padé 析取约束给出绝对高度，而非全域排除](arithmetic-combinatorics/asymmetric-pade-height.md) · Asymmetric Padé constraints give absolute heights, not exhaustive exclusions · *Author paper proof · not independently replayed*
- [互素余因子迫使两个二项式系数有公共大素因子](arithmetic-combinatorics/binomial-coprime-cofactors.md) · Coprime cofactors force a common large binomial prime · *Lean-checked · library module*
- [以 n−i 为高度的公共素因子结论](arithmetic-combinatorics/binomial-finite-height.md) · A height cutoff for a common prime divisor of two binomial coefficients · *Lean-checked · research artifact*
- [公共大素因子：哪些指标对全部合法 n,j 已验收](arithmetic-combinatorics/binomial-index-coverage.md) · Common large binomial primes: complete index ranges · *Lean-checked · research artifact*
- [共同素因子问题中 n=4j 的全斜率子族](arithmetic-combinatorics/binomial-slope-four.md) · A full slope-four subfamily for common binomial primes · *Author paper proof · not independently replayed*
- [如何从高度界走到七个低指标的全 n,j 纸面证书](arithmetic-combinatorics/bounded-rows-to-seven-indices.md) · From explicit height bounds to coverage of seven whole binomial indices · *Author paper proof · not independently replayed*
- [连续乘积比为四时，固定额外间隙只剩有限三元组](arithmetic-combinatorics/fixed-gap-consecutive-products.md) · A fixed excess gap leaves finitely many ratio-four product triples · *Lean-checked · research artifact*
- [等长不交区间的公共最小公倍数整除差值窗 LCM](arithmetic-combinatorics/interval-lcm-difference-window.md) · An equal interval LCM divides a short difference-window LCM · *Lean-checked · library module*
- [短素数区间假设下排除 LCM 碰撞的两个无界区域](arithmetic-combinatorics/interval-lcm-dusart-regions.md) · Two infinite interval-LCM regions conditional on a short-prime theorem · *Conditional theorem · Lean-checked*
- [后起点小于 89693 的区间 LCM 不相等](arithmetic-combinatorics/interval-lcm-small-height.md) · Noncollision of interval LCMs below 89,693 · *Lean-checked · bounded certificate*
- [素数幂锚点、共同斜率与跨度排除](arithmetic-combinatorics/prime-power-anchors-and-span.md) · Prime-power anchors and a span obstruction for interval LCMs · *Author paper proof · not independently replayed*
- [固定插值源空间中的高次不可约因子数上界](arithmetic-combinatorics/projective-directions-degree-bound.md) · A projective-direction check bounds high-degree factors in a fixed interpolation system · *Paper proof · AI-reviewed*
- [连续乘积比为四的反射和不能是素数幂的两倍](arithmetic-combinatorics/reflected-sum-twice-prime-power.md) · The reflected sum cannot be twice a prime power · *Lean-checked · research artifact*
- [三光滑四项窗口中的同一素数与多指标整除](arithmetic-combinatorics/smooth-window-simultaneous-prime.md) · One prime for many binomial coefficients on a smooth four-term window · *Lean-checked · research artifact*
- [反射和集中于两个素数时的子族有限性](arithmetic-combinatorics/two-prime-cofactor-finiteness.md) · Two-prime concentration gives subfamily finiteness for ratio-four products · *Author paper proof · not independently replayed*

## 素数分布与解析数论 · Analytic number theory

- [有限整数区间内的短素数间隔证书](prime-distribution/certified-short-prime-interval.md) · A certified nearby prime on a finite integer interval · *Lean-checked · bounded certificate*
- [无界 ψ 预算与有限桥如何接回高指标二项式问题](prime-distribution/conditional-chebyshev-to-binomial.md) · Which prime-distribution inputs would close the high-index binomial tail? · *Conditional theorem · Lean-checked*
- [短区间内 ψ−θ 的素数幂增量上界](prime-distribution/local-chebyshev-prime-powers.md) · Local growth of ψ−θ from higher prime powers · *Lean-checked · research artifact*

## 加法组合 · Additive combinatorics

- [区间 [1,513] 上 17 点极大强 Sidon 集的有限证书](additive-combinatorics/maximal-sidon-513.md) · A certified 17-point maximal strong Sidon set in [1,513] · *Finite check · fixed scope*
- [成对整数提升保持强 Sidon 性的充要条件](additive-combinatorics/paired-sidon-lift.md) · When does a two-point integer lift preserve a strong Sidon set? · *Paper proof · AI-reviewed*
- [随机单层 Singer 提升为何留下许多可加点](additive-combinatorics/random-singer-lift-holes.md) · Random single-layer Singer lifts leave many addable points · *Paper proof · AI-reviewed*
- [非基底漏点若线性有界即可小规模极大补全](additive-combinatorics/small-maximal-sidon-conditional.md) · Few nonbase holes suffice for a small maximal Sidon completion · *Conditional · paper argument*

## 对数密度 · Density theory

- [周期密度能否控制激活后有限调和质量？](logarithmic-density/finite-harmonic-majorant.md) · Does periodic density dominate the activated finite harmonic mass? · *Open direction · not proved*
- [有限个整数中心保证剩余集的对数密度存在](logarithmic-density/finite-integer-centers.md) · Logarithmic density for forbidden residues with finitely many centers · *Paper proof · AI-reviewed*
- [有限单剩余类系统的调和预算不等式](logarithmic-density/finite-modulus-budget.md) · A harmonic budget for the density of a finite union of residue classes · *Paper proof · AI-reviewed*
- [塔族反驳只按密度给首次删除点收费](logarithmic-density/first-kill-tower.md) · A tower obstructing density-only first-hit charging · *Counterexample · restricted claim*
- [从超过有限头极限的超额抽出振荡子系统](logarithmic-density/head-excess-extraction.md) · Extracting an oscillating subsystem from excess over all finite heads · *Conditional · paper argument*
- [零中心不一定最大化有限截断下的调和质量](logarithmic-density/zero-centering-harmonic-counterexample.md) · Zero-centering does not maximize finite activated harmonic mass · *Counterexample · restricted claim*

## 极值图论 · Extremal graph theory

- [Clebsch 图最稀疏半集的整数 Gram 证书](extremal-graph-theory/clebsch-half-gram.md) · An integer Gram certificate for the sparsest Clebsch half · *Paper proof · AI-reviewed*
- [无三角图稀疏半集的显式边数上界](extremal-graph-theory/triangle-free-half-density.md) · An explicit sparse-half bound for triangle-free graphs · *Paper proof · AI-reviewed*
- [保留整邻域的模板为何达不到稀疏半集阈值](extremal-graph-theory/whole-neighborhood-barrier.md) · Keeping an entire neighborhood obstructs a sparse-half template · *Counterexample · restricted claim*

## 证明工程 · Formal verification

- [移植证明的验收范围不等于旧证明的验收范围](proof-engineering/portable-binomial-replay.md) · Replaying a packaged proof is not the same as inheriting its earlier certificate · *Partial replay · not a new theorem*
