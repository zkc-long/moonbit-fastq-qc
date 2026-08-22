///|
test "scores homopolymer and diverse reads differently" {
  let low = sequence_complexity("AAAAAAAA")
  let high = sequence_complexity("ACGTACGT")
  assert_eq(low.distinct_bases(), 1)
  assert_true(high.distinct_bases() > low.distinct_bases())
  assert_true(high.transitions() > low.transitions())
}

///|
test "handles empty and ambiguous sequences" {
  let empty = sequence_complexity("")
  assert_eq(empty.distinct_bases(), 0)
  assert_eq(empty.transitions(), 0)
  let ambiguous = sequence_complexity("NNNN")
  assert_eq(ambiguous.distinct_bases(), 1)
}
