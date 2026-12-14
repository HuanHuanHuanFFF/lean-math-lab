# 独立局部路线审查

核验任务 reduction_verifier，gpt-6.1-sol / xhigh，独立读取最新 v4 与 FNS 原文，未独立运行 Lean，未重证文献中的局部椭圆曲线定理。

接受的纸面命题为，对 p≡5 (mod 24) 的素数 p≥11 和 E=864a1、864b1、864c1，每个有限地方分别有来自局部 primitive 方程解、并允许局部二次扭曲 d_ℓ F 的反辛非尖点。各地方的解和扭曲可以不同。单个地方的空性筛无法消去这些分支。共同全局扭曲、全局粘合、正整数解及跨指数有限性仍未证明。

核对要点如下。

- Freitas–Mocanu v4 Proposition 5.6 的构造确实适用于 ℓ=p。由 p≡1 mod4 构造 Q_ℓ 上素数次同源 η:E→E₀，其次数 q 在模 p 下非平方，因此 q≠p，扭点限制反辛。未要求 ordinary。E₀ 保持好约化，没有从模表示同构逆推 Q 同源。
- ℓ>3 时取短模型 E₀，α=B²/4+A³/27=−Δ/1728 是局部单位。取 s=5,t=(5p−1)/12，精确缩放使第三底数为单位，并产生与 E₀ 同构的 Frey 曲线。该同构保 Weil 配对，与 η[p] 复合仍反辛。
- ℓ=2,3 须引用 FNS §5、Lemmas 5.2–5.3 后文与 Corollary 5.5；这两个地方同时存在性的依据已核对。v1 Theorem 3.1 中的 “or” 不单独承担此义务。
- v1 的 α 负号及任意 lifts 的表述不能逐字用于精确方程。主稿的加号和精确缩放修复了具体义务。文献中的其余结论保留各自状态。

核验者另对 p=29,53,101 与 138 个好模型模 p³ 检查方程、单位性和缩放系数，全部通过，作为公式的辅助检查。

审阅时 independent-route.md 的 SHA256 为 B416D0DE173B29C7E63636393A3F3BAF0A0938FD9133F0532B201063290E59B8。研究者已按上述界限修订，修订冻结点为 D1DBEDCD8AAB1EC22E43754F3D82BC8A3E6BBF98283C06F85CD7C13F1766E8D2。后追加的 p=7 判别由独立精确计算另行记录。

[Freitas–Mocanu v4](https://arxiv.org/html/2509.04294v4) · [FNS 原文 §5](https://www.mathe2.uni-bayreuth.de/stoll/papers/genfermat-final.pdf) · [2025 应用论文 §3](https://arxiv.org/html/2512.10781v1)

最终追加审查对 §7 的32个否定证书另用有限域全部点对枚举独立复算，全部成立。四个指定解的第三底数为2、17、65、113，前两项和末项用辅助素数5，第三项用11；各自均为共同好素数且不同于7。不同的模7迹足以否定对应全局扭点表示同构。核验范围限定这四点与八种指定扭曲，PSS 分支归属亦对照原文接受。

最终 independent-route.md 哈希为 5C43F107F62C46ADBE50943A9022A3C4EB26BDD0957EB79F7AB09DC26ECE75D9，p7_branch_probe.json 为 6B670BF59DBC52980421BDFE824547488CBE1182DD7957AAF7626D38D5AADA03。[PSS §7.5、Table 3、§12.3.7](https://math.mit.edu/~poonen/papers/pss.pdf)
