# 风车计划：2026-12-31 独立文献研读与陈述审计

本次记录与此前研究批次独立。只学习公开数学文献、数学证明方法及已有形式库；不产生新的求因子程序，也不把旧研究中的待验证猜想变成定理。

## 一、B699 的公开前沿：状态与证据边界

访问日期均为 2026-12-31。

| 材料 | 可核对的结论 | 证据边界 |
|---|---|---|
| P. Erdős、G. Szekeres, *Some number theoretic problems on binomial coefficients*, Austral. Math. Soc. Gaz. 5 (1978), pp. 97–99, [原文](https://users.renyi.hu/~p_erdos/1978-46.pdf) | Conjecture 1, 式 (4) 是原题；式 (5) 是严格阈值加强，原作者已列反例 | 直接读原文，不能把这两个命题等同 |
| E. F. Ecklund Jr., R. B. Eggleton, P. Erdős, J. L. Selfridge, *On the prime factorization of binomial coefficients* (1978), [原刊](https://doi.org/10.1017/S1446788700011770), [原作者文库](https://combinatorica.hu/~p_erdos/1978-31.pdf) | 主定理按素数严格小于下标和素数大于等于下标划分，有12个例外；另一种严格大于下标的划分不是同一个定理 | 同行评审发表；今日核对摘要和主定理范围，没有重放整篇证明 |
| [Liam Price 的 2026-07-18 claim](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_07_18_price) | j≤3i/2 和 n=2j 两个子域已有报告，并由问题网站策展人接受 | 不是期刊论文，也不是本次独立形式认证。前一子域使用上述1978年定理；后一子域证明在此访问未完整取得 |
| Wouter van Doorn 与 Stefano Rocca, *Partial Progress on Erdős Problem #699* (2026-07-25), [原稿入口](https://www.overleaf.com/read/ywsndhgyrzsx), [目录记录](https://erdosproblems.ai/wiki/library/factorials_binomials/van_doorn_rocca_2026_partial_progress_erdos_problem_699) | 报告 i=1,2 或 i≥1476 的排除，以及每个固定 i≥4 的反例集合有限性；有限性没有有效全域上限 | 原稿入口今日返回错误；后者是对稿件的作者记录，不是本次读完、审过或核验的证明；不能直接据此把有限集合认成空集 |
| [Paul Lee 的形式化](https://github.com/Paulee314/erdos699-lean) / [Palomar 登记](https://palomar-registry.org/entry.html?id=PALOMAR-2026-10-27-000020) | 已有 j²<n 的原题变体；12月扩展部分不属于原 comparator 对象 | 对照主仓说明；Palomar 页面本次不可直接打开；没有把数值实验或额外假设的命题升级为无条件全局证明 |
| [Plasma AI 2026-12-05 更新](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai) | 若接受其全部分支，剩余 i=3,4,5,6,8；这是条件性研究前沿 | 条目仍为作者记录，首两项未保留独立审查，第三项有一份审读但非正式认证；未整体移植或重放 |
| [Google DeepMind 699.lean 固定版本](https://github.com/google-deepmind/formal-conjectures/blob/384a0d0e79b08027ae992a3feda8fa75c794806a/FormalConjectures/ErdosProblems/699.lean) | 原题仍标记 open；j²<n 是单独的已解变体；严格阈值加强仍标记 open | 直接核对公开源文件，不把声明文件里的占位符当作完整证明 |

结论：没有足够证据确认全题已解，且本次未新发现一个此前未知、足以消除剩余整个指标的可直接引入定理。文献未取得全文时明确记录，不凭二次摘要将其视为已独立复核。原题网页直访仍受 robots 限制。

## 二、OpenAI 新数学：选读 Nagata 论文

资料：[2026-10-06 发布说明](https://openai.com/index/sharing-ai-progress-in-mathematics/)、[固定目录](https://github.com/openai/math/blob/0364b3e06d1c3b91010358658966a9ae79491f15/CONTENTS.md)。从目录中选择与高阶插值的数学语言有关而非与求取整数素因子有关的第039项。原稿 *Nagata's conjecture for plane curves*（2026-09-23），[固定 PDF](https://github.com/openai/math/blob/0364b3e06d1c3b91010358658966a9ae79491f15/preprints/Nagatas-Conjecture-for-Plane-Curves-September-23-2026/main.pdf)，实读第1节及第5.1节；所取 PDF SHA-256 为 `42a8897d121e2fc0bff7fe5582ea60b4b2304d706658293fb380166f46c56879`。[公开形式化范围](https://github.com/openai/math/blob/0364b3e06d1c3b91010358658966a9ae79491f15/lean/docs/039.md)确认核心条件是 very general points，而不是任意不同点。

### 学到的数学方法

1. **从几何退化到有限线性代数。** 原文第1.2节把假想违反一般位置结论的几何问题经过专门退化，变成一族有限 jet 矩阵的秩问题。即使每个参数对应自己的非零核向量，也无需先证明这些向量构成统一的解析族；验证极限矩阵一个不为零的满列阶子式即可给邻域中的满秩性。这是一个便于分别形式化的证明思路：精确表达矩阵、严格证明收敛，再利用行列式的连续性。
2. **二维插值不只有点数。** 原文引理5.1的假设同时约束单行点数及具有至少 t 个点的行的数目。按行大小降序，每次用在此前所有行均为零的单变量因子乘当前行的插值修正；另一变量仅需当前行点数减一的次数。这样逐行构造证明了带有加权次数预算的评价映射满射。相比单纯的未知数个数大于方程个数，这更精确地说明约束独立性在何种几何分布下成立。
3. **适用性上的关键否定结论。** 该主定理不能移植到预先指定的整数格点。反例甚至是10点三角格 T={(x,y)∈ℕ²:x+y≤3}：一条 y=0 的直线在其中4点的一阶重数为1，其余重数为0，故总重数4大于 √10。它不违反论文定理，恰恰说明这组特殊点不能假设处在该定理的非常一般位置。对小指标已有格点几何论证尤其应守住这一适用范围。没有将该结果直接引入 B699 的数论证明。

没有独立审计 Nagata 完整证明（包括椭圆曲线、theta 退化等深层依赖），不以本次选读作定理正确性的背书，也没有复制其实现。

## 三、Anthropic：采用正式陈述对照而非信任证明名称

[2026-09-04 FLT 形式化报告](https://www.anthropic.com/research/formalizing-fermats-last-theorem)描述了将目标、依赖和证明分离的 DAG 工作流，以及将最终陈述与 Mathlib 原命题进行比较的步骤。FLT 证明的大工程可复用思想是明确形式化缺口和锁定接口，而不是重新构造整座数论基础库。它不直接消除 B699 当前开放的子域。

[David Jordan 2026-12-23 golden library 报告](https://www.anthropic.com/research/tools-for-a-golden-library)指出数学定义错译、假设矛盾导致空真、引用范围错用等问题；报告中的大规模异常计数属于待人工复核的预警，不能当作已经确认的错误总量。最容易在本项目落实的是独立陈述测试、真实实例测试及故意改变阈值时的反例测试。

**已经落实并通过 Lean：** [StatementAudit.lean](StatementAudit.lean) 对照原始1978年命题与 Google DeepMind 的 gcd 编码，证明这两份逻辑陈述等价。它不证明两份陈述中任意一份成立。此外以原作者已经发表的 (28,5,14) 为固定测试，核对两项合法性、固定 gcd=1080、允许 p=5，并证明把 ≥ 改为 > 的语义变异失败。这不是搜索新反例，而是检查已有公开固定例子。模块只依赖 Mathlib，不依赖任何风车计划的旧研究模块。

## 四、形式依赖的实际盘点

当前锁定 Mathlib [0df444a360eaa60ab8c11dca51a86af692955474](https://github.com/leanprover-community/mathlib4/tree/0df444a360eaa60ab8c11dca51a86af692955474)，Lean 4.33.1。

- 原作者使用的普通组合计数恒等式已实现为 [Nat.choose_mul](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/Data/Nat/Choose/Basic.lean)；不必重写阶乘证明。
- [Nat.add_choose_eq](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/Data/Nat/Choose/Vandermonde.lean) 使用反对角线索引。两个标准组合恒等式的本项目原坐标表达已作为接口测试在同一模块通过。它们只涉及计数关系。
- [Lean Comparator](https://github.com/leanprover/comparator) 仓库2026-10-20已归档，说明自 Lean 4.35 起内置相应 Lake 工具；现有项目仍锁4.33.1，不在本轮随意升级。现在采用独立转录+核验的最小接口测试，并不声称运行了新 comparator 或重放外部完整大工程。
- 已知外部短域定理的深层输入（例如1978年关于两种素数范围的定理）尚未在这一批做完整形式化依赖审计，不用公理伪造该定理。固定子域的论文引述、外部审阅、形式化成功是三个不同证据等级。

复现本次接口测试（在依赖完整的仓库根目录执行）：

```sh
lake env lean research/tasks/B699-Binomial/runs/20261231-literature/StatementAudit.lean
```

实际测试环境使用仓库锁定 Lean 4.33.1、上述 Mathlib 固定提交。由于缓存里缺 Vandermonde 对应 .olean，从该提交源码在隔离输出目录补编后运行；[完整公理审计输出](StatementAudit.log) 有6项定理，均只依赖标准三项或其子集。原题本身仍未解决。没有向外部作者通信，也没有引入未获授权的新调度或研究路线。

## 后续纯组合计数研究

[多块比较、短域一列扩展与中心化阶乘判据](../20261231-sol61-counting/README.md) 接续本文已验证的计数组件；有限结论有独立 Lean 证明，渐近阈值有纸面推导和精确整数检验。它不包含共同素因子方法，也不构成原题的新解答。
