///|
test "filters by inclusive length boundaries" {
  let record = @fastq.Record::new(name="r", sequence="ACGT", quality="IIII")
  let config = @pipeline.FilterConfig::new(
    min_length=Some(4),
    max_length=Some(4),
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  let result = @pipeline.apply_filters(record, config)
  assert_true(result is @pipeline.Keep(_))
  let rejected = @pipeline.apply_filters(
    record,
    @pipeline.FilterConfig::new(
      min_length=Some(5),
      max_length=Some(4),
      min_mean_quality=None,
      max_n_count=None,
      max_n_ratio_percent=None,
    ),
  )
  assert_true(rejected is @pipeline.Drop(_))
}

///|
test "rejects N count and ratio independently" {
  let record = @fastq.Record::new(name="r", sequence="ANNN", quality="IIII")
  let by_count = @pipeline.apply_filters(
    record,
    @pipeline.FilterConfig::new(
      min_length=None,
      max_length=None,
      min_mean_quality=None,
      max_n_count=Some(2),
      max_n_ratio_percent=None,
    ),
  )
  assert_true(by_count is @pipeline.Drop(_))
  let by_ratio = @pipeline.apply_filters(
    record,
    @pipeline.FilterConfig::new(
      min_length=None,
      max_length=None,
      min_mean_quality=None,
      max_n_count=None,
      max_n_ratio_percent=Some(50),
    ),
  )
  assert_true(by_ratio is @pipeline.Drop(_))
}

///|
test "trims adapter and preserves matching quality" {
  let record = @fastq.Record::new(
    name="r",
    sequence="ACGTADAPTER",
    quality="IIIIIIIIIII",
  )
  let result = @pipeline.trim_record(
    record,
    @pipeline.TrimConfig::new(
      left_adapter=Some("ADAPTER"),
      right_adapter=None,
      fixed_left=0,
      fixed_right=0,
      low_quality_tail=None,
    ),
  )
  assert_true(result is @pipeline.Trimmed(_))
  match result {
    @pipeline.Trimmed(trimmed) => assert_eq(trimmed.sequence(), "ACGT")
    _ => fail("expected trimmed record")
  }
}

///|
test "pipeline counts first drop reason and keeps deterministic order" {
  let records = [
    @fastq.Record::new(name="a", sequence="AAAA", quality="IIII"),
    @fastq.Record::new(name="b", sequence="NNNN", quality="!!!!"),
  ]
  let filters = @pipeline.FilterConfig::new(
    min_length=Some(4),
    max_length=None,
    min_mean_quality=None,
    max_n_count=Some(1),
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(records[0], filters) is @pipeline.Keep(_))
  let result = @pipeline.process_records(
    records,
    @pipeline.PipelineConfig::new(filters~, trim=None),
  )
  assert_eq(result.stats().kept_reads(), 1)
  assert_eq(result.kept_count(), 1)
  assert_eq(result.stats().dropped_n_count(), 1)
}

///|
test "fixed trimming and low quality tail trimming are independent" {
  let record = @fastq.Record::new(name="r", sequence="AACCGG", quality="IIII!!")
  let fixed = @pipeline.trim_record(
    record,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=1,
      fixed_right=1,
      low_quality_tail=None,
    ),
  )
  match fixed {
    @pipeline.Trimmed(value) => assert_eq(value.sequence(), "ACCG")
    _ => fail("fixed trimming should change the record")
  }
  let tail = @pipeline.trim_record(
    record,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=0,
      fixed_right=0,
      low_quality_tail=Some(10),
    ),
  )
  match tail {
    @pipeline.Trimmed(value) => assert_eq(value.sequence(), "AACC")
    _ => fail("tail trimming should remove low quality bases")
  }
}

///|
test "empty and all low quality reads remain representable" {
  let empty = @fastq.Record::new(name="empty", sequence="", quality="")
  let result = @pipeline.apply_filters(
    empty,
    @pipeline.FilterConfig::new(
      min_length=None,
      max_length=None,
      min_mean_quality=Some(1),
      max_n_count=None,
      max_n_ratio_percent=None,
    ),
  )
  assert_true(result is @pipeline.Drop(_))
  let low = @fastq.Record::new(name="low", sequence="AAAA", quality="!!!!")
  let rejected = @pipeline.apply_filters(
    low,
    @pipeline.FilterConfig::new(
      min_length=None,
      max_length=None,
      min_mean_quality=Some(1),
      max_n_count=None,
      max_n_ratio_percent=None,
    ),
  )
  assert_true(rejected is @pipeline.Drop(_))
}
