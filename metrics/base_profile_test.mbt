///|
test "computes canonical base composition percentages" {
  let records = [
    @fastq.Record::new(name="a", sequence="AACCGGTN", quality="IIIIIIII"),
  ]
  let profile = base_profile(records)
  assert_eq(profile.total_bases(), 8)
  assert_eq(profile.a(), 2)
  assert_eq(profile.c(), 2)
  assert_eq(profile.g(), 2)
  assert_eq(profile.t(), 1)
  assert_eq(profile.n(), 1)
  assert_eq(profile.gc_percent(), 50)
  assert_eq(profile.n_percent(), 12)
}

///|
test "base composition keeps empty input deterministic" {
  let profile = base_profile([])
  assert_eq(profile.total_bases(), 0)
  assert_eq(profile.gc_percent(), 0)
  assert_eq(profile.n_percent(), 0)
  assert_eq(profile.other(), 0)
}
