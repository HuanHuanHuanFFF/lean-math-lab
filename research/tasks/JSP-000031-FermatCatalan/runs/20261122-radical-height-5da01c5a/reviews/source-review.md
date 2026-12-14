# 独立题面与数学语义核验

核验人 `source_verifier`（独立、只读 AI 核验，gpt-6.1-sol / xhigh；复杂题面对应）。接受的固定原题为 formal-conjectures@6fbb54f24ccc2e64dcfaffc28c58950e377110d2 的第 37–49 行定义，奖方目录固定在 b1bfe454d37db2838ef76756830aeb23c40de95e。输入为原题、文献和源码，没有提供执行者的推导历史。核验任务只检查数学与签名，编译与公理审计由本批 Lean 执行者另行完成。

- `JSP031-source-verifier-20261122T003944Z` 接受三个主要模块的目标对应、统一量词、先在自然数取根基再转实数、显式上游假设、变指数像集和严格间隙。三个模块的 SHA256 分别为 `BAD5EA1BA9405898779175E2745024CE562087E7B58376D441AD072F3D0CC4BF`（RadicalHeight）、`A2C65F99158F7E3ECFF0F1D9910CCEB3041A37511550D8CD8A18578F2D8B7CE9`（PowerValues）、`E425EC8186F3865E5D01616271A0D4F9EE2B781E099E803DDF9C0151326555C0`（Consumers）。
- `JSP031-source-verifier-20261122T004139Z` 补核 SourceCheck（`06F93C9898D97D8913A0A60A417251CEEF6AFC421A26277CBE62944307444956`）。原题消费者保留固定命题。Soulé 消费者正确从 ∀ε>0, ∃K>0 的预印本形式提取 K(1/6)，覆盖 p,q,r≥73。其后仅为消除诊断，把底数 1 测试中的一处 tactic 串改为两行；签名和证明结构保持一致。最终字节记录见[复编日志](../verification/20261122T004100Z/focused.log)。
- 审阅指出 Waldschmidt 讲义的六元组表述在容许底数 1 时需明确幂值投影；(1,8,9) 的无限多个表示给出判别。相应区别已记入[题面对照](../sources.md)。

核验范围到条件推论为止。Soulé 预印本的上游证明、无条件全题、人工同行评审与首次形式化认定均未在本次完成。

**最终收据。** `JSP031-source-verifier-20261122T004536Z` 逐项复核最终 SourceCheck（`E7B1861D7D5DAF657F870915401BF2B87A1EB3CC35766DC116702D7C0E776CFE`）、八个公理守卫的 Audit（`64DE74AA234F8A4323A3F21412F7DFB97A9EA15ECEB979AF5ABE0BD31A5CC1C5`）及成功日志（`1A4F9CB5573F57EB4D5AB6BE555C185DC2774F81B2287A9C7F1F85116366C634`）。核验人接受最终字节上的题面、边界与已运行审计的对应，未独立重跑编译。
