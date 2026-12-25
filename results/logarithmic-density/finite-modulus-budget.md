# A harmonic budget for the density of a finite union of residue classes

**有限单剩余类系统的调和预算不等式** · Paper proof · AI-reviewed

For a finite system of distinct moduli, periodic union density bounds the sum of reciprocal moduli.

## 命题与适用条件

F 为有限非空互异正模数的集合，每模数任取一个剩余类；全部模数≤M。令 δ 为完整周期并集的密度，H_M=1+1/2+…+1/M。则 Σₙ∈F 1/n≤δH_M。

## 为什么成立，或实验如何判别

在公周期上按素数坐标压缩：把余类移向零不会增大并集密度。对倍数集再应用调和关联不等式。

## 边界

δ 是整个周期并集的绝对密度，不是加在某个头部之外的新增密度，也不是任意截断的调和质量。

## 证据与复用

- [universal-modulus-budget.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/universal-modulus-budget.md)
- [finite-integer-centers.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/finite-integer-centers.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B25-LogDensity/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：union of residue classes CRT harmonic sum compression density 模数预算 坐标压缩 绝对周期密度 调和数。
