# Two infinite interval-LCM regions conditional on a short-prime theorem

**短素数区间假设下排除 LCM 碰撞的两个无界区域** · Conditional theorem · Lean-checked

A formal consumer excludes two regions under an explicit external short-prime input.

## 命题与适用条件

在自然数 k>0、n+k≤m 且 (m−n≤8k 或 n≤369k) 的范围，若给定对每个实数 x≥89693，在 (x,x(1+1/log³x)] 中存在素数，则两区间 LCM 不相等。

## 为什么成立，或实验如何判别

初等高度约束把保留的相等候选压进 m<1480k；外部短区间定理供给后段素数，否则回到 m<89693 的无条件证书。

## 边界

无界短区间输入在该 Lean 链中仍是前提；即使补齐，也不覆盖 m−n>8k 且 n>369k。

## 证据与复用

- [report.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260908-formalization-92c221/report.md)
- [frontier.md](https://github.com/HuanHuanHuanFFF/lean-math-lab/blob/f5a7dced5d476f6b9cae308376e3afc4d268ca4b/research/tasks/B677-Lcm/runs/20260908-formalization-92c221/frontier.md)

来源：[原问题与研究记录](../../research/tasks/B677-Lcm/README.md)。以上链接固定到整理前的源码快照；核验状态引用原记录，本次未重新运行数学验证。

检索词：Dusart prime gap LCM conditional analytic bridge 条件性解析桥 后段素数 最小公倍数。
