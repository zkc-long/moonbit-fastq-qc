///|
test "traces kept and rejected records in input order" {
  let records = [
    @fastq.Record::new(name="keep", sequence="AAAA", quality="IIII"),
    @fastq.Record::new(name="short", sequence="AA", quality="II"),
    @fastq.Record::new(name="n-heavy", sequence="NNNN", quality="IIII"),
  ]
  let config = @pipeline.FilterConfig::new(
    min_length=Some(4),
    max_length=None,
    min_mean_quality=None,
    max_n_count=Some(1),
    max_n_ratio_percent=None,
  )
  let trace = trace_filters(records, config)
  assert_eq(trace.length(), 3)
  assert_eq(trace[0], ("keep", "kept"))
  assert_eq(trace[1], ("short", "length"))
  assert_eq(trace[2], ("n-heavy", "n_count"))
}

///|
test "trace returns empty for empty input" {
  let config = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_eq(trace_filters([], config), [])
}
