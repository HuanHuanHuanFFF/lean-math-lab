# 多块二项式比较的交叉阈值 / Binomial block-comparison thresholds

2026-12-31，HuanF 与 GPT-6.1 Sol Ultra。此批次接续已验证的 [Price 短域计数组件](../20261231-literature/short-domain-counting.md)，只研究组合计数不等式与其极限，不含素因子方法、见证构造或整数分解算法；不是 Erdős #699 的解答。

**研究价值：** 明确计数比较能扩大多少，以及为何不能单凭同一不等式把短域比例扩到任意更大的常数。本次一般化与渐近推导是本仓独立推导，尚未确证文献优先权；基础工具 Vandermonde、Pascal 单调性与 Stirling 公式是经典结果，不主张原创。

**后续显式余量：** [交换带计数证书](exchange-band.md) 从此前 Vandermonde 严格比较中提取 √j 量级的定量余量，给出越过旧短域 O(log j) 列的精确整数充分条件，领先系数与真实渐近阈值匹配。交换带有限整数证书现已完整 Lean 认证；最佳带宽与渐近推导仍是纸证，精确计算独立重放。

**多块结构：** [q−1 维交换盒](multiblock-box.md) 给出一般 q 块的有限定量下界，揭示对数阈值位移来自零和交换格的维数；此推广有纸证与独立精确验证，未声称一般 q 的 Lean 认证。

**锐化与反例：** [零和位移的锐二次亏损界](sharp-zero-sum-deficit.md) 用单位搬运路径给出最优的二次系数，统一并改进一般 q 块的盒下界；同时给出一个根处取等但全球指数加强失败的明确反例。完整有限 q 维路径、全局锐界、取等分类和反例均已 Lean 认证；其卷积求和及渐近仍为纸证。

## 1. 有限参数的多块定理

令整数 q≥2、1≤i<j、n≥qj。如果 qj≤(q+1)i，则

\[
\binom ji^q<\binom ni.
\]

q=2 即此前已有的 Price 计数组件。证明：设 k=j−i。分别从 q 个互不相交的 j 元块各取 k 元，是到 qj 元全集中 qk 元子集的注入。因 0<k<j，在两个块之间交换一个元素会产生不在注入像内的子集，故
\[
\binom jk^q<\binom{qj}{qk}.
\]
条件 qk≤i≤qj/2 给出 Pascal 半行比较，再增大上标到 n。

[BlockThreshold.lean](BlockThreshold.lean) 从 Vandermonde 源定义独立验证这一推广，包括不同大小两块的一元素交换、不严格/严格 q 块比较与退化端点。没有引入此前数论研究模块。

## 2. 平方比较的一步有限扩展（Lean 已验证）

若 2≤i<j≤n/2 且 2j≤3i+1，仍有
\[
\binom ji^2<\binom ni.
\]

只有边界 2j=3i+1 不属于原短域。此时 i=2k−1、j=3k−1、k≥2。置 A=\(\binom jk\)、B=\(\binom j{k-1}\)、C=\(\binom j{k+1}\)。三个 Vandermonde 项给出
\[
\binom{2j}{2k}\ge A^2+2BC.
\]
邻项递推给出 A=2B、(k+1)C=(2k−1)A，因而
\[
(k+1)(A^2+2BC)=3kA^2.
\]
又令 E=\(\binom{2j}{2k-1}\)。由 \(2k\binom{2j}{2k}=(4k-1)E\) 得
\[
(k+1)(4k-1)E\ge6k^2A^2.
\]
而 \(6k^2-(k+1)(4k-1)=(2k-1)(k-1)>0\)，所以 E>A²。增加上标完成证明。

[BoundaryExtension.lean](BoundaryExtension.lean) 完整验证三项 Vandermonde 下界、边界族、一般 +1 扩展及以下两个语义反例。

i≥2 不能删：(i,j,n)=(1,2,4) 为等号。将 +1 无条件改成 +2 也不成立：例如 (i,j,n)=(2,4,8)，36>28。有限扩展不是原数论命题的新子域证明。

## 3. 精确单次交叉与渐近位置（纸面证明）

固定 q≥2、j≥2，定义
\[
R_i=\frac{\binom{qj}{i}}{\binom ji^q}\quad(0\le i\le j),\qquad
T_q(j)=\min\{i:R_i>1\}.
\]

相邻比率为
\[
\frac{R_{i+1}}{R_i}=\frac{(qj-i)(i+1)^{q-1}}{(j-i)^q}
=\left(1+\frac{(q-1)j}{j-i}\right)
 \left(\frac{i+1}{j-i}\right)^{q-1}.
\]
两因子随 i 严格递增，故 R 严格对数凸。R₀=1，R₁=q/j^{q−1}≤1（仅 q=j=2 等号），而 Rⱼ>1；因此序列先降后升，严格成功列恰为一个末区间 {T,…,j}。这是精确的有限性质，不靠浮点比较。

设 H(x)=−x log x−(1−x)log(1−x)，自然对数。Stirling 公式在离端点有固定距离的区间上一致给出（x=i/j）
\[
\log R_i=jF_q(x)+\frac{q-1}{2}\log j+\log A_q(x)+O(j^{-1}),
\]
\[
F_q(x)=q\bigl(H(x/q)-H(x)\bigr),\quad
A_q(x)=(2\pi)^{(q-1)/2}
 \frac{[x(1-x)]^{q/2}}{\sqrt{x(1-x/q)}}.
\]
H 在 (0,1/2) 上严格增、关于 1/2 对称，故 F 在 x₀=q/(q+1) 左右分别负、正，且
\[
F_q(x_0)=0,\quad F'_q(x_0)=(q+1)\log q,\quad
A_q(x_0)=\frac{(2\pi)^{(q-1)/2}q^{q/2-1}}{(q+1)^{q-1}}.
\]

令 λ=(q+1)log q、
\[
t_q(j)=\frac{qj}{q+1}-\frac{q-1}{2(q+1)\log q}\log j
       -\frac{\log A_q(x_0)}{(q+1)\log q}.
\]
对固定 q，所有满足 |i−t_q(j)|≤C 的整数列一致有
\[
\log R_i=\lambda\bigl(i-t_q(j)\bigr)+O((\log j)^2/j).
\]
这由上述一致展开在 x₀ 作一阶 Taylor 得到；二阶项 j(x−x₀)² 是 O((log j)²/j)。取足够大的固定 C，区间两端符号相反，再用单次交叉，得
\[
T_q(j)=\frac{qj}{q+1}
 -\frac{q-1}{2(q+1)\log q}\log j+O(1).
\]

**取整注意：** 不可丢掉 O(1) 后直接用 ceil 作精确公式；T−1 和 T 两个整数上的符号决定取整，近整数边界时误差不可忽略。本批次的脚本只用整数计算精确阈值，渐近式仅用作解释。

因此 q=2 时临界比例确实为 2/3；任何固定更小的比例 r<2/3，i=⌊rj⌋ 最终都会使 \(\binom ji^2>\binom{2j}i\)。它否定了单靠这一个计数比较作**常数比例**扩张的希望，但没有否定别的证明方法、有限修正或原题。

## 4. 大行号与固定列的另一种计数判据

对于整数 2≤i≤j≤n，有如下**严格加权比较**：
\[
n^i\binom ji^2\,i! < j^{2i}\binom ni.
\]
因此一个纯整数充分条件为
\[
j^{2i}\le i!n^i\quad\Longrightarrow\quad\binom ji^2<\binom ni.
\]

证明：对 0≤r<i，把 r 从 j 和 n 中同时减去。由 n≥j，
\[
n(j-r)\le j(n-r),\qquad j-r\le j,
\]
于是 \(n(j-r)^2\le j^2(n-r)\)。r=1 时后一比较严格，且所有因子均正。逐项相乘并使用下降阶乘恒等式即得结果。

[FactorialCriterion.lean](FactorialCriterion.lean) 验证每个线性因子的比较、严格乘积、下降阶乘与最终精确充分条件。这里的 factorial 是组合计数中的阶乘，不涉及任何素因子算法。

### 中心化改进（有限判据 Lean 已验证）

未中心化的判据有一个可消除的 O(j) 松弛。令 s=(i−1)/2，J=j−s、N=n−s，皆为正实数。函数
\[
f(x)=2\log(j-x)-\log(n-x)\quad(0\le x\le i-1)
\]
满足 \(f''(x)=-2/(j-x)^2+1/(n-x)^2<0\)。严格 Jensen 不等式（i≥2，有至少两个不同采样点）给出
\[
\frac{\binom ji^2}{\binom ni}
 =\frac1{i!}\prod_{r=0}^{i-1}\frac{(j-r)^2}{n-r}
 <\frac1{i!}\left(\frac{J^2}{N}\right)^i.
\]
故以下**中心化整数判据**也充分：
\[
(2j-i+1)^{2i}\le i!\,[2(2n-i+1)]^i.
\]

这个判据的常数尺度已是固定 i 时的正确尺度。令 a=(i!)^(1/i)。固定 i≥2，令最小严格成功行号为
\[
N_i(j)=\min\{n\ge j:\binom ni>\binom ji^2\}.
\]
由下降阶乘或 Stirling 的固定长度乘积展开，
\[
N_i(j)=\frac{j^2}{a}-\frac{(i-1)j}{a}+O_i(1).
\]
其推导只需 \(\log\binom ji=i\log j-\log i!-i(i-1)/(2j)+O_i(j^{-2})\)。中心化判据的连续行阈值恰为
\[
s+\frac{(j-s)^2}{a}
=\frac{j^2}{a}-\frac{(i-1)j}{a}+O_i(1),
\]
所以其相对精度比未中心化判据显著更好，而不会改变原组合比较的目标。它与第3节固定 n/j 的熵窗口是**两个不同的极限尺度**，不可混用。

更精确地，令 ρ_i(j)≥j 是实变量下降阶乘多项式取等的唯一根，则
\[
\rho_i(j)=\frac{j^2-(i-1)j}{a}+\frac{i-1}{2}
 +\frac{(i-1)(i-2)}{6a}+O_i(j^{-1}),\qquad
N_i(j)=\lfloor\rho_i(j)\rfloor+1.
\]

证明取固定长度乘积的展开到 j⁻² 项：
\[
\log\binom ji=i\log j-\log i!-
 \frac{i(i-1)}{2j}-\frac{i(i-1)(2i-1)}{12j^2}+O_i(j^{-3}).
\]
把 \(n=(j^2-(i-1)j+b)/a\) 代入 \(\log\binom ni-2\log\binom ji\)，j⁻² 系数为
\[
 ib-\frac{i(i-1)^2}{2}-\frac{ai(i-1)}2
       +\frac{i(i-1)(2i-1)}6.
\]
令其为零即得到 b。剩余对数误差 O_i(j⁻³)，而比较式关于 n 的导数为 Θ_i(j⁻²)，故根的误差 O_i(j⁻¹)。中心化充分条件的连续阈值与此根之间的极限差恰为
\[
\frac{i^2-1}{12a}.
\]
这精确说明中心化为何已做到固定列下的 O_i(1) 精度。`counting-results.json` 的固定列例子与最大整数松弛（i=2…12、j=i…500）全部使用整数比较，浮点数仅展示渐近位置，不参与判定。

此外，f''≤−1/j² 使严格 Jensen 具有显式余量：
\[
\frac{\binom ji^2}{\binom ni}
 \le \frac1{i!}\left(\frac{J^2}{N}\right)^i
 \exp\left[-\frac{i(i^2-1)}{24j^2}\right].
\]
这是把 \(g(x)=f(x)+x^2/(2j^2)\) 的凹性用于等权样本，及 \(\sum_{r=0}^{i-1}(r-s)^2=i(i^2-1)/12\) 的直接结果。它是实数计数上界，不作为浮点程序的无误差认证。

中心化有限整数判据已由 [CenteredCriterion.lean](CenteredCriterion.lean) 完整验证。形式化不依赖实分析：反射配对 r↔i−1−r 后逐对应用 [MidpointPair.lean](MidpointPair.lean) 的精确多项式恒等式，乘积重排再消去平方。

具体地，a,b>0、d≥0 时，
\[
(a+b)^4(a+d)(b+d)-4(a+b+2d)^2a^2b^2
=(a-b)^2\{(a+b)^2ab+[d(a+b)+d^2][(a+b)^2+4ab]\}.
\]
右侧非负，且 a≠b 时严格为正。取 a=j−r、b=j−(i−1−r)、d=n−j。i≥2 保证至少一对严格不等。连续曲率余量与渐近部分仍是纸面证明，未声称 Lean 认证。不能把这个单独计数判据升级为原题中的共同素数结论。

### 不同尺度下应保留的负结果

不能因中心化判据在固定 i 时接近最优，就把它替换为唯一工具。对 n=2j、i/j→r，其充分条件的极限阈值是
\[
r\ge 2-\sqrt{8/(e+2)}\approx0.697873869,
\]
严格大于真实 2/3 阈值。这个计算把 \((i!)^{1/i}\sim i/e\) 代入 \((j-(i-1)/2)^2/(2j-(i-1)/2)\le(i!)^{1/i}\) 即得。因此在平衡尺度，应继续保留 Vandermonde 工具。

两项完全精确的区分例子：

- (n,i,j)=(100,3,10)：原短域条件失败，中心化整数判据成立且平方比较为真。
- (n,i,j)=(600,200,300)：原短域条件成立、平方比较为真，但中心化判据失败。

两种计数证书互补；它们都不是共同素数存在性的完整证明，不能据此宣称原题未解域缩小。

## 5. 文献、证据等级与复现

- Vandermonde 恒等式与 Pascal 单调性：此前 Price 组件的公开来源仍是 [2026-07-18 记录](https://erdosproblems.ai/wiki/problems/factorials_binomials/E0699/claims/2026_07_18_price)；[NIST DLMF §26.3](https://dlmf.nist.gov/26.3) 给出经典二项式恒等式。
- Stirling 渐近及误差：使用 [NIST DLMF §5.11.1、§5.11(ii)](https://dlmf.nist.gov/5.11)，第3节的阶乘参数在本地阈值窗口中都与 j 同阶，故误差一致为 O(1/j)。
- 2026-12-31 检索关键词包括 binomial coefficients / squared / block power / crossing / Stirling / Vandermonde。未找到可据以确认此精确推广和阈值位移优先权的原始论文；这不证明首次发现。两项纸面结论是经典工具的初等推论，不应包装成解决开放问题的大突破。
- Lean **已认证**的是第1、2节、第4节的两项有限整数判据与中点多项式恒等式、以及精确退化/反例端点；第3节、固定列渐近式与连续曲率余量是自然语言证明和独立整数检验，不声称已形式化渐近分析。
- `verify-counting.py` 独立核对整数阶乘组合数和有理比率递推、有限 +1 扩展、严格末区间、q块定理、阈值数据。其有限测试不替代理论证明。

锁定 Lean 4.33.1、Mathlib 0df444a360eaa60ab8c11dca51a86af692955474；从依赖完整的仓库执行：

```sh
lake env lean research/tasks/B699-Binomial/runs/20261231-sol61-counting/BlockThreshold.lean
bash research/tasks/B699-Binomial/runs/20261231-sol61-counting/reproduce.sh
# 或只运行精确整数检验：
python3 research/tasks/B699-Binomial/runs/20261231-sol61-counting/verify-counting.py
```

实际清洁重放：[clean-replay.log](clean-replay.log) 包含 25 个本批模块的 173 项公理输出，仅使用标准公理或其子集，无 sorry/admit、编译错误或警告。中点/交换带的有限整数定理与一般 q 维合法零和位移的锐二次势能下界已认证；一般 q 维交换盒求和、最佳带宽和所有渐近式仍有明确的纸面/计算证据等级。

作者署名 HuanF；AI 协作：GPT-6.1 Sol Ultra。无虚构机构、同行评审或原创性认证。

## 6. 本阶段新增的全局计数定理（完整 Lean 认证）

对任意 q、0<k<j、合法整数零和向量 z，有

\[
\frac{\prod_a\binom j{k+z_a}}{\binom jk^q}\ge
1-\frac{j+1}{(k+1)(j-k+1)}\frac{\sum_a z_a^2}{2}.
\]

其二次系数不能统一减小（单次 (1,−1) 交换取等）。[完整证明及适用范围](sharp-zero-sum-deficit.md) 与 [Lean 主定理](ZeroSumBinomial.lean) 独立于维数和枚举上限。形式化保留全部合法区间与零和条件，采用正位移总量归纳和精确组合数比率，不依赖新公理。它是纯组合计数结论，不能据此宣称 B699 原题已解决或共同素数未知域已缩小。更强的指数升级即使在线性下界仍为正时也会失败，已给出精确反例并由 Lean 验证。

取等情形也已完整认证：[EqualityCases.lean](EqualityCases.lean) 证明，恰在正位移总量≤1时取等，即零向量或一个 +1 与一个 −1 的单次交换；任何至少两次单位移动都严格大于该线性势能下界。

[正部根格球求和](lattice-ball.md) 给出对同一二次势能下界的最大正项求和，独立于任意坐标盒选择。固定 q 时，它保留精确 Vandermonde 比值的比例趋于 1/Γ((q−1)/2+2)；这解释了锐局部系数仍会丢失的全局常数，也严格区分领先对数位移与常数级位移。该求和及渐近为纸证，40组参数、61,802个正位移点经独立有理数核对。

[非整数平衡模态](balanced-mode.md) 将同样思想推进到总选择数不能被块数 q 整除的情况：能量必须带有不等基点的线性修正，最优系数由实际存在的同层/跨层单位交换决定。该一般推广的全乘积下界现已由 MixedModeBound.lean 完整认证；最优性论证另见纸证及 OrderedSharpness.lean 的逐对必要性证书。

非齐次推广中的二块奇总数特例现已完整 Lean 认证：[OddExchange.lean](OddExchange.lean) 对 t(t+1) 能量给出锐系数、第一步精确取等与定量有限带下界，不要求右端为正或“小带宽”。一般 q 非齐次下界现已由 MixedModeBound.lean 认证，不能再与仅认证二块特例的早期检查点混淆。

[有效的区间曲率指数下界](curvature-exponential.md) 修复此前已证伪的指数猜想：必须控制整个访问区间，而非只用中心点。其一般有限离散半凸 Jensen 核心（任意线性有序域）、二项局部曲率恒等式及端点归约已 Lean 认证；实对数推论与恢复完整高斯前因子的渐近为纸证。2,980组参数、852,818个乘积点用独立有理数核对。

二块区间曲率指数证书现已全部 Lean 认证：[CurvatureExchange.lean](CurvatureExchange.lean) 对整个访问区间检查端点，推出有限指数带、Vandermonde余量及原列比较。明确例子 (j,i)=(28,18) 可以由新证书证明，而所有锐二次带的最大余量仍不够；两边均有 Lean 证明。一般 q 的实对数应用、完整前因子恢复及最终一列误差保证仍为纸证。

[方差精炼的中心判据与介观极限](variance-centering.md) 利用原反射配对再加一次 AM–GM，得到严格支配旧中心判据的新整数充分条件；11,026组参数均经精确检查，10,374组减少了最小认证行号。同时纸证指出 i→∞、i=o(j) 时旧中心判据的绝对损失约为 ei/12，不能把固定列的 O_i(1) 误读为一致有界；新判据收回其中约一半。有限整数判据及边界处理现已由 VarianceRefinement.lean 完整认证；介观渐近仍为纸证。

[n-aware 弦修正](n-aware-centering.md) 再保留实际n侧分母，消除固定列的常数松弛，纸证剩余连续误差O_i(j⁻²)，并明确介观尺度i=o(j^(2/3))下的绝对误差消失。1,691组精确整数测试中1,662组命中真阈值。i=2精确判据、严格等号反例与i=3充分判据已由 [LowColumnCounting.lean](LowColumnCounting.lean) 完整认证；一般i的有限整数判据现已由 ChordRefinement.lean 完整认证；根位置渐近仍为纸证。近对角例子显示不能无条件替代方差判据。

[VarianceRefinement.lean](VarianceRefinement.lean) 已完成一般i的方差中心判据形式化，直接复用锁定 Mathlib 的 AM–GM。原纸证中“≥也足够得到严格比较”的边界亦已认证，并有新判据成功、旧判据失败的有限见证；不只验证小列或把AM–GM写成未证假设。

[ChordRefinement.lean](ChordRefinement.lean) 进一步完成任意i的n-aware有限整数证书全链证明，包含对数下弦、AM–GM、严格比较与全部分母/幂次清除。合法例子(n,i,j)=(36,3,9)的新证书成功、方差证书失败两边均经内核认证。仍未宣称新的B699共同素数定理。

## 7. 哪个尺度用哪种工具

| 尺度 | 合适的工具与已知局限 |
|---|---|
| 固定i、j增长 | n-aware弦判据去掉常数松弛，纸证连续余差O_i(j⁻²)；i=2精确 |
| i→∞、i=o(j) | 纸证弦余差约ei³/(360j²)，而旧中心约ei/12、方差约ei/24 |
| n=2j、i/j接近2/3 | 区间曲率指数卷积恢复完整前因子；闭式弦/方差仍有固定比例差距 |
| i接近j、n接近j | 保留方差判据；已有明确例子优于弦判据，不外推介观结论 |

这些是同一计数比较的互补工具。原Erdős #699的共同素数命题仍未解决，不能用计数证书数量、一般q形式化或有限阈值提升替代原题结论。

## 8. 文献带来的校正与复用

[有理Cayley交换界](cayley-exchange.md) 复用 Burić–Elezović 已发表的中心模态比较，而非把更强非线性界当成新发现。独立有限乘积证明、非中心二块精确分解和逐因子截断已由 [CayleyExchange.lean](CayleyExchange.lean) 认证；4,950组、89,525个合法项用独立有理数核对。区间曲率不是唯一的非线性改进工具。

[聚焦文献对比](focused-literature.md) 记录相关经典定理和来源，区分已知结果、独立形式化与尚未确认优先权的候选贡献。研究没有得到新的完整B699指标或共同素数存在定理。

非齐次模态的最高坐标选择、严格对齐和精确归一化现已由 [ModeSelection.lean](ModeSelection.lean) 认证；一般q非齐次乘积下界已进一步由 MixedModeBound.lean 全链认证，包含真实能量、归一化和可用系数最大值；其来源与边界见正文。

[有序基点运输定理](ordered-base-transport.md) 现已在任意维数、任意内部整数基点上完整Lean认证。它保留合法区间、零和、对齐和逐对有理系数条件，证明能量非负及全乘积下界；不是只把局部估计写成未证假设。

[OrderedSharpness.lean](OrderedSharpness.lean) 认证单次外向交换的精确权重，并证明固定有序基点的逐对系数条件不仅充分，而且必要。这给出一个完整的有限最优系数刻画，不依赖数值拟合。
