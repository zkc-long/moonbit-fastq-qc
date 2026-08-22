# FASTQ QC 验收增强实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在本地把 `moonbit-fastq-qc` 扩展为包含预处理流水线、paired-end 检查、可复现基准、边界测试和完整 CI 的成熟 MoonBit Native 工具，并形成真实验收证据。

**Architecture:** 保持 `fastq -> pipeline -> metrics/contamination -> report` 单向数据流；新增 `pipeline`、`paired` 和 `benchmark` 包，所有领域逻辑不依赖文件系统。CLI 只负责参数和 I/O，报告模型统一承载分析与变换摘要。

**Tech Stack:** MoonBit stable/native、本仓库已有 zlib C 适配、PowerShell 与 POSIX shell 脚本、GitHub Actions。

## Global Constraints

- 不修改 `申报书-moonbit-fastq-qc.md`。
- 不执行 `git push`、`moon publish` 或任何 GitHub/Mooncakes 写操作。
- 新生产行为遵循 TDD：先新增失败测试并运行，再实现，再运行回归。
- 规模统计按实际非空源码行分类，不计生成文件、申报书、README、第三方 zlib。
- 只使用已在本地工具链或现有仓库确认的 MoonBit API。

---

### Task 1: Baseline and source-scale tooling

**Files:**
- Create: `scripts/source_scale.ps1`
- Create: `scripts/source_scale.sh`
- Modify: `findings.md`, `progress.md`, `task_plan.md`
- Test: command output from both scripts on the current tree

- [ ] Write the scripts to enumerate `.mbt`, project-owned `.c/.h`, test files, generated interfaces, `_build`, and `native/gzip` third-party files with explicit categories.
- [x] Run the PowerShell script and record the final local measurement in `findings.md`; the user-adjusted 4000-line threshold is met by project-owned source.
- [ ] Run `git diff --check` and confirm the申报书 hash is unchanged.

### Task 2: Transform model and filter pipeline

**Files:**
- Create: `pipeline/moon.pkg`
- Create: `pipeline/types.mbt`
- Create: `pipeline/filter.mbt`
- Create: `pipeline/trim.mbt`
- Create: `pipeline/pipeline.mbt`
- Create: `pipeline/pipeline_test.mbt`

**Produces:** `FilterConfig`, `TrimConfig`, `TransformDecision`, `TransformStats`, `apply_filters`, `trim_record`, and `process_records`.

- [ ] Add failing tests for min/max length, min mean quality, max N count/ratio, rule ordering, adapter left/right trim, fixed trim, low-quality tail trim, post-trim minimum length, empty sequence, and all-low-quality records.
- [ ] Run `moon test pipeline --target native` and verify failures are missing symbols/expected behavior rather than test syntax errors.
- [ ] Implement small pure functions over `fastq.Record`; preserve headers and return deterministic reason counts.
- [ ] Run targeted pipeline tests, then `moon fmt` and `moon check --deny-warn`.

### Task 3: Incremental metrics and paired-end validation

**Files:**
- Modify: `metrics/types.mbt`, `metrics/aggregate.mbt`
- Create: `metrics/incremental.mbt`, `metrics/incremental_test.mbt`
- Create: `paired/moon.pkg`, `paired/types.mbt`, `paired/check.mbt`, `paired/check_test.mbt`

**Produces:** `Accumulator::new`, `Accumulator::push`, `Accumulator::finish`, `analyze_incremental`, `PairIssue`, `PairSummary`, `check_pairs`.

- [ ] Add failing tests proving one-record-at-a-time accumulation equals existing batch analysis, including zero records and one-base records.
- [ ] Add failing paired tests for matching names, `/1` and `/2` normalization, missing mate, duplicate name, order mismatch, and length mismatch.
- [ ] Implement without changing existing report semantics for the current single-end path.
- [ ] Run targeted tests and compare serialized summaries for batch/incremental parity.

### Task 4: Report and CLI integration

**Files:**
- Modify: `report/model.mbt`, `report/json.mbt`, `report/html.mbt`
- Modify: `cmd/fastq_qc/options.mbt`, `cmd/fastq_qc/main.mbt`, `cmd/fastq_qc/io.mbt`
- Create: `cmd/fastq_qc/transform_options.mbt`, `cmd/fastq_qc/cli_boundary_test.mbt`

- [ ] Add failing report tests for transform summary, paired summary, stable JSON field order, HTML escaping, and no external URLs.
- [ ] Add failing CLI option tests for filter/trim flags, missing values, invalid numeric ranges, and output errors.
- [ ] Implement opt-in transform flags while preserving the existing quick-start command.
- [ ] Run the CLI on plain and gzip fixtures; assert equal principal metrics and nonzero behavior for malformed input.

### Task 5: Deterministic benchmark and boundary fixtures

**Files:**
- Create: `benchmark/moon.pkg`, `benchmark/main.mbt`, `benchmark/benchmark.mbt`
- Create: `scripts/benchmark.ps1`, `scripts/benchmark.sh`
- Create: `fixtures/boundaries.fastq`, `fixtures/paired-r1.fastq`, `fixtures/paired-r2.fastq`
- Modify: `fixtures/README.md`

- [ ] Add failing benchmark tests for fixed record generation, byte/read accounting, and stable CSV/JSON header names.
- [ ] Implement benchmark generation and timing using a monotonic local process measurement; output toolchain, OS, target, bytes, reads, elapsed ms and reads/sec.
- [ ] Run at least three local repetitions on the fixed fixture and record raw outputs under `docs/benchmarks/` with date and command.
- [ ] Ensure benchmark data is described as an observed local measurement, not a universal performance guarantee.

### Task 6: Expand tests and quality gates

**Files:**
- Modify/create focused `*_test.mbt` files in `fastq`, `metrics`, `contamination`, `report`, `pipeline`, `paired`, `cmd/fastq_qc`, `benchmark`
- Create: `docs/validation.md`

- [ ] Add malformed/truncated, CRLF, quality boundary, huge header, adapter overlap, duplicate, empty, and gzip-corruption cases.
- [ ] Run all default and Native tests and record counts; do not hand-edit test totals.
- [ ] Run `moon fmt --check`, `moon check --deny-warn`, `moon info`, `moon test --deny-warn`, `moon test --target native --deny-warn`.
- [ ] Run source-scale scripts and write separate production/test/native/third-party totals to `docs/validation.md`.

### Task 7: README and CI maturity pass

**Files:**
- Modify: `README.md`
- Modify: `.github/workflows/ci.yml`
- Create: `.github/workflows/benchmark.yml` if separation is needed
- Modify: `THIRD_PARTY_NOTICES.md` only for actual dependencies

- [ ] Rewrite README around overview, capabilities, installation, quick start, report contract, preprocessing, benchmark reproduction, development, limitations, license and citation-free project facts; remove stale toolchain claims and internal competition language.
- [ ] Add stable installation, format/interface drift, default/native tests, CLI smoke and artifact upload to CI; use platform-appropriate zlib setup.
- [ ] Keep benchmark thresholds informational so slower CI machines do not create false failures.
- [ ] Verify README commands against the local toolchain.

### Task 8: Final audit and local handoff

- [ ] Run the complete command matrix from a clean build directory where possible.
- [ ] Verify `git diff --申报书`/hash is unchanged, and verify no push/publish command was run.
- [ ] Read the repository structure, README, LICENSE, recent commits, branch/remotes, CI, MoonBit source-scale output and benchmark evidence.
- [ ] Regenerate interfaces with `moon info`, inspect intended API diffs, and run `git diff --check`.
- [ ] Report exact local results, any environment limitations, and the files changed; do not claim remote CI or registry publication.
