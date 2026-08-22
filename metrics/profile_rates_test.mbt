///|
test "quality profile exposes threshold rates" {
  let profile = quality_profile(
    [@fastq.Record::new(name="a", sequence="AAAA", quality="!5?I")],
    phred_offset=33,
  )
  assert_eq(profile.q20_percent(), 75)
  assert_eq(profile.q30_percent(), 50)
  assert_eq(profile.q40_percent(), 25)
  assert_eq(profile.zero_percent(), 25)
}
