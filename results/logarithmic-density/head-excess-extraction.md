# Extracting an oscillating subsystem from excess over all finite heads

**从超过有限头极限的超额抽出振荡子系统** · Conditional · paper argument

A strict limsup excess would produce a legal subsystem with no logarithmic density; no such example is supplied.

## 命题与适用条件

模数 nᵢ 是严格递增正整数，每个只禁一个整数剩余类 aᵢ；第 i 行从 x≥nᵢ 才生效。 令 D 为所有删除点，L_D(N) 为 x∈D、1≤x≤N 的 1/x 之和除以 log N，δ* 为有限头部删除集的周期密度极限。若 limsup L_D(N)>δ*，仅删去部分行便可得到一个无对数密度的子系统。

## 为什么成立，或实验如何判别

交替选取足够远的恢复点和高点；有限头的最终周期性控制低点，保留造成严格超额的有限批次以控制高点。构造时注意被永久省略的行与基底头部的重叠。

## 边界

这是带前提的抽取引理，不给出满足超额条件的实例。全称密度猜想未证；更强 UF 充分条件也未证。

## 证据与复用

- [subsequence-extraction.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/results/proofs/subsequence-extraction.md)
- [REVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/runs/20261005-web-pro-hour-01a10b87/reviews/20261005-b25-delivery/REVIEW.md)
- [OVERVIEW.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B25-LogDensity/OVERVIEW.md)

来源：[原问题与研究记录](../../research/tasks/B25-LogDensity/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：subsequence extraction logarithmic density head-excess tail congruence 振荡 子序列 尾控制 有限头。
