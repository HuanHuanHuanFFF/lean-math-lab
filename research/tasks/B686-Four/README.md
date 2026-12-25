# B686：连续整数乘积之比为 4

[从这里找可复用结论、证据等级与未解范围](../../../results/by-problem.md#b686)；下文保留原题与历史记录。

令 `P_k(t)=∏ i∈{1,…,k},(t+i)`。判断是否存在自然数 `k,n,m`，满足 `k≥2`、`n≥0`、`m≥n+k`、`P_k(m)=4P_k(n)`。两段长度相同且互不重叠。一个合法三元组可证明存在；否定方向需要覆盖所有合法参数。

[来源题面](https://conjectures.io/problems/erdos686-erdos-686-variants-four)。当前各批均没有完整解答；证据与剩余范围分别以各批记录为准。

## 独立研究批次

| 批次 | 主题 | 接续 |
|---|---|---|
| [20260910-two-prime-finiteness-bc8d653b](runs/20260910-two-prime-finiteness-bc8d653b/README.md) | 两素数子族总体有限性；**未Lean化，非全题有限化** | [接收前沿](runs/20260910-two-prime-finiteness-bc8d653b/frontier.md) · [原报告](runs/20260910-two-prime-finiteness-bc8d653b/delivery/REPORT.md) |
| [20260908-formalization-92c221](runs/20260908-formalization-92c221/README.md) | 既有成果的完整形式化证明链 | [前沿](runs/20260908-formalization-92c221/frontier.md) |
| [20260908-lcm-distance-7cab35e](runs/20260908-lcm-distance-7cab35e/README.md) | 连续乘积的统一距离界 | [前沿](runs/20260908-lcm-distance-7cab35e/frontier.md) |
| [20260908-reflected-sum-9bad0b9](runs/20260908-reflected-sum-9bad0b9/README.md) | 反射和与素数幂结构 | [前沿](runs/20260908-reflected-sum-9bad0b9/frontier.md) |

同题研究放在本目录。新独立推进放入 `runs/日期-主题-短标识/`；换模型、会话或并发数量不改变既有批次身份。详见[目录规则](../../../docs/STRUCTURE.md)。各批独立维护进度和报告，本页仅作题面与导航。

## 历史材料

较早轮次保留原目录和导入。详细历史题目记录也随各批迁移到 `history/problem-entry.md`。

- [round8/continuation/report.md](round8/continuation/report.md)
- [round8/report.md](round8/report.md)
- [round7/report.md](round7/report.md)
- [round6/report.md](round6/report.md)
- [round5/report.md](round5/report.md)
- [round4/report.md](round4/report.md)
- [experiments/round3-final-report.md](experiments/round3-final-report.md)
- [exploration.md](exploration.md)

