# A tower obstructing density-only first-hit charging

**塔族反驳只按密度给首次删除点收费** · Counterexample · restricted claim

A published tower mechanism yields a precisely described first-kill residual rather than a counterexample to the density problem.

## 命题与适用条件

取 r≥1、正整数 u，nⱼ=u·2^(r−j)·3ʲ，j=0…r。在 j<r 的行选 aⱼ≡u·3ʳ(1+2^(r−j−1)) mod nⱼ，末行 aᵣ=0。最后一行首次删除的点恰为 u·3ʳ(1+2ʳt)，t≥0。

## 为什么成立，或实验如何判别

写末行点为 x=u·3ʳv，各前行已激活。消去公因子后逐项排除 v 的余类，剩下 v≡1 mod 2ʳ；首项远早于集合周期所暗示的尺度。

## 边界

因此不能只给单行按最终周期密度统一次数收费，仍可能有跨行补偿。原稿明确此塔在 Chojecki 的部分结果中已有先例。

## 证据与复用

- [first-kill-obstruction.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/first-kill-obstruction.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B25-LogDensity/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：first-hit first-kill Chojecki tower logarithmic density 逐行收费 塔 首次删除 单行密度。
