///|
test "classifies quality strings into stable bins" {
  let bins = quality_bins("!5?I", phred_offset=33)
  assert_eq(bins.zero(), 1)
  assert_eq(bins.low(), 1)
  assert_eq(bins.q20(), 3)
  assert_eq(bins.q30(), 2)
  assert_eq(bins.q40(), 1)
}

///|
test "quality bins clamp invalid negative values to zero" {
  let bins = quality_bins("\u{1}", phred_offset=33)
  assert_eq(bins.zero(), 1)
  assert_eq(bins.total(), 1)
}
