# 独立归约审查

核验任务 reduction_verifier，复杂既定目标，gpt-6.1-sol / xhigh。原始输入为固定原题、指数归约稿与源码，允许底数 1；只读核验，未参与证明实现，未独立运行 Lean。

接受范围为以下纸面结论和它们与固定原题的对应。

- 把 >6P 的指数除去一个 ≤P 的素因子后，新指数 >6，双曲性保持且指数和下降。所得三坐标 ≤6P，幂值、正性和两两互素均保持。
- 在整除最小签名中，每个素因子 ℓ|n 都给 n≤6ℓ，因此合数坐标只有 4、6、8、9、10、12、15、25。含合数的签名除 (2,4,ℓ) 的排列外，全部落在 [2,25]^3。
- 固定签名的 Darmon–Granville 定理可在有限盒中作有限并集，得有界指数素支持的幂值有限。这是采用已发表深层定理的无条件纸面推论。Lean 的 FixedSignatureFiniteness 仍是参数，标准公理审计不会消除此参数。
- 令 S_P 为存在光滑指数表示的幂值集合，则无限全体减去 S_P 仍无限。递归选择互异值后，每一个合法表示都含大素因子。审核建议补出这一选取过程，已经写入主论证。

核验者另用所有真因子检查最小性，枚举 [2,160]^3 得到 9152 个最小排序签名，合数有限例外恰为 18 项。另对 12294 个素支持在 {2,3,5} 中的双曲签名检验降到坐标≤30 的存在性。无反例。有限检查辅助论证，超出范围的结论由证明承担。

审查时固定字节如下。后续源码与新编译证据见专项日志。

| 文件 | SHA256 |
|---|---|
| notes/divisor-reduction.md，补入递归选取前 | 0376AC5EB8EBD097239229EA66EDD0F18B91822B764FB739B21C76D1D8414349 |
| lean/SignatureReduction.lean，添加首坐标至少 2 引理前 | D77CC8DFFFB3554FEFCD3E64BD5C6AF2168348D3E738836D31A659A872710C67 |
| lean/BoundedPrimeSupport.lean | 3E3C64D2BA6DAF86D923C2591F5B0E8BD332103A32E6032C965E67A8C735D51F |

原文复核到 Darmon–Granville Theorem 2（印本 p.515），其中固定 p,q,r；允许本题的正整数及底数 1 子集。未接受无条件全题、跨所有签名的统一高度界或新颖性。[Darmon–Granville 原文](https://www.math.mcgill.ca/darmon/pub/Articles/Research/12.Granville/pub12.pdf)

## 最终源码与成功日志回执

2026-11-22 最终只读复核接受 original_target_reduction 为完整有序幂值集合等式，未交换坐标，保留底数 1；分类表的更强全局分类仍是纸面范围。核验者已看到最终日志的 9 个 PASS，以及 13+4 个选定声明的精确公理守卫；没有独立重跑 Lean。

| 最终源码或记录 | SHA256 |
|---|---|
| MinimalSignatures.lean | 30D95FE8513829355A4E5B4BCF7C3AB1E15ECB89F28577F5EDF88C97561A6863 |
| ReducedTarget.lean | 660B9D8F746D30C4E6E8D24016AF46D491E94822CC51BAE13BC6B8639810B6CA |
| BoundedPrimeSupport.lean | 3E3C64D2BA6DAF86D923C2591F5B0E8BD332103A32E6032C965E67A8C735D51F |
| Audit.lean | 2AA64E17030EC5C1A46189D94998DBE4ECA7FE15B9E28EBECCF05A5E69586C48 |
| WeightedFrey.lean | 65D073C2BD484D76401A12B91094B5A26FA9607233DE89F21F5D5853445FA44E |
| verification/20261122T094200Z/lean.log | B90D508EB85856A82062BFD88BFC39292BEFE46237FCE9812268DCC8678DD8DF |
