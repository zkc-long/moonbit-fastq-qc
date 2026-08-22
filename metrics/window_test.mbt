///|
test "finds low quality windows with one based coordinates" {
  let records = [
    @fastq.Record::new(name="a", sequence="AAAAAAAA", quality="IIII!!!!"),
  ]
  let windows = low_quality_windows(
    records,
    window=4,
    minimum_mean=20,
    phred_offset=33,
  )
  assert_eq(windows, [(4, 7), (5, 8)])
}

///|
test "returns no windows for invalid or short windows" {
  let records = [@fastq.Record::new(name="a", sequence="AAA", quality="III")]
  assert_eq(
    low_quality_windows(records, window=0, minimum_mean=20, phred_offset=33),
    [],
  )
  assert_eq(
    low_quality_windows(records, window=4, minimum_mean=20, phred_offset=33),
    [],
  )
}
