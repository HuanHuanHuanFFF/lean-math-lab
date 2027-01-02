# 全球公开前沿与本仓核验

## 2026-12-30：首次基线（持续更新）

- **原问题**：Paul Erdős & George Szekeres, *Some number theoretic problems on binomial coefficients* (1978), [原文](https://www.renyi.hu/~p_erdos/1978-46.pdf)；[T. F. Bloom 的原题记录](https://www.erdosproblems.com/699)及[讨论](https://www.erdosproblems.com/forum/thread/699)，题目页标注最近编辑 2026-12-20。原题是 `p ≥ i`；另一个要求 `p > i` 的加强问题有例外，例如 (28,5,14)。
- [Google DeepMind Formal Conjectures，文件最后修改 2026-12-10，Apache-2.0](https://github.com/google-deepmind/formal-conjectures/blob/149365cf7142af15a213fc43dd45c257019154e9/FormalConjectures/ErdosProblems/699.lean)：原命题标签明确为 open。邻近的 solved 标签分别指单个系数的 Sylvester–Schur 定理和 `j² < n` 的双系数变体。文件中的占位符不能当成外部证明对象。[Allen Graham Hart](https://github.com/AllenGrahamHart/FormalConjectures-Bench/commit/482dacc4d9335240f26218cdc62032da3100392b)的 2026-05-10 提交涉及前一个问题。
- **Paul Lee**（数学与代码协作说明见源项目）, [Erdős Problem 699 in Lean，固定源码，Apache-2.0](https://github.com/Paulee314/erdos699-lean/tree/b45542b556275d0dbcd9275ca9b4b341d0f47337)：原问题加假设 `j² < n`（故所有反例均在 `n ≤ j²`）；[Palomar 登记](https://palomar-registry.org/entry.html?id=PALOMAR-2026-10-27-000020)。12 月源树另含 i=3 必要条件及 i≥4 有条件归约，未把其未形式化的数值搜索作为定理。源码锁 Lean 4.36.0-rc1，与本仓 4.33.1 不同。**已读源码，不代表已在本仓重放。**
- **Plasma AI**，[2026-10-19 发布、12-05 更新的分支主张与核验边界](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai)：作者给出 i=7 及 i≥9 的排除，依赖 van Doorn–Rocca 等有待完全核验的外部稿件；该记录没有把全链标记为已独立核验。i=3 的有限搜索及条件结果、i=4/5 对行的必要条件不同于排除整个指标。**若**这些全部成立，剩余指标为 3、4、5、6、8；不能用这个条件清单代替本仓 Lean 验收清单。
- **仓内旧证据**：[2026-10-07 当时的接续记录](../../OVERVIEW.md)给出原 Lean 链完整指标 `{1,2,11,29} ∪ [35,30000]`，即各该 i 的所有合法 n,j；另一次独立便携移植只接受 `{1,2}`。纸面前沿与可重放的形式化结果分列。


### 晚间专题查重（同日增量）

重新检索共享素数支持、列整除行的平方、四指标模类等组合，并读 Plasma AI 的[剩余五指标研究导览](https://erdosproblems.ai/wiki/research/erdos_699/remaining)和[四、五指标的行整除必要条件原证明](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/indices_4_5_row_zero)（访问 2026-12-30）。作者已有无界行必要条件 $4\mid n$ 或 $9\mid n$，及最后两个行移位的素数幂乘积充分条件；固定斜率的 Lucas 归约和这些已有结果均不应被说成本仓首创。其研究导览继续明确表示 3、4、5、6、8 尚未完成，且在四、五、六、八指标一般情形中有效全域高度界仍缺失；这里的特殊子族定理不能填补这一全域缺口。

本轮新取得的整除平方及共享支持定理是针对不同的、给定列结构的限制。所读两页没有列出这些精确命题；关键词查重也没有得到相同陈述。仅是有限查重，不能推出原创优先权。保留全部自己的证明、明确归因于已知 Lucas/Kummer 行关系及上述外部进展，不把外部未复核声明作为 Lean 假设。

## 2026-12-31 增量：模型实验室的新数学是否改变原题？

- 核对 [DeepMind 当日 main 的 699.lean](https://github.com/google-deepmind/formal-conjectures/blob/384a0d0e79b08027ae992a3feda8fa75c794806a/FormalConjectures/ErdosProblems/699.lean)：第48–49行仍将原题标为 open；第66–69行的已解变体有额外假设。Paul Lee 项目 main 与昨日已读版本相同。Plasma 的 [12月5日研究主张](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai)未给出原题完整解答。今日直接访问 Erdős Problems 题面受索引限制，未将昨日题面冒充今日复核。
- [OpenAI 发布说明](https://openai.com/index/sharing-ai-progress-in-mathematics/)与[固定数学目录（Apache-2.0）](https://github.com/openai/math/blob/0364b3e06d1c3b91010358658966a9ae79491f15/CONTENTS.md)。764份稿件按382个主题归类，正式证据等级不一。目录关键词未见本问题的直接答案；这不是完备文献综述。主题012的结论是相邻整数最大素因子在自然密度下的分布声明，不排除例外稀疏集合，更不直接涉及同一对二项式；主题022的度量有理逼近是几乎处处陈述，不能将依赖原始行的每个有理方向当成典型实数。这两项只核对目录陈述，未重放证明，不引作本仓假设。
- David Jordan 与 Anthropic 合作的[12月23日定义/审计方法](https://www.anthropic.com/research/tools-for-a-golden-library)，以及 Tianyi Peng 等的[9月4日 FLT 项目](https://www.anthropic.com/research/formalizing-fermats-last-theorem)：可借用的是把“核心命题的数学含义”独立于“形式系统接受证明”进行检查，而非把拓扑或模性定理直接应用到 699。今天对 cubic envelope 的实际采用：末端陈述在原始 \(n,j\) 上，翻开 Good 核对同一素数、两项整除与 \(3\le p\)，给出非退化无界取等输入，再审计传递公理。代码为本仓独立撰写，没有移植外部实现。两篇文章自身的大型工程未在这里重编译。

## 2027-01-01：补入此前漏记的公开有限前沿

- [Google DeepMind 原声明](https://github.com/google-deepmind/formal-conjectures/blob/149365cf7142af15a213fc43dd45c257019154e9/FormalConjectures/ErdosProblems/699.lean)：今天核对文件历史，最后一次改动仍为 2026-12-10；原题 `erdos_699` 标为 open，邻近两个 solved 标签并非原题全解。此次检索未发现可以核实的全解。Erdős Problems 题页和论坛此次被 robots 限制，未把它们当作当天成功查阅的来源。
- **补录，不是当天新发表。** [techno-optimist / Erdős Frontier Atlas](https://github.com/techno-optimist/erdos-frontier-atlas/tree/362293db4abfcb2fae1de5ec56234acab7062928) 的 [12-14 三指标实验原记录](https://github.com/techno-optimist/erdos-frontier-atlas/blob/362293db4abfcb2fae1de5ec56234acab7062928/experiments/codex-699-cubic-20261214/README.md) 报告：若有三指标反例，需同时满足 $n>10^{22}$ 和 $2^{56}\mid n$。这比本页原记的 Plasma 口径 $10^{19}$、$v_2(n)>48$ 更强。已核对作者结论、版本与限定范围；不是本仓结果，未重跑作者的计算，也不是本仓 Lean 认证。
- 同一仓库[按指标列出的有限实验](https://github.com/techno-optimist/erdos-frontier-atlas/blob/362293db4abfcb2fae1de5ec56234acab7062928/experiments/claude-699-general-i-20260928/README.md)报告，在其终检范围内未见反例：$i=4,5$ 到 $10^{18}$、$i=6$ 到 $10^{17}$、$i=8$ 到 $10^{15}$（这里仅列与剩余清单重合的指标）。均为**有界**结果，不删去任何完整指标。
- [Plasma 的作者声明](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_10_19_plasma_ai)仍显示 12-05 更新；包括其待独立核验的外部依赖在内，若声明链成立，整指标剩余清单仍是 $3,4,5,6,8$。没有把更高的有限搜索上限合并成无界结论。
- 检索范围：原题与讨论、Google DeepMind 文件历史、GitHub 研究归档及两份原记录、Plasma 作者声明、arXiv 的近期问题编号与 binomial-coefficient 组合检索。查新非穷尽；上列外部证据按原作者署名、原版本和核验层级记录。


固定三进制独立旁线的文献界限（2027-01-01）：Spiegelhofer–Wallner 的 [The binary digits of n+t, v3](https://arxiv.org/abs/2005.07167v3) 研究一个二进制平移差；[Divisibility of binomial coefficients by powers of two, v1](https://arxiv.org/abs/1710.10884v1) 研究典型二进制固定行。与本仓固定正方向、任意移动截距的全参数块不同。上述只核过原文摘要和版本，不据此主张首创；固定方向联合数字和 CLT 的直接先例和差别见[方差说明](third-index-variance-spectrum.md)。本次复查仍未能直接读取原题网站。

## 2027-01-02：原题和作者一手材料增量查新

- [Google DeepMind，原题文件](https://github.com/google-deepmind/formal-conjectures/blob/8f887c20fab71e8d11e27b45393c615fafe8b678/FormalConjectures/ErdosProblems/699.lean)：原命题仍标 open。平方列条件是另一个已知结果；陈述文件不是完整证明。
- [Paul Lee 的 i=3 模块](https://github.com/Paulee314/erdos699-lean/blob/b45542b556275d0dbcd9275ca9b4b341d0f47337/Erdos699/I3.lean) 与 [Plasma 的三次指标公开综述及证明索引](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three) 已核原文，尤其是奇部约束、固定代数曲线的有限性和高位数字的界。Lee 的外部工程系不同工具链，未声称在本次重编。今日[固定颜色整行结果](third-index-two-fixed-colors.md)不缩小已知剩余指标集。
- [OpenAI 12 月 31 日变更记录](https://github.com/openai/math/blob/a2bbc6fd79ca59f967fa6599169d1e688ca75185/history.md#december-31-2026)包含流体与动力系统等新手稿；在该版公开目录未定位到直接证明本题的条目。这只是对作者材料的主题检索，不是对手稿的集体验证。[Anthropic 的形式化工作](https://www.anthropic.com/research/formalizing-fermats-last-theorem)是与 Kevin Buzzard 等已有工程相接的形式化案例；不能从另一道题的核验标准推出 #699 已有证明。原题站及原讨论页面本次不能直接读取；不把抓取失败当作“没有进展”。

- 本轮读到的[同一三次指标导览](https://erdosproblems.ai/wiki/research/erdos_699/remaining/index_three)还区分两条边缘：固定 `C` 下 `j≤Cn^(3/4)` 或 `n−2j≤Cn^(3/4)` 的只剩有限候选。其关于 `(n−2)/2` 的必要条件是至少三个不同奇素因子，不是必须为 7、11、13。我们的[二进制整窗子族](bulk-benford-windows.md)可取两端均为线性大小，不能由这两条边缘位置直接解释；不因此声称外部理论整体无法推出或本仓首创。
- 固定窗口的可迁移组合背景：Gorsky–Mazin [normalized semimodule / 有理 Catalan 对应](https://arxiv.org/abs/1105.1151)；Chen–Kaplan–Lawson–O'Neill–Singhal，[数值集的 atom monoid 与反计数](https://arxiv.org/abs/2211.17090v2)；Eggleston 的[数字频率与维数](https://doi.org/10.1093/qmath/os-20.1.31)。[实际 Pascal 复合结论](pascal-lag-semigroups.md)和[异常窗口测度](bulk-exception-significands.md)分列这些经典来源与本次推导，未确认相关特化命题的文献优先权。

- **重要补正。** Plasma 的[导子控制原文 §3](https://erdosproblems.ai/wiki/research/erdos_699/remaining/details/cubic_conductor)直接蕴含[奇部四次根外壳的有效有限性和对数节省](cubic-conductor-frontier.md)。这一点不能从概览中较弱的三次壳条件判断。已同步修正自己的整行子族与外部前沿的比较。


**同日新增的跨问题界限。** [Lagarias, JLMS 2009 / arXiv v4](https://arxiv.org/abs/math/0512006v4) 与 [Formal Conjectures 的 #406 原声明](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/ErdosProblems/406.lean)讨论二的幂在三进制是否仅有限次缺少数字 2。[Per Ullberg 的 2026-12-12 v3 研究草稿](https://aixiv.online/html/2612.01791v3)报告扩大有限验证范围，未在此复验其全量计算；第十节已有特定自由数字集的模分布 Fourier 块论证。本仓[新形式化的精确联系](pascal-mid-trace.md)是：行 \(4\cdot2^h\) 的三进制完整进位轨迹中存在单列类别，当且仅当 \(2^h\) 的三进表示没有 2。这说明贸然把“典型行的所有轨迹都混匀”改成“每行的所有轨迹都混匀”会蕴含另一个开放问题，不是宣称 #699 或 #406 已解。
