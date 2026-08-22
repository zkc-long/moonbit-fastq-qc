///|
test "profiles Q20 Q30 Q40 and quality extremes" {
  let records = [@fastq.Record::new(name="a", sequence="AAAA", quality="!5?I")]
  let profile = quality_profile(records, phred_offset=33)
  assert_eq(profile.total_bases(), 4)
  assert_eq(profile.zero_quality_bases(), 1)
  assert_eq(profile.q20_bases(), 3)
  assert_eq(profile.q30_bases(), 2)
  assert_eq(profile.q40_bases(), 1)
  assert_eq(profile.minimum(), 0)
  assert_eq(profile.maximum(), 40)
}

///|
test "profiles empty input without sentinel extrema" {
  let profile = quality_profile([], phred_offset=33)
  assert_eq(profile.total_bases(), 0)
  assert_eq(profile.minimum(), 0)
  assert_eq(profile.maximum(), 0)
  assert_eq(profile.mean(), 0)
}

///|
test "retains deterministic quality histogram bins" {
  let records = [
    @fastq.Record::new(name="a", sequence="AAAA", quality="!!!!"),
    @fastq.Record::new(name="b", sequence="CCCC", quality="IIII"),
  ]
  let profile = quality_profile(records, phred_offset=33)
  assert_eq(profile.histogram_at(0), 4)
  assert_eq(profile.histogram_at(40), 4)
  assert_eq(profile.histogram_at(41), 0)
}
