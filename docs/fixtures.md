# Fixture provenance

`fixtures/basic.fastq` is hand-authored synthetic text containing four reads.
It exercises varied lengths, Phred+33 quality characters, two ambiguous bases,
one duplicate sequence, and an Illumina adapter suffix. It contains no patient,
clinical, or production sequencing data.

`fixtures/basic.fastq.gz` is generated from those exact bytes by
`scripts/generate_fixture_gzip.ps1`. Native tests decode it byte-for-byte.

Fixture hashes are documented in [fixtures/README.md](../fixtures/README.md) so
a maintainer can detect accidental changes before updating snapshots.
