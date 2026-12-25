# A projective-direction check bounds high-degree factors in a fixed interpolation system

**固定插值源空间中的高次不可约因子数上界** · Paper proof · AI-reviewed

A complete finite projective calculation feeds a characteristic-zero factor bound, for one specified source contract only.

## 命题与适用条件

固定原文所列 21 项 Hasse 源条件，取 G∈ℚ[N,X]，其 X 次数≤110 且 (1,2) 加权次数≤305。每个满足它们的非零 G，其 X 次数至少 3 的有理不可约因子，按重数计至多 6。

## 为什么成立，或实验如何判别

模 11 的完整源空间有 6 维；对 177156 个规范射影方向，普通组 176628、剩余组 528 分别核验。由原始多项式降模非零、模源核覆盖以及因子次数引理接回有理数域，而非从抽样猜想。

## 边界

不是“所有非竖因子至多 6”。在旧七可载源合同下推出 h≥111；不能解释成减少了原题 (n,j) 实例，也不是完整 COVER7 或 Lean 定理。

## 证据与复用

- [02-h110-q3-candidate.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261004-r7-resource-saturation-146a9702/continuations/20261005-onehour-h110/notes/main/02-h110-q3-candidate.md)
- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261004-r7-resource-saturation-146a9702/continuations/20261005-onehour-h110/reviews/projective110/REPORT.md)
- [REPORT.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B699-Binomial/runs/20261004-r7-resource-saturation-146a9702/continuations/20261005-onehour-h110/REPORT.md)

来源：[原问题与研究记录](../../research/tasks/B699-Binomial/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：projective interpolation Berlekamp factor multiplicity 21 sources mod 11 R7 射影 插值 因子重数 源条件。
