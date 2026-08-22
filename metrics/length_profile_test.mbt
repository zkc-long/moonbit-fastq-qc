///|
test "computes sorted length profile statistics" {
  let reads = [
    @fastq.Record::new(name="a", sequence="AA", quality="II"),
    @fastq.Record::new(name="b", sequence="AAAA", quality="IIII"),
    @fastq.Record::new(name="c", sequence="AAAAAA", quality="IIIIII"),
    @fastq.Record::new(name="d", sequence="AAAAAAAA", quality="IIIIIIII"),
  ]
  let profile = length_profile(reads)
  assert_eq(profile.reads(), 4)
  assert_eq(profile.minimum(), 2)
  assert_eq(profile.maximum(), 8)
  assert_eq(profile.mean(), 5)
  assert_eq(profile.median(), 5)
  assert_eq(profile.percentile(0), 2)
  assert_eq(profile.percentile(100), 8)
}

///|
test "handles empty length profile and out of range percentile" {
  let profile = length_profile([])
  assert_eq(profile.reads(), 0)
  assert_eq(profile.minimum(), 0)
  assert_eq(profile.percentile(-1), 0)
  assert_eq(profile.percentile(101), 0)
}
