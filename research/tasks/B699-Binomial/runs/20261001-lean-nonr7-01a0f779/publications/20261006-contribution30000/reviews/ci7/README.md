# CI7 决定性原字节

固定 run `37488807936` / source `ef2a9a163cb461a6502b798326458ea54dc17d82`。`RETAINED-EVIDENCE.json` 记录79份普通文件、210,754字节及逐文件SHA；原日志、退出码、失败/成功对象绑定、实际适配脚本和diff、10个自有容器生命周期、逐叶资源预检均原字节保留。没有保留ZIP，也没有将二进制对象复制进Git。

独立核对全部stage log SHA、10份实际proof adapter SHA、七份source与固定Git字节、唯一owned UUID及清理后无剩余；六个失败raw没有产生可保留对象。Small的raw/literal对象仍在外部intake，SHA与CI6相同；五项实际检查均0，拒绝式公理脚本另独立重跑通过，范围仅`{1,2}`，签件见上层`SMALL12-CI7-REPLAY-ACCEPTED.json`。

A151、Above、Below各触及900秒及15秒强制结束，raw exit137、没有完整JSON Lean错误；不能据此认为源码类型已通过。两Middle实际raw exit1，含缺失`PrimeChain.near_top`、未拆`hb`合取的`subst`错误及kernel managed-memory错误；Middle323另有1M heartbeat超限与下游`hr4`恢复错误。High exit137、末尾JSON截断；没有OOMKilled/最终峰值/事件证据，原因仍未知。六叶没有运行独立literal、正常kernel replay或owner Std3。FullCoverage明确跳过，完整S未接受；见上层`CI7-SIX-LEAVES-NOT-ACCEPTED.json`。

下一步是受保护的有限诊断及实际工作量调整，随后逐个冻结新源并完整复验；不重复未改变的整叶，也不凭137增加cap。诊断的True/有限checker子集不构成原题覆盖。
