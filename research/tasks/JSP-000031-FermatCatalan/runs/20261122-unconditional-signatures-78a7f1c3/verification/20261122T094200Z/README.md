# 本轮验证范围

执行入口为本批 verify.ps1。它使用全新的临时模块输出目录，固定 Lean 4.33.1、mathlib 0df444a360eaa60ab8c11dca51a86af692955474。依赖缓存沿用已有固定版本，仅新增 NormNum.Prime 模块的定向缓存；本批与复用的三个前轮模块均从源码编译。

本批五个 lean/ 文件加独立 WeightedFrey，共六个新源码文件。检查源策略，并对 13 条归约/有限性关键声明与 4 条加权构造声明使用精确传递公理守卫。前轮 RadicalHeight、PowerValues、Consumers 只是本轮导入的固定定义与已验辅助模块。

```powershell
pwsh -File research/tasks/JSP-000031-FermatCatalan/runs/20261122-unconditional-signatures-78a7f1c3/verify.ps1
```

实际输出与逐源码 SHA256 见 [lean.log](lean.log)。纸面引用的 Darmon–Granville、模性、局部椭圆曲线定理与 p=7 文献分支未在本脚本中重证。源策略和公理清单通过也不消除定理的显式 FixedSignatureFiniteness 参数。

本次完整命令实际退出 0，9 个模块编译成功，未出现编译警告或错误。日志 SHA256 为 B90D508EB85856A82062BFD88BFC39292BEFE46237FCE9812268DCC8678DD8DF。具名核验者已经核对最终源码、日志及声明范围。

最初脚本把单个 WeightedFrey 文件传给只接受目录的源策略工具，工具在编译前退出；失败保留在 ../20261122T094100Z/lean.log。已改成传其所属目录。此前有限分类尝试直接 decide 受 minFac 定义展开限制，已加载固定 NormNum.Prime 并用可审计的 norm_num 证明有限分支。两者均是工具使用问题。

原有 Math/、Tests/、Examples/ 与工具链 pins 在本轮无源码修改，沿用前轮已通过的标准验证。新 research 文件不在标准脚本枚举范围内，故本轮的实际验收以本入口为准。
