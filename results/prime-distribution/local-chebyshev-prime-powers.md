# Local growth of ψ−θ from higher prime powers

**短区间内 ψ−θ 的素数幂增量上界** · Lean-checked · research artifact

A bound on higher prime powers holds for all real x≥2 and yields two explicit numerical half-line estimates.

## 命题与适用条件

E=ψ−θ，r=4096/4095。对实数 x≥2，有 E(rx)−E(x) ≤ √x·log(rx)/4095 + log²(rx)/(2log 2)。另有 x≥10⁸ 时增量 ≤x/300000，x≥14400000000 时 ≤x/10000000。log 是自然对数。

## 为什么成立，或实验如何判别

分解高次素数幂，按实根区间宽度界定幂和中的 θ 项；数值端点用半线上单调性与精确对数估计，而非扫描到某个很大的 x 后外推。

## 边界

这些实际函数上的界不需要额外素数分布假设。它们控制的是 ψ−θ，不是 ψ 自身的无界差分预算，不能直接推出全域都存在所需素数。

## 证据与复用

- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-local-power-ninetymin/REPORT.md)
- [LP-MASTER-INDEPENDENT-ACCEPTED.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-local-power-ninetymin/reviews/LP-MASTER-INDEPENDENT-ACCEPTED.json)
- [LP-ENDPOINTS-INDEPENDENT-ACCEPTED.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261001-lean-nonr7-01a0f779/continuations/20261005-local-power-ninetymin/reviews/LP-ENDPOINTS-INDEPENDENT-ACCEPTED.json)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Chebyshev psi theta prime powers short interval local bound 4096 4095 切比雪夫函数 素数幂 局部增量。
