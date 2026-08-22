///|
test "counts deterministic canonical k-mers" {
  let reads = [
    @fastq.Record::new(name="a", sequence="ACGT", quality="IIII"),
    @fastq.Record::new(name="b", sequence="ACGA", quality="IIII"),
  ]
  let profile = kmer_profile(reads, k=2, limit=3)
  assert_eq(profile.k(), 2)
  assert_eq(profile.total_kmers(), 6)
  assert_eq(profile.unique_kmers(), 4)
  assert_eq(profile.top().length(), 3)
  assert_eq(profile.top()[0], ("AC", 2))
  assert_eq(profile.count("ac"), 2)
  assert_eq(profile.count("TT"), 0)
  assert_eq(profile.percent("AC"), 33)
}

///|
test "handles invalid k and short reads" {
  let reads = [@fastq.Record::new(name="a", sequence="A", quality="I")]
  let profile = kmer_profile(reads, k=0, limit=10)
  assert_eq(profile.total_kmers(), 0)
  assert_eq(profile.unique_kmers(), 0)
  let short = kmer_profile(reads, k=2, limit=10)
  assert_eq(short.total_kmers(), 0)
}
