# Zero-centering does not maximize finite activated harmonic mass

**零中心不一定最大化有限截断下的调和质量** · Counterexample · restricted claim

At cutoff 24, equal periodic densities coexist with a strict harmonic-mass advantage for a nonzero residue.

## 命题与适用条件

比较 (模数,余数) 系统 {(2,0),(3,0),(5,2)} 与全部余数归零的系统；两者周期并集密度同为 11/15。按 x≥模数激活，到 N=24 时第一系统的删除调和质量多 1/595。

## 为什么成立，或实验如何判别

避开模 2、3 的两行之后，非零类系统额外删 7 和 17，零中心系统删 5。因此差为 1/7+1/17−1/5=1/595。

## 边界

只反驳“归零最大化局部调和质量”。它不违反 UF 的数值不等式本身，更不是无穷系统无对数密度的反例。

## 证据与复用

- [universal-modulus-budget.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/universal-modulus-budget.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/REVIEW.md)
- [finite_lemma_audit.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/logs/finite_lemma_audit.json)

来源：[原问题与研究记录](../../research/tasks/B25-LogDensity/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：residue classes harmonic mass finite counterexample rearrangement 余类 重排 反例 零中心 1/595 N=24。
