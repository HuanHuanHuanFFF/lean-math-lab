# 题面对照与采用的结果

核对日期为 2026-11-22。奖方的 JSP-000031 询问互素正整数幂值的不同三元组是否有限。formal-conjectures 的三个定义精确区分六坐标见证和最终计数对象。本批依据的固定文件 SHA256 为 `8F64DCBCE7E19BBD289E07BC5A914415BCA3D485FE1492CCF9B0CA32E9AFD071`。[奖方目录](https://github.com/TheJustinSunPrize/awards/blob/b1bfe454d37db2838ef76756830aeb23c40de95e/problems/catalog-0001-0100.md#jsp-000031--fermatcatalan-conjecture) · [正式题面第 37–60 行](https://github.com/google-deepmind/formal-conjectures/blob/6fbb54f24ccc2e64dcfaffc28c58950e377110d2/FormalConjectures/Wikipedia/FermatCatalanConjecture.lean#L37-L60)

| 原题约定 | 本地对应 |
|---|---|
| 所有六个坐标都是正自然数 | `solutions` 要求每个索引处严格正；前三位是底数，后三位是指数。|
| 底数两两互素 | 保留索引集合上的 `Pairwise`。原始和 A+B=C 中，A、B 互素等价于 A、B、C 两两互素，也等价于三者没有共同大于 1 的因子。幂保持互素。|
| 实数倒数和严格小于 1 | 原题保留 `Finset.Icc 3 5` 上的求和；显式枚举这三个索引后恰为 `reciprocalSum`。参数化定理则允许任意共同上界 s 和非严格 ≤。|
| 计数幂值，不限指数见证数量 | `powerValues` 及原题均取集合像。取任意 p≥7，1^p+2^3=3^2 都给 (1,8,9)。若改数六元组便会得到无穷多项。|
| 原题 Lean 命题 | `SourceCheck.lean` 采用固定源的三个定义，局部导入改为本批模块；通过定义相等直接使用本地定理。上游开放定理及带占位的证明均未导入。|

**已知数学。** Henri Darmon 与 Andrew Granville 在 1995 年论文 §5.2（印本 pp.532–533）给出整数情形的 abc 条件论证，并指向 R. Tijdeman（1989，文献 [40]）。论文实际取 ε=1/83，利用的根基估计和 41/42 间隙正是这次的路线。Michel Waldschmidt 的 Pune 讲义也给出此提示。讲义将解简写成六元组，底数 1 时须按固定原题取幂值像。未作首次发现或首次形式化的认定。[Darmon–Granville 原文](https://www.math.mcgill.ca/darmon/pub/Articles/Research/12.Granville/pub12.pdf) · [Waldschmidt 讲义](https://webusers.imj-prg.fr/~michel.waldschmidt/articles/pdf/PuneIECM2026abc.pdf)

**弱界的文献状态。** C. Soulé 在 arXiv:2611.05217v1（2026-11-03）的定理 B 声明，对每个 ε>0 存在正实常数 A(ε)，使正整数原始和满足 C ≤ A(ε)·N^(24+ε)，N 是 ABC 的所有不同素因子之积。本批仅以这条陈述为显式参数，取 ε=1/6。预印本上游证明未经本批独立核验，也没有在文库中添加为公理。[Soulé，定理 B](https://arxiv.org/html/2611.05217v1)

**Lean 查重与复用。** 检索本仓 `Math/`、`Tests/`、`Examples/`、`research/` 和固定 mathlib 的 Lean 文件（关键词 Fermat–Catalan / fermat_catalan），并检索公开 Lean 对应。找到 formal-conjectures 的原题与固定指数变体，以及 mathlib 的多项式 Fermat–Catalan 定理。此范围未找到可直接导入的整数统一条件推论。固定指数的 Darmon–Granville 有限性不提供可变指数的统一高度界。复用 mathlib 的 `radical_mul_dvd`、`radical_pow`、`radical_dvd_self`、`Real.le_rpow_inv_iff_of_pos`、`Real.rpow_add`、`Real.rpow_mul`、`Set.finite_Icc`；对自然数的根基，`Nat.radical_eq_prod_primeFactors` 给出与文献 N 的对应。[固定 mathlib 根基实现](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/RingTheory/Radical/NatInt.lean) · [多项式情形](https://github.com/leanprover-community/mathlib4/blob/0df444a360eaa60ab8c11dca51a86af692955474/Mathlib/NumberTheory/FLT/Polynomial.lean)
