# moonbit-fastq-qc

`moonbit-fastq-qc` is a MoonBit Native quality-control tool for FASTQ and
FASTQ.GZ sequencing reads. It will provide reproducible JSON and standalone
HTML reports covering read length, Phred quality, GC, ambiguous bases, adapter
hits, and duplicate sequences.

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

The command-line interface and report examples will be documented as they are
implemented.
