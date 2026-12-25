# Determinant of the A071999 paired-index matrix

**用配对分块求 A071999 整数矩阵的行列式** · Lean-checked · library module

The known determinant identity holds for every natural dimension, including the empty matrix.

## 命题与适用条件

A 的行列用从 0 开始的 Fin n 编号。对角元优先置 1；否则当 i+j+2=n 时置 i+1，其余为 0。对每个 n≥0，det A 等于所有 1≤h≤⌊(n−1)/2⌋ 的 (1−h(n−h)) 之积；n=0 时为空积 1。

## 为什么成立，或实验如何判别

把有非零交叉项的两指标配到同一块，每块贡献一个 2×2 行列式；剩余指标贡献 1。库同时给出从 0 起算的 range 形式，避免调用者自己转换下标。

## 边界

这是已知恒等式的形式化，不是任意配对矩阵的一般定理，也不声称首次发现。

## 证据与复用

- [A071999.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Math/A071999.lean)
- [A071999Audit.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Tests/A071999Audit.lean)
- [ReusingA071999.lean](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/Examples/ReusingA071999.lean)
- [README.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/F1-A071999/README.md)

来源：[原问题与研究记录](../../research/tasks/F1-A071999/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：determinant paired blocks OEIS continuant 行列式 反对角线 配对 分块 Math.A071999。
