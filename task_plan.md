# MoonBit FASTQ QC 验收计划

## 目标

在本地完成 `moonbit-fastq-qc` 的功能扩展、边界测试、真实基准、README/CI 完善和仓库自查；不修改申报书，不推送 GitHub，不发布 Mooncakes。

## 阶段

- [completed] 1. 设计、自审与工作区基线
- [completed] 2. 增量分析与预处理流水线
- [completed] 3. paired-end 检查与 CLI/报告集成
- [completed] 4. TDD 边界测试与 Native/CLI 回归（默认/native 均 133/133）
- [completed] 5. 基准、规模统计、README、CI 和自查（4000 行目标已达成）
- [completed] 6. 最终本地验证与交付说明（4000 行目标已达成）

## 约束

- 申报书 `申报书-moonbit-fastq-qc.md` 只读，不纳入修改。
- 规模统计必须区分项目源码、测试源码、Native 自有代码和第三方 zlib。
- 所有新增生产行为先有失败测试，再实现。
- 不执行 `git push`、`moon publish`、GitHub/Gitlink 写操作。
