# Random single-layer Singer lifts leave many addable points

**随机单层 Singer 提升为何留下许多可加点** · Paper proof · AI-reviewed

A simultaneous probability bound controls the holes in all nonbase residue fibers of one class of random seeds.

## 命题与适用条件

p 为素数，q=p²+p+1，取大小 p+1 的模 q 强 Sidon 基底。各基底独立均匀取 0,…,M−1 的层，M≥16。对每个非基底剩余类的可加点数 Hᵣ，设 δ=(1−2/M)^(p+2)，则 E Hᵣ≥δM；存在 Hᵣ<δM/2 的概率≤min(1,p² exp(−δ²M²/(18(p+1))))。

## 为什么成立，或实验如何判别

先对每个点列全阻止它加入的碰撞事件，条件化后界住逃过这些事件的概率；改变一个层坐标至多改变相应计数 3，再做有界差估计和并集界。

## 边界

否定某类独立种子配静态修补的期望，不否定特殊种子、相关层、动态修补或原猜想。

## 证据与复用

- [PROOFS.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/results/proofs/PROOFS.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B156-Sidon/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b156-math/REVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B156-Sidon/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：probabilistic combinatorics bounded differences Singer modular lift holes 差集 概率方法 漏点 有界差。
