# 全球公开前沿与本仓核验

## 2026-12-30：首次基线（持续更新）

- **原问题**：Paul Erdős & George Szekeres, *Some number theoretic problems on binomial coefficients* (1978), [原文](https://www.renyi.hu/~p_erdos/1978-46.pdf)；[T. F. Bloom 的原题记录](https://www.erdosproblems.com/699)及[讨论](https://www.erdosproblems.com/forum/thread/699)，题目页标注最近编辑 2026-12-20。原题是 `p ≥ i`；另一个要求 `p > i` 的加强问题有例外，例如 (28,5,14)。
- [Google DeepMind Formal Conjectures，文件最后修改 2026-12-10，Apache-2.0](https://github.com/google-deepmind/formal-conjectures/blob/149365cf7142af15a213fc43dd45c257019154e9/FormalConjectures/ErdosProblems/699.lean)：原命题标签明确为 open。邻近的 solved 标签分别指单个系数的 Sylvester–Schur 定理和 `j² < n` 的双系数变体。文件中的占位符不能当成外部证明对象。[Allen Graham Hart](https://github.com/AllenGrahamHart/FormalConjectures-Bench/commit/482dacc4d9335240f26218cdc62032da3100392b)的 2026-05-10 提交涉及前一个问题。
- **Paul Lee**（数学与代码协作说明见源项目）, [Erdős Problem 699 in Lean，固定源码，Apache-2.0](https://github.com/Paulee314/erdos699-lean/tree/b45542b556275d0dbcd9275ca9b4b341d0f47337)：原问题加假设 `j² < n`（故所有反例均在 `n ≤ j²`）；[Palomar 登记](https://palomar-registry.org/entry.html?id=PALOMAR-2026-10-27-000020)。12 月源树另含 i=3 必要条件及 i≥4 有条件归约，未把其未形式化的数值搜索作为定理。源码锁 Lean 4.36.0-rc1，与本仓 4.33.1 不同。**已读源码，不代表已在本仓重放。**
- **Plasma AI**，[2026-10-19 发布、12-05 更新的分支主张与核验边界](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai)：作者给出 i=7 及 i≥9 的排除，依赖 van Doorn–Rocca 等有待完全核验的外部稿件；该记录没有把全链标记为已独立核验。i=3 的有限搜索及条件结果、i=4/5 对行的必要条件不同于排除整个指标。**若**这些全部成立，剩余指标为 3、4、5、6、8；不能用这个条件清单代替本仓 Lean 验收清单。
- **仓内旧证据**：[2026-10-07 当时的接续记录](../../OVERVIEW.md)给出原 Lean 链完整指标 `{1,2,11,29} ∪ [35,30000]`，即各该 i 的所有合法 n,j；另一次独立便携移植只接受 `{1,2}`。纸面前沿与可重放的形式化结果分列。
