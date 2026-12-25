# When does a two-point integer lift preserve a strong Sidon set?

**成对整数提升保持强 Sidon 性的充要条件** · Paper proof · AI-reviewed

Distinct positive vertical gaps are necessary and sufficient in the two-points-per-residue construction.

## 命题与适用条件

从模 q 强 Sidon 的不同基底 bᵢ 出发，每个基底只放两个整数 bᵢ+qdᵢ、bᵢ+q(dᵢ+gᵢ)，其中 0≤dᵢ<dᵢ+gᵢ<M。允许重复加数时，所得集合是强 Sidon 集，当且仅当所有 gᵢ 两两不同。

## 为什么成立，或实验如何判别

模 q 化简迫使两个相等二项和使用同一无序基底对。不同基底上方的四个偏移是 0,gᵢ,gⱼ,gᵢ+gⱼ；只有 gᵢ=gⱼ 才会发生交叉碰撞。同一基底的三个偏移因 gᵢ>0 而不同。

## 边界

保证 Sidon，不保证包含极大。即使对某个尺度成功，也不能直接过渡到每个足够大的区间。原论证 §12.1 已经 AI 纸面审读，非 Lean。

## 证据与复用

- [PROOFS.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/results/proofs/PROOFS.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b156-math/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B156-Sidon/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Singer difference set Sidon B2 additive bases paired lifts 竖直间隔 有限几何 加法组合 强西顿集。
