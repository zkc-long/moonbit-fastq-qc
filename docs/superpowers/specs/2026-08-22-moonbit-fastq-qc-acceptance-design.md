# FASTQ QC 验收增强设计

## 目标

在不修改申报书、不执行远程推送或发布的前提下，把 `moonbit-fastq-qc` 扩展为可用于本地测序预处理的可复现 MoonBit Native 工具，并完成本地验收证据：真实功能、边界测试、基准数据、源码规模统计、成熟 README、稳定 CI 和仓库自查报告。

## 范围与非目标

本次交付包含：

- 以现有 FASTQ 记录模型为基础的质量/长度/N 过滤；
- 接头与低质量末端剪切，并保留变换前后统计；
- paired-end 读段数量、名称和长度一致性检查；
- 可复用的增量分析接口，避免业务逻辑依赖文件系统；
- CLI 参数、退出码和 JSON/HTML 报告的可验证扩展；
- 合成数据上的确定性基准命令，记录机器、工具链、输入规模、耗时和吞吐量；
- 覆盖空输入、边界长度、质量边界、非法字符、截断记录、重复、接头重叠和 paired-end 不一致等情况的测试；
- 基于当前 stable 安装方式的 CI，包含格式、接口漂移、默认目标、Native 目标、CLI smoke 和基准报告构建；
- 面向使用者的 README 与 `docs/` 文档，以及只针对实际依赖的第三方声明。

本次不包含真实测序/临床数据、远程输入、复杂模糊匹配、完整 FastQC 兼容层、Mooncakes 发布、GitHub 推送或虚构的贡献/提交记录。

## 架构

数据流保持单向且可测试：

```text
FASTQ / FASTQ.GZ
        -> parser.Record
        -> optional transform pipeline
        -> incremental metrics + contamination analyzers
        -> report model
        -> JSON / standalone HTML
```

`fastq` 继续只负责记录模型、校验和解析。新增 `pipeline` 包负责按确定性顺序应用过滤和剪切规则；每个变换器返回保留、修改或丢弃结果，并携带可审计原因。新增 `paired` 包只处理两个已解析记录流的配对一致性，不读取文件。`metrics` 增加增量 accumulator 接口，使 CLI 可以使用同一套逻辑处理内存 fixture 和本地文件。`report` 增加变换摘要、配对检查和基准元数据字段，同时保持 `schema_version` 明确递增并提供兼容说明。

所有公共类型拥有包内测试和必要的黑盒测试；内部排序、计数和字符串转义保持确定性。任何新增公共 API 通过 `moon info` 生成接口文件，不直接编辑 `pkg.generated.mbti`。

## 功能契约

过滤规则包括最小长度、最大长度、最小平均 Phred、最大 N 比例和最大允许 N 数。规则按配置顺序执行；任一失败即丢弃记录，并将首个失败原因计入摘要。剪切规则包括左端/右端接头精确子串剪切、固定端长度剪切和低质量尾部剪切；剪切后再次执行最小长度校验，避免输出空或过短读段。

paired-end 检查按规范化 read name 比较两端名称，报告缺失、重复、顺序错位和长度不一致，不自动修复输入。CLI 在检测到结构性不一致时返回非零退出码；普通单端分析继续支持原有路径。

基准工具使用固定合成 FASTQ 数据和固定配置，至少输出 reads、bases、保留率、elapsed milliseconds 和 reads/second。输出中明确记录 `moon version`、操作系统、目标后端和输入字节数；不把一次运行结果写成恒定承诺，README 只展示实际运行生成的样例表并附命令。

## 测试策略

新增功能严格采用 TDD：先写最小失败测试，再实现最小行为，再运行完整回归。测试分层如下：

- `fastq`：空文本、尾随换行、CRLF、非法头/分隔符、长度不一致、质量越界和极端 read name；
- `pipeline`：每条规则的边界值、规则顺序、剪切后再次过滤、空序列和全低质量输入；
- `paired`：正常配对、缺失、重复、交错和名称后缀规范化；
- `metrics`/`contamination`：增量与批量结果一致、零 reads、单碱基、全 N、全重复、接头在首尾和重叠命中；
- `report`：新增字段、JSON/HTML 转义、稳定字段顺序和无外部网络资源；
- CLI/Native：普通与 gzip 输入一致、参数错误、输出路径错误、smoke 报告和基准命令。

## 规模与证据口径

源码规模脚本只统计仓库中实际维护的 `.mbt`、项目自有 `.c` 和必要 `.h` 的非空行，并分别列出生产代码、测试代码、Native 代码和第三方 zlib；不计入 `_build`、生成接口、申报书、README 或第三方实现。验收报告同时给出命令、日期、工具链和原始输出，绝不通过复制代码、空函数或注释填充达到阈值。

## CI 与仓库自查

CI 使用官方 stable 安装入口，不在 README 中写死已过期版本；在 Linux、macOS、Windows 上执行可移植检查，Native gzip 依赖按平台安装。CI 保存 benchmark 输出为 artifact，但不因机器差异设置虚假的性能阈值。仓库自查覆盖结构、README、Apache-2.0 LICENSE、提交历史真实性、默认分支/远程只读信息、MoonBit 源码规模和本地命令结果；自查结果放在 `docs/validation.md`，不写入申报书。

