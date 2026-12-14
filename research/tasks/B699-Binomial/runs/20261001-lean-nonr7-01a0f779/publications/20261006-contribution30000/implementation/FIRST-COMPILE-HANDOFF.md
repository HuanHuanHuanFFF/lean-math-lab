# 第一次官方环境编译快照

状态：四份候选已做源码提取、表示压缩及固定官方 source-only 检查，等待 Linux 编译。此处没有新的 Lean 接受、独立数学核验或平台接收。

固定源码、SHA、原题 literal 型、完整 root 名、可追加的 `#check`/`#print axioms` 命令在 [FIRST-COMPILE-SNAPSHOT.json](FIRST-COMPILE-SNAPSHOT.json)。四叶被冻结，编译反馈前不再改动。原六消费者与旧签件仍由 publication 的 [SOURCE-ENTRIES.json](../SOURCE-ENTRIES.json) 和 [SCOPE-REVIEW.md](../SCOPE-REVIEW.md) 定位；原数学源码未改。

| 本执行者候选 | 范围 | 字节 | 源码状态 |
|---|---|---:|---|
| `SmallIndices.lean` | i=1、2；全部合法 Nat n/j | 1776 | 未编译；1个公开消费者 |
| `I11AboveFinalCandidate.lean` | i=11、2^15360≤n；全部合法 Nat j | 820955 | 未编译；1164个局部证明步骤，35个所选全局声明 |
| `I11BelowFinalCandidate.lean` | i=11、n<2^15360；全部合法 Nat j | 610007 | 未编译；567个局部证明步骤，34个所选全局声明 |
| `A151Packed.lean` | i=29或35≤i≤184；全部合法 Nat n/j | 444433 | 未编译；114个所选声明，proof-carrying总表 |

两件 i11 使用同一阈值，一边 `<`、一边 `≤` 的完整二分覆盖全部 n；最终声明都是同一实际 `Nat.Prime p`、p≥i、整除完整两 choose。拆分没有引入外部数学供应参数。总目标仍是 S={1,2,11,29}∪[35,30000]，其余 185..30000 来自另派 `range-tail/` 三件；本执行者这四件合计 1,877,171 B。

## 真正做过的检查

- i11 从1552模块、26,748,818 B的原 import 闭包出发做了声明级候选切片，再将30个CRT格表改为纯 `gcdA`/整数除法生成数据及原 checker，terminal覆盖改为1111个CoverBundle（4041个实际 witness occurrence）。旧1055个候选区间没有被删成子样本。
- 81个Bernstein叶的1550系数按原有理数精确共分母重编码，用一个通用 `bernsteinSum_cone` 替代重复 cone 构造。局部 `let`/`have` 重新保存原辅助证明与绑定，没有使用宏、旧项目对象、未验假设或额外数学来源。
- A151的37313个goods记录和3919个layers在 Python 中逐字段解码回原输入；其中37246个topPrime、67个largeDivisor。所有原layers确为 `upper=min(2*lower,n0)`，仅其M序列重新编码；每个新Checker仍须实际内核计算通过。
- 编码alphabet使用base37的数字/标点，排除字母、`-`、`/`、引号和反斜杠，避免官方不识别字符串的词法检查器把数据当注释/关键字。编码与声明缩名互相隔离。
- 新源码全部无项目/sibling import、UTF-8/LF/无BOM；独立自包含。冻结前补了A151消费者所需的 `Mathlib.Tactic.IntervalCases`。
- [固定官方source-only结果](analysis/frozen-four-policy.json)：四件1,877,171 B，error=0、review=6。C019为有限10,000,000 heartbeats；C020为原链显式 `Lean.Elab.Tactic.Omega`（只使用标准算术tactic）。`SmallIndices`无review。review仍需人审，并非通过整份 `contrib check`。

source-only 检查覆盖 C019/C020/C021 和字节/文本格式；没有身份、奖励地址、签名、target元数据、parents/lineage检查。源码大小、声明数或Python roundtrip不构成数学接受。词法切片和局部证明转写可能遗漏隐式依赖、字段方法或tactic上下文，必须由新编译反馈修正；不把候选标成已通过。

## 编译与公理检查入口

采用环境执行者实际重建的官方 production commit `6a786f997e18e8f095762a2830d191b7e25e505e`（基础提交+审核补丁），Lean4.33.1和九依赖pin；环境文件在 [environment/](../environment/)。四叶独立从允许库编译，不导入旧项目olean，也不导入兄弟贡献。

第一轮执行应对每件检查冻结SHA；按manifest的literal类型作新编译；把 `#print axioms` 输出拒绝式核对为仅 `{propext, Classical.choice, Quot.sound}` 的子集。实际命令、固定源码与追加审计copy的哈希、elapsed/peak/log分别记录。默认每件900s/16GiB的成本仍未测；不能以本机较小quota失败代替平台失败。

本机launch前真实预检：物理可用544,370,688 B，无lean/lake进程；D余27,415,273,472 B。它低于环境任务此前实测baseline810.5 MB峰值。因此本执行者未启动重编，没有杀其他app/进程，按Leader选择的Linux CI执行路径继续。

## 选取提交清单

保留四件冻结候选、六个生成/映射脚本、本说明与snapshot，以及 `analysis/frozen-four-policy.json`、`analysis/a151-compression.json`、`analysis/i11-{above,below}-local-proof.json`、`analysis/i11-growth-packing.json`。声明/原字节库存 `analysis/{a151,i11}-slice.json` 是较大可重建静态库存，可由Leader按必要性选取，不需提交所有中间稿。全部pickle/工具缓存位于忽略的 `.tools/`，不是交付或证明依据。

不选取超限或C021失败的 `I11CRTCompact.lean`、`I11Above.lean`、`I11Below.lean`、`I11AbovePacked.lean`、非packed A151与三段备选，避免它们进入对外贡献目录。生成器保留再构建这些试验的能力。

执行者不commit/切分支/推送，由Leader统一选取固定快照。独立核验者尚未签署新源码；收到第一轮实际编译反馈后继续修复完整目标范围。
