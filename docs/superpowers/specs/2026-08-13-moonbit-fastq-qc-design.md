# moonbit-fastq-qc 设计说明

## 目标

`moonbit-fastq-qc` 是一个面向测序数据预处理的 MoonBit Native 命令行工具与可复用分析库。它以流式方式读取 FASTQ 与 gzip 压缩的 FASTQ，产出稳定的 JSON 和自包含 HTML 质量报告；后续版本可在不破坏现有报告格式的前提下接入过滤与剪切。

项目服务于小型到中等规模的本地质控任务，重点展示 MoonBit 的类型安全、模块边界、原生后端和可重复构建能力。它不是完整的下游比对、组装或变异分析平台。

## 用户与入口

主要用户是需要在脚本或本地流水线中快速判断 FASTQ 数据质量的生物信息分析人员。首个 CLI 入口为：

```text
moon run --target native cmd/fastq_qc -- INPUT.fastq[.gz] --json out/report.json --html out/report.html
```

命令成功时退出码为 0；输入损坏、格式不完整、压缩流无法解码、参数错误或输出无法写入时返回非零退出码，并给出包含记录号或文件路径的可行动错误说明。

## 交付范围

首版实现下列可验证能力：

- 四行 FASTQ 记录的流式校验和解析，保持读取数量与记录位置；
- 普通 FASTQ 输入；gzip FASTQ 通过小型 native 适配层读取，核心分析逻辑不依赖压缩格式；
- 自动识别可用的 Phred 偏移量，并在结果中记录决策和不确定性；
- 统计总 reads、总碱基、读长最小/最大/均值、读长直方图、GC 分布、N 含量、每碱基质量和每序列平均质量；
- 统计规范化序列的重复率与过度代表序列；
- 基于可配置接头字典的精确匹配检测，报告各接头命中数、命中位置和命中率；
- 生成版本化 JSON 报告及不依赖外部资源的 HTML 报告；
- 随库提供原创合成 `.fastq` 和等价 `.fastq.gz` fixture，并以端到端测试保证两种输入得出同样的主要指标。

首版不做自动剪切、质量过滤、paired-end 配对一致性、远程输入、完整的 FastQC 模块兼容或真实临床/患者数据分发。这些作为后续扩展，不在本次验收范围内。

## 架构与包边界

```text
cmd/fastq_qc       CLI 参数、输入输出编排、退出码
fastq              公共数据模型、记录校验、流式 FASTQ 解析
metrics            流式聚合器、直方图、Phred 与 GC/长度/N 统计
contamination      接头字典、精确匹配扫描、重复和过度代表序列统计
report             稳定报告模型、JSON 编码、HTML 渲染
native/gzip        仅供 native 使用的 gzip 字节流适配层
fixtures           可公开、确定性生成的测试输入和预期值
```

分析数据只沿单向路径流动：`input -> fastq -> metrics/contamination -> report -> JSON/HTML`。`cmd` 不实现领域计算；`report` 不重新读取输入；压缩层只暴露文本行来源，以确保核心包可以直接以内存 fixture 测试。公共结果类型由各公共领域包拥有，内部扫描和转义帮助函数留在 `internal` 路径，不暴露内部具体类型。

## 数据模型与扩展点

报告携带 `schema_version`、工具版本、输入摘要和模块结果。模块结果含明确的 `status`（pass/warn/fail/not_applicable）与阈值来源，避免 HTML 专有判断。JSON 是程序接口的权威输出；HTML 只消费同一模型。

后续过滤/剪切模块通过 `ReadTransform` 风格的记录处理接口接入：解析器产生已校验记录，转换器可保留、修改或丢弃记录，分析器可在转换前后分别附着。首版只定义兼容的数据边界，不导出尚未实现的过滤行为。

接头匹配首版采用精确子串匹配，默认数据库在仓库中以人工审阅的少量常用序列维护，并接受用户提供的纯文本字典。模糊匹配、K-mer 索引和 paired-end 规则将在指标格式稳定后扩展。

## 错误处理与可重复性

每条记录在名称、序列、分隔符、质量串长度和 DNA 字符上被验证；报告的汇总顺序、直方图分桶和 JSON 字段顺序固定。对于合法但无法可靠识别的质量编码，命令明确失败并要求 `--phred-offset`，不会静默猜测。输入路径、压缩错误和输出路径分别给出诊断上下文。

报告不包含本地绝对路径、当前时间或随机值，以便同一输入产生字节语义一致的统计结果。HTML 仅嵌入报告数据和本地 CSS/JS，不请求网络资源。

## 测试与质量门槛

测试分为解析器单元测试、指标聚合单元测试、接头/重复统计测试、JSON/HTML 快照测试，以及 FASTQ 与 FASTQ.GZ 的 CLI 端到端测试。每个 fixture 的统计值由人工可核算的小数据集给出；压缩 fixture 与原始文本从同一已提交数据源生成并校验哈希。

本地与 CI 均执行：

```text
moon fmt --deny-warn
moon check --deny-warn
moon info --deny-warn
moon test --deny-warn
moon test --target native --deny-warn
```

CI 使用官方安装脚本获取最新版稳定 MoonBit，并在 Ubuntu、macOS 与 Windows 上运行适用的检查；native gzip 的系统依赖在各平台显式安装。生成的 `pkg.generated.mbti` 将纳入版本控制并在 `moon info` 后保持一致。

## 仓库与竞赛交付

仓库使用 Apache-2.0 许可；README 记录用途、快速开始、报告样例、范围、构建与测试方式、合成 fixture 说明和第三方依赖许可。`NOTICE` 或 `THIRD_PARTY_NOTICES.md` 只记录实际引入的依赖与来源。Git 历史以经过验证的原子提交表达真实演进；不创建虚构作者或虚构贡献。

提交前自查包括：默认分支、双远程一致性、唯一真实 Git 作者、十次以上有意义的原子提交、完整 README/License、源码规模与包边界、来源声明、CI 成功状态以及所有 MoonBit 质量命令输出。
