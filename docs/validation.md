# Validation and release checklist

This project is Native-first because `.fastq.gz` support uses a small zlib
bridge. The reusable parser, metrics, contamination, and report packages remain
filesystem-independent and are covered by the default target as well.

## Local gate

```text
moon fmt --check
moon check --deny-warn
moon info
git diff --exit-code
moon test --deny-warn
moon test --target native --deny-warn
```

`moon info` is followed by `git diff --exit-code`: generated interfaces are
reviewed and committed, and a clean diff proves they match the sources.

## End-to-end fixture check

```text
moon run --target native cmd/fastq_qc -- fixtures/basic.fastq \
  --phred-offset 33 --adapter-file fixtures/adapters.txt \
  --json _build/report.json --html _build/report.html
moon run --target native cmd/fastq_qc -- fixtures/basic.fastq.gz \
  --phred-offset 33 --json _build/report-gzip.json
```

## Scope and known limitations

- FASTQ is currently the four-line record form; multiline records are rejected.
- DNA validation accepts `A`, `C`, `G`, `T`, and `N` case-insensitively.
- Phred+33 and Phred+64 are supported; ambiguous ranges require an explicit
  `--phred-offset`.
- Adapter matching is exact substring matching in supplied order.
- Duplicate grouping is case-normalized and keeps first-seen order.
- Filtering and trimming are extension points outside the first report contract.
