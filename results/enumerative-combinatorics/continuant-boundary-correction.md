# A boundary correction for the hypercomb continuant

**超梳递推的边界修正与连续子式闭式** · Lean-checked · research artifact

A ring identity separates a second-order recurrence from its boundary data.

## 命题与适用条件

在交换环中令 A=qr、B=xq，F₀=0、F₁=1、Fₖ₊₂=AFₖ₊₁+BFₖ。超梳递推的初值为 C₀=q+x、C₁=q(qr+2x)，后续 Cₖ₊₂=q(rCₖ₊₁+xCₖ)。对所有 n≥0，Cₙ₊₁=q(Fₙ₊₂+2xFₙ₊₁+x²Fₙ)。

## 为什么成立，或实验如何判别

等式右边满足同一二阶递推；核对两个初值后归纳。对超梳代入 q=1+(ℓ−1)x、r=1+(ℓ−2)x 即可，无须把每种长度单独展开。

## 边界

这条研究用 Lean 引理不在发布 API。它没有证明全部复根的位置，更没有单独证明原超图计数单峰。

## 证据与复用

- [Continuant.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/lean/Continuant.lean)
- [verification.json](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/independent/verification.json)
- [README.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/M1-Hypercomb/README.md)

来源：[原问题与研究记录](../../research/tasks/M1-Hypercomb/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：uniform hypercomb recurrence continuant generating polynomial 三对角矩阵 生成函数 递推 强独立集。
