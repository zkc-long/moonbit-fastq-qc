# moonbit-fastq-qc

`moonbit-fastq-qc` is a MoonBit Native quality-control tool for FASTQ and
FASTQ.GZ sequencing reads. It produces reproducible JSON and standalone HTML
reports covering read length, Phred quality, GC, ambiguous bases, adapter hits,
and duplicate sequences.

The repository contains only synthetic fixtures created for tests. It does not
contain clinical, patient, or production sequencing data.

## Development checks

```text
moon fmt --check
moon check --deny-warn
moon info
git diff --exit-code
moon test --deny-warn
moon test --target native --deny-warn
```

MoonBit 0.10.4 removed `--deny-warn` from `moon fmt` and `moon info`; format
checking plus interface-generation drift checking are the equivalent gates.

## Quick start

The repository ships a small synthetic fixture pair so the complete workflow is
reproducible without private sequencing data:

```text
moon run --target native cmd/fastq_qc -- fixtures/basic.fastq \
  --phred-offset 33 --adapter-file fixtures/adapters.txt \
  --json _build/report.json --html _build/report.html
```

Use `fixtures/basic.fastq.gz` to exercise the Native zlib reader. The CLI also
accepts repeated `--adapter NAME=SEQUENCE` options. If no Phred offset is
provided, ambiguous quality data fails with an actionable message.

The JSON report has `schema_version: 1` and is the canonical machine-readable
surface. It includes read/base counts, length summary and histogram, per-position
mean quality, GC/N counts, duplication groups, and adapter hits. The HTML report
embeds the same JSON and local CSS only, so it can be opened offline.

## Repository scope

```text
fastq              parser and validation
metrics            quality, length, GC and N statistics
contamination      adapters and duplicate groups
report             versioned JSON and standalone HTML
native/gzip        Native-only zlib bridge
cmd/fastq_qc       command-line wiring and file I/O
fixtures           synthetic, checksummed examples
```

Only synthetic data is committed. Fixture provenance and hashes are recorded in
[fixtures/README.md](fixtures/README.md); zlib attribution is recorded in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Validation

```text
moon fmt --check
moon check --deny-warn
moon info
git diff --exit-code
moon test --deny-warn
moon test --target native --deny-warn
```

MoonBit 0.10.4 removed `--deny-warn` from `moon fmt` and `moon info`; format
checking plus interface-generation drift checking are the compatible gates.
