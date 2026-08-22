///|
test "summarizes each read quality independently" {
  let reads = [
    @fastq.Record::new(name="a", sequence="AA", quality="!I"),
    @fastq.Record::new(name="b", sequence="AAA", quality="555"),
  ]
  let summary = read_quality_summary(reads, phred_offset=33)
  assert_eq(summary.length(), 2)
  assert_eq(summary[0].mean(), 20)
  assert_eq(summary[0].minimum(), 0)
  assert_eq(summary[0].maximum(), 40)
  assert_eq(summary[1].mean(), 20)
}

///|
test "read quality summary handles empty reads" {
  let summary = read_quality_summary(
    [@fastq.Record::new(name="empty", sequence="", quality="")],
    phred_offset=33,
  )
  assert_eq(summary.length(), 1)
  assert_eq(summary[0].length(), 0)
  assert_eq(summary[0].mean(), 0)
}
