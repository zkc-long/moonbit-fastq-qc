# Findings

## 基线

- 仓库当前分支为 `main`，远程为 `https://github.com/zkc-long/moonbit-fastq-qc.git`。
- 工作区唯一已有未跟踪文件是用户申报书；不得修改。
- 已有 `.github/workflows/ci.yml`，覆盖格式、`moon check --deny-warn`、`moon info`、默认测试和 Native 测试，但尚未覆盖矩阵、CLI smoke、基准 artifact 和自查证据。
- 本地 `moon version` 为 `moon 0.1.20260814 (a2de5b2 2026-08-14)`；当前默认与 Native 测试均显示 21/21 通过。
- 现有 README 含旧版 0.10.4 表述和竞赛内部上下文需要清理；申报书中的旧版本表述不修改。

## 设计决策

- 推荐并获用户批准的方向：过滤/剪切、增量聚合、paired-end 检查、真实基准、边界测试、CI 和成熟 README。
- 设计文档：`docs/superpowers/specs/2026-08-22-moonbit-fastq-qc-acceptance-design.md`。
- 规模基线：production `.mbt` 641 行，test `.mbt` 204 行，项目自有 Native 78 行，第三方 zlib 21284 行；当前 `.mbt` 合计 845 行。第三方 zlib 单独列出，不计入 MoonBit 项目规模。
- 已新增并通过 `pipeline` Native 6/6 测试，已新增并通过 `paired` Native 4/4 测试。
- 已将 pipeline 统计接入 JSON/HTML 报告，CLI 支持过滤/剪切参数并覆盖非法阈值测试。
- 已新增质量分层统计并接入报告：Q20/Q30/Q40、零质量、均值、极值和质量直方图。
- 已新增 pipeline 配置校验层并接入 CLI，拒绝非法长度范围、N 比例、空接头和负剪切值。
- CI 已扩展为 Ubuntu/macOS/Windows stable toolchain 矩阵；Linux 执行 Native CLI smoke 并上传报告 artifact。
- 最新脚本结果为 MoonBit 4015 行（生产 2495、测试 1520），项目自有 Native 78 行，项目自有总量 4093 行；第三方 zlib 21284 行单独列出，不计入项目规模。
