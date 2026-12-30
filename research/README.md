# 从一道题开始

先选问题，点题名看精确陈述。想判断某条思路是否走过，可以查[按主题排列的批次记录](CATALOG.md)或[外部研究与本仓接入对照](external-results/README.md)。每题的“成果”链接列出证明范围与缺口。

| 问题 | 研究入口 | 可复用结论 |
|---|---|---|
| [B25 · 激活同余系统的对数密度](tasks/B25-LogDensity/README.md) | [无界中心与抽取条件](tasks/B25-LogDensity/OVERVIEW.md) | [成果](../results/by-problem.md#b25) |
| [B128 · 无三角图的稀疏半集](tasks/B128-SparseHalf/README.md) | [稀疏界与构造限制](tasks/B128-SparseHalf/OVERVIEW.md) | [成果](../results/by-problem.md#b128) |
| [B156 · 极大强 Sidon 集](tasks/B156-Sidon/README.md) | [覆盖与提升](tasks/B156-Sidon/OVERVIEW.md) | [成果](../results/by-problem.md#b156) |
| [B677 · 等长不交区间的最小公倍数](tasks/B677-Lcm/README.md) | [各路线与剩余范围](tasks/B677-Lcm/frontier.md) | [成果](../results/by-problem.md#b677) |
| [B686 · 连续整数乘积之比为四](tasks/B686-Four/README.md) | [各路线与剩余范围](tasks/B686-Four/frontier.md) | [成果](../results/by-problem.md#b686) |
| [B699 · 二项式系数的公共大素因子](tasks/B699-Binomial/README.md) | [风车计划](tasks/B699-Binomial/WINDMILL.md) · [历史总览](tasks/B699-Binomial/OVERVIEW.md) | [成果](../results/by-problem.md#b699) |
| [F1 · A071999 行列式恒等式](tasks/F1-A071999/README.md) | [原证明与核验](F1-A071999.md) | [成果](../results/by-problem.md#f1) |
| [M1 · 均匀线性超梳的强独立集](tasks/M1-Hypercomb/README.md) | [候选论证与检查点](tasks/M1-Hypercomb/README.md#当前尝试与检查点) | [成果](../results/by-problem.md#m1) |

## 接着做或新开题

- **接着做**。从题目入口找到相关批次，核对最近的证明、反例和失败原因。接续同一目标可沿用原目录。早期记录中的时限、角色和任务指令按历史背景理解。
- **换一条路线**。在原题的 `runs/` 下新建独立批次，链接所用的旧结论。开题只需要写清目标、起点与第一项检查，按需采用[任务模板](../.agents/skills/lean-research/assets/task.md)。
- **提出新问题**。用[中英目录](../catalog/README.md)查重，在 `tasks/` 下建题目目录，写出题面和来源，再补入上表。完整说明见[目录与接续](../docs/STRUCTURE.md)。
- **找定理**。按[数学对象](../results/README.md)浏览，或在仓库根目录运行 `python scripts/find-results.py --task B699`。使用 Lean 模块前先看[导入与验证](../docs/REUSE.md)。

## 早期资料

[候选优先级](赏金猎人候选优先级.md) · [首批调查](2026-09-06-数学研究候选清单.md) · [基础设施候选](2026-09-06-Lean基础设施候选.md) · [三题调查](shared/20261005-target-survey-01a10b87/README.md) · [布局迁移](shared/20260908-layout-integration/README.md) · [历史材料恢复](../docs/ARTIFACTS.md) · [旧调度归档](../docs/archive/README.md)
