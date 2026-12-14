# 固定平台环境与 Linux 复验入口

执行者 `/root/b699_contribution_environment`；复杂既定环境任务，GPT-6.1 Sol / xhigh。只拥有本目录与 `.tools/b699-contribution-platform-20261006/`。环境准备不增加 B699 已证明指标，也不代表部分贡献已提交或获认可。

## 固定输入

- 官方贡献仓库：`be220ff2519ecfd61b28ba9e477321e4287ef6b4`。
- 官方任务池：`2a58149e6edb0f1dc15b32391f8c29fdd85e9db3`。
- Formal Conjectures：基础 `7d1a8c9912747679d0093f6d1216420c33ee5ffa` 加官方审核补丁，SHA256 `82b0f491dd18c331f12efa722761e46b728e9bb8d643466e9ef8b40dde903023`。
- 按官方固定作者、日期和消息重建实际得到派生提交 `6a786f997e18e8f095762a2830d191b7e25e505e`；没有 fetch 不存在的派生远端提交。
- Lean 4.33.1，源码指纹 `819816b2e0a3bf405af45ae5c7af2491d8f5bee6`。官方 FC manifest SHA256 `c8ffc0d59f492007162fe54c68396e4b9f2f305fcf69210a7fbaf0b18fcd8cd9`，九依赖逐项实际检出对应 pin。
- Linux 官方 release asset `523687465`，570,405,234 字节，SHA256 `890afd185370f85666025b883914ab4f4b339136f8c96167b69cfb62aecaf235`，见 [LEAN-LINUX-ASSET-PIN.json](LEAN-LINUX-ASSET-PIN.json)。该 pin 经只读 GitHub connector 取得；运行时不调用 release API。

[SOURCE-RECEIPT.json](SOURCE-RECEIPT.json) 与 [RUNTIME.json](RUNTIME.json) 记录实际路径、版本、Git tree、依赖及可执行文件哈希；这是当前 Windows 观测，Linux 将另存自己的版本和二进制哈希。官方规则来源和新增的每文件 200 声明门见 [RULE-PINS.json](RULE-PINS.json)。

## 已执行的最小验收

`EnvironmentProbe.lean` 仅导入 `Mathlib.Data.Nat.Choose.Basic`，最终实际 Lean exit 0，`#print axioms` 为空；11.38 秒，采样进程树峰值 810,508,288 字节。[收据](environment-probe-final.json) 与 [日志](logs/environment-probe-final.log) 绑定固定源码。源码 C019/C020/C021、字节与 LF 检查零错误、零 review，见 [SOURCE-POLICY-PROBE.json](SOURCE-POLICY-PROBE.json)。

range 执行者的 Init-only `SieveProbe.lean` 亦实际通过，公理为空，2.06 秒、峰值 277,315,584 字节，见 [收据](sieve-probe.json)。这两个探针不证明 B699 完整指定范围。32 个大素数 `NormNum.Prime` 探针触发本机限制，未标为已验。

依赖只恢复所需闭包；没有恢复旧历史二进制交付、执行整个历史证明链或 FullFC build。缓存工具 11 个源码前置串行构建，下载调用官方 `getRootHash/getHash/getFiles`，每次显式根模块；解压使用官方同一哈希/路径配置及 `leantar --jobs 1`。`Nat.Choose.Basic` 闭包为 474 文件；最初网络错误的 948 是两个端点的失败尝试数。后续算术闭包为 803 文件。相关命令与资源收据保留本目录，原始下载日志在工具目录；选定关键日志的原字节与 SHA256 见 [RETAINED-LOGS.json](RETAINED-LOGS.json)。

## 当前 Windows 限制

首次 D 盘余量约 27.6 GiB；CIM 内存/CPU查询拒绝访问，随后 `GlobalMemoryStatusEx` 确认约 2 GiB 可用。可用内存多次降到 0.5–0.9 GiB，因此 **native Lean 当前停用**。旧 `--memory=N` 只记录为 Lean 自身选项，不声明它是 OS RSS 硬限；range 的实际收据确有 `--memory=256`，仍曾出现约 5 GiB RSS，不能归因于漏传参数。

旧 `run-observed.py` 仅观察。现已补 Windows Job Object 的进程树提交内存硬限、启动前余量检查和 RSS 采样停止；32 MiB/最多分配 48 MiB 的无 Lean red/green fixture 显示分配被 OS 拒绝。RSS 观察仍不是瞬时硬 RSS 限制。此改动不恢复 native 授权，也未用数学探针验收；完整 Windows guard 复验留作后续。

Docker Linux daemon未运行，WSL只读提权显示仅停止的 `docker-desktop`；没有启动服务。CPython 3.11.15 已安装到 D 的任务目录；固定 `bittensor-core==0.1.3` 无 Windows wheel，因此完整 frozen `contrib check` 在本机未运行。源码规则入口实际调用官方未改的 C019/C020/C021，**不包含**身份、签名、奖励、target、lineage 和 changeset 规则。未生成钱包或生产 metadata。

## 下一步：限定分支的 Linux CI

[linux-verification-workflow.yml](linux-verification-workflow.yml) 是交给 Leader 放入 `.github/workflows/` 的工作流；环境任务没有触发。它只响应指定分支上 [VERIFICATION-REQUEST.json](VERIFICATION-REQUEST.json) 的变更。最初交付为 disabled、空 hash；激活与当前状态由 Leader 控制。Leader 绑定当前 `BUNDLE-SNAPSHOT.json`、`reviews/AUDIT-CONTRACT.json`、`reviews/audit-axioms.py` 后激活，并明确接受固定源码的 6 项 review 提示。

[linux-platform-replay.py](linux-platform-replay.py) 仅检查 `artifacts/` 的七份冻结源码。步骤为：

1. 实际 self/可见祖先 cgroup、CPU 和磁盘预检；官方源码门。
2. 精确 base+patch 重建，固定 Linux Lean asset digest/源码指纹，九依赖 pin 与 focused cache。
3. 保留官方网络隔离、只读、无 capabilities、PID、core-dump 和 timeout 设置；仅增加记录在最终 diff 中的对象输出、module 映射与可信资源 guard。
4. 每个实际 compiler/checker 容器执行前核对有限 `memory.max` 等于配置，拒绝更紧的可见祖先；实际 cap 留 1 GiB 预留且不超过 16 GiB，Lean 编译 `-M` 与该 cap 一致。每文件 900 秒。cgroup v1 的容器不自动降级。
5. 各 artifact 独立编为 `Frozen.<lowercase>`；独立 reviewer 的 `Audit.*` 与完整 S 组合消费者另编，采用其拒绝式 Std3 日志检查。生产源码的自印公理不参与独立审计。
6. 用同一工具链的真正 `leanchecker -v` 重放；这是同一个 Lean 内核，不是第二种独立内核实现。每阶段立即保存源/对象 SHA、命令、退出码、日志、真实脚本及最终 diff，后叶失败亦保留前叶对象。

首次实际 CI `37469892848` 已通过 source-policy 和 fixed-fc-source，随后匿名 GitHub release API 返回共享限流 403，尚未启动 Lean。诊断见 [CI-BOOTSTRAP-DIAGNOSTIC.json](CI-BOOTSTRAP-DIAGNOSTIC.json)。已改为固定官方 asset URL 直接流式下载并校验尺寸与 SHA，避免该 API；没有引入 token 或身份变更。工作流亦采用限定 publication 目录的 cone sparse checkout，Git HEAD 仍绑定事件完整 SHA。

第二次 CI `37471585643` 已通过工具链提取和固定 Lake 环境；首次 `Cache.Cli` 引导在已有 `--threads=1` 时线程创建失败，现场可用预算约 15.6 GiB。旧 3 GiB `RLIMIT_AS` 与虚拟地址预留冲突只是待检假设，未证明物理 OOM。已去掉该虚拟限制，改由 Host Python逐模块启动固定镜像 Docker Lean：2 GiB 实际 cgroup、禁交换、PID 256、1 CPU、`-M768/-j1/-DElab.async=false`，来源只读、只写对象目录，并保留每模块开始/结束收据。第一小模块失败即停止。见 [CI-CACHE-THREAD-DIAGNOSTIC.json](CI-CACHE-THREAD-DIAGNOSTIC.json)；此修正等待下一次真实 CI，未改七份数学源码。

第三次 CI `37475085494` 实际编过 `Cache.Cli`、`Cache.Lean` 与 `Batteries.Tactic.OpenPrivate`，源码/对象绑定已留存；`Cache.IO` 随后报明确的 interpreter managed-memory exception（768 MiB，exit 139）。实际容器仍为 2 GiB/CPU 1/PID 256；本次 artifact未提供 OOMKilled 或 cgroup peak，不据此声称物理 OOM。下一次仅把 managed预算调到 1536 MiB，在原 2 GiB 硬限内留 512 MiB overhead；OS限额、来源保护、串行和关闭async均不变。见 [CI-CACHE-MANAGED-DIAGNOSTIC.json](CI-CACHE-MANAGED-DIAGNOSTIC.json)。七份数学源码尚未由这些引导阶段验证。

第四次 CI `37477294773` 完成全部 11 缓存工具前置；随后 focused下载仍以旧 `--memory=768 --threads=1` 调用解释器，在约 15.62 GiB 可用预算下触发同类 managed exception，exit 134。AS限制已不存在，不能归因为物理 OOM。已仅将 download/plan两处预算改为 1536 MiB；同一 69 个根模块、哈希函数、来源 pin、候选和 proof保护不变。精确诊断及 runner SHA 见 [CI-FOCUSED-DOWNLOAD-DIAGNOSTIC.json](CI-FOCUSED-DOWNLOAD-DIAGNOSTIC.json)。候选实际编译仍待后续 CI。

第五次 CI `37479887681` 全部固定环境、缓存与官方CLI前置通过，冻结 `small12.lean` 的 raw编译 exit 0并留源/对象绑定；标准内核回放随后因缺容器 PATH，无法执行内部 `lean` 子进程而停止。已仅增加固定工具链目录优先的 PATH，未继承 host完整 PATH、替换检查器或跳过核验，见 [CI-CHECKER-PATH-DIAGNOSTIC.json](CI-CHECKER-PATH-DIAGNOSTIC.json)。该 raw成功不是独立 literal/Std3/内核接受；实际回放仍待 CI6。

完整 CLI 在 Linux 只初始化固定工具并验证可加载；source-only gate不冒充完整 `contrib check`。身份、奖励和签名留在后续发布阶段。GitHub job 的 360 分钟是执行平台上限，不是研究总预算；失败或时间中断保留阶段检查点，未通过项目保持 pending。

纯文本/文件 fixture 及 AST 检查已执行，见 [LINUX-PROTOCOL-PURE-TEST.json](LINUX-PROTOCOL-PURE-TEST.json)。具名独立 reviewer 已审读入口四源；其签件在 `../reviews/RUNNER-READY.json`。四源及必要辅助文件哈希见 [LINUX-RUNNER-FREEZE.json](LINUX-RUNNER-FREEZE.json)。这些检查没有执行 Linux Lean、Docker 或 CI，实际数学验收仍待验证任务。

第六次 CI `37481761068` 的 SmallIndices raw、独立 literal、两次 kernel 和 Std3 阶段均 exit 0；A151 随后出现真实 elaboration 错误，最终 900 秒 timeout 加 15 秒 kill-after 后退出 137。这两个现象分别保留，未证明物理 OOM，见 [CI-LEAF-COLLECTION-DIAGNOSTIC.json](CI-LEAF-COLLECTION-DIAGNOSTIC.json)。实现修复由独立实现任务负责，本环境任务没有重跑旧 A151。

新 runner 仅调整串行反馈：每次隔离阶段创建唯一 owned 容器名，启动前确认不存在，退出后只对该名对应容器清理并确认消失，留生命周期收据；清理、guard 或环境异常立即停止。实际 Lean/内核/Std3 拒绝记录该叶 failed，保留日志与任何部分对象后，下一独立叶重新资源 admission。七叶任一失败，FullCoverageExact 跳过，最终 job exit 1 且 `proofAccepted=false`；七叶及组合全过才生成 SUCCESS。固定来源、检查器、网络隔离、900 秒、OS/Lean 内存限制与七叶要求未放宽。模拟超时继续、最终拒收、全过才组合和保护/清理故障立停等纯脚本 fixture 已通过；没有启动 Lean、Docker 或 CI，实际行为待新 source freeze 后由 Leader 激活并验证。
