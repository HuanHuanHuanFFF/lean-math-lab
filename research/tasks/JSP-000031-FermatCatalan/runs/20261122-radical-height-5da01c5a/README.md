# 统一根基界下的幂值有限性

2026-11-22 08:30（上海）启动，未指定总时长。本批 Lean 执行者负责题目入口、此 run 及研究索引的一行。本地基线 b5226798881c04a944bf2f47d6134a80f1ba53d4，mathlib 0df444a360eaa60ab8c11dca51a86af692955474，Lean v4.33.1。在现有共享分支中工作。

**预期变化。** 给定统一的根基界，把所有满足 κs < 1 的指数族同时归入有限的幂值盒。若 κ < 42/41 则覆盖原题；取 κ = 145/6 则覆盖三个指数均至少 73 的子族。上游根基界始终是外部数学假设。底数可为 1，六元组中的指数仍可无界。

**路线与检查点。** 先从根基乘法整除和正次幂根基不变性证明 rad(a^p b^q c^r) ≤ abc。随后逐个开实数次根，将 abc 统一控制在 C^s 以下，从 C ≤ K C^(κs) 解出只依赖 K、κ、s 的高度界。在原题的有限集合像上编译两个消费者，检查三分数间隙、底数 1 和传递公理。

启动时未发现其他 lean/lake 进程，D 盘可用约 29.3 GB，Windows 报告可用物理内存约 3.87 GB、可见 16 个逻辑处理器；无可见 cgroup 限额。既有 mathlib 为源码，当前项目工具链目录和 mathlib 输出缓存为空。先恢复固定工具链和所需导入，串行编译。

**08:39 检查点。** 根基整除引理已先独立编译。连接高度界时，Lean 的类型诊断发现只把根基表达式整体标作实数会把运算实例也推成实数。现显式写成先在 ℕ 取根基，再转为 ℝ；已重编根基模块、统一高度与有限性模块、两个实例。整个指数族现在共享一个高度盒。下一项检查是直接使用固定原题的三个定义、见证底数 1 与审计最终依赖。

## 复现与源码

在仓库根目录执行以下命令。本批脚本使用单独的临时编译目录，顺序编译五个文件；旧的本批模块不会作为输入。

```powershell
pwsh -File research/tasks/JSP-000031-FermatCatalan/runs/20261122-radical-height-5da01c5a/verify.ps1
```

若从没有 mathlib 缓存的相同版本开始，先运行下列定向下载。固定依赖由仓库的 lean-toolchain 与 lake-manifest.json 提供。

```powershell
pwsh -File scripts/lake.ps1 exe cache get Mathlib.RingTheory.Radical.NatInt Mathlib.Analysis.SpecialFunctions.Pow.Real Mathlib.Order.Interval.Finset.Fin Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.FinCases
```

| 文件 | 可复用内容 |
|---|---|
| [RadicalHeight](lean/RadicalHeight.lean) | 统一根基界的准确签名；将幂值乘积的根基压到三个底数的乘积。 |
| [PowerValues](lean/PowerValues.lean) | 对所有满足 E 的解，用 C=c^r、rad(ABC)≤abc≤C^s 得到 C≤K^(1/(1−κs))。A,B≤C，故整族幂值落入同一个有限自然数盒。 |
| [Consumers](lean/Consumers.lean) | 将指数排序后，倒数和 <1 的三元组逐项大于等于 (2,3,7)、(2,4,5)、(3,3,4) 三者之一。由此得到最优共同上界 41/42。另用 (73,73,73) 给出 3/73。 |
| [SourceCheck](lean/SourceCheck.lean) | 原题三个定义、定义相等检查、两种根基界的调用示例、实现等号的 (2,3,7) 和底数 1 的实际无限见证。 |
| [Audit](lean/Audit.lean) | 核对八条关键定理的传递公理，输出两个最终消费者的公理清单。 |

详见[原始文献及查重](sources.md)、[独立语义核验](reviews/source-review.md)和[专项复编日志](verification/20261122T004100Z/focused.log)。

**08:44 验收检查点。** 专项验证脚本退出 0。五个文件的源码检查通过；三个原题定义已与固定源按行比对，两种最终消费者均编译通过。八条关键声明的传递公理均严格匹配 `propext`、`Classical.choice`、`Quot.sound`。此前对底数 1 测试直接使用决定过程会受自由指数 p 影响，已改用固定底数的互素证明和显式展开三项和，测试成功覆盖任意 p≥7。证据为 Lean 内核检查与独立 AI 语义核验；未单独运行另一实现的内核。验证用固定外部依赖缓存，本批五个文件全部从源码重编。下一步见[跨轮总览](../../OVERVIEW.md)。

**08:49 收尾。** 本次本地工作约 19 分钟。随后运行的 `pwsh -File scripts/verify.ps1` 亦退出 0，库构建和 Math、Tests、Examples 中全部 11 份文件通过。专项结果与仓库标准结果分别保留。五个最终源码哈希与专项日志全部相符。独立核验收据已复核最终源码、签名、成功日志及公理守卫。仅在当前工作区交付。[仓库标准验证日志](verification/20261122T004100Z/repository.log)
