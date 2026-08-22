///|
test "minimum length zero keeps empty" {
  let r = @fastq.Record::new(name="a", sequence="", quality="")
  let c = @pipeline.FilterConfig::new(
    min_length=Some(0),
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Keep(_))
}

///|
test "minimum length one rejects empty" {
  let r = @fastq.Record::new(name="a", sequence="", quality="")
  let c = @pipeline.FilterConfig::new(
    min_length=Some(1),
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Drop(_))
}

///|
test "maximum length includes exact boundary" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="II")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=Some(2),
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Keep(_))
}

///|
test "maximum length rejects one over boundary" {
  let r = @fastq.Record::new(name="a", sequence="AAA", quality="III")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=Some(2),
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Drop(_))
}

///|
test "zero N limit keeps canonical read" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="II")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=Some(0),
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Keep(_))
}

///|
test "zero N limit rejects one ambiguous base" {
  let r = @fastq.Record::new(name="a", sequence="AN", quality="II")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=Some(0),
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Drop(_))
}

///|
test "N ratio hundred accepts all N" {
  let r = @fastq.Record::new(name="a", sequence="NN", quality="II")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=Some(100),
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Keep(_))
}

///|
test "N ratio ninety nine rejects all N" {
  let r = @fastq.Record::new(name="a", sequence="NN", quality="II")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=Some(99),
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Drop(_))
}

///|
test "quality threshold includes exact mean" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="55")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=Some(20),
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Keep(_))
}

///|
test "quality threshold rejects one below mean" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="!I")
  let c = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=Some(21),
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(@pipeline.apply_filters(r, c) is @pipeline.Drop(_))
}

///|
test "adapter absent leaves sequence unchanged" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="II")
  let d = @pipeline.trim_record(
    r,
    @pipeline.TrimConfig::new(
      left_adapter=Some("GG"),
      right_adapter=None,
      fixed_left=0,
      fixed_right=0,
      low_quality_tail=None,
    ),
  )
  assert_true(d is @pipeline.Unchanged(_))
}

///|
test "fixed left equal length creates empty sequence" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="II")
  let d = @pipeline.trim_record(
    r,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=2,
      fixed_right=0,
      low_quality_tail=None,
    ),
  )
  match d {
    @pipeline.Trimmed(v) => assert_eq(v.sequence(), "")
    _ => fail("expected trim")
  }
}

///|
test "fixed right equal length creates empty sequence" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="II")
  let d = @pipeline.trim_record(
    r,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=0,
      fixed_right=2,
      low_quality_tail=None,
    ),
  )
  match d {
    @pipeline.Trimmed(v) => assert_eq(v.sequence(), "")
    _ => fail("expected trim")
  }
}

///|
test "tail threshold keeps exact quality" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="55")
  let d = @pipeline.trim_record(
    r,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=0,
      fixed_right=0,
      low_quality_tail=Some(20),
    ),
  )
  assert_true(d is @pipeline.Unchanged(_))
}

///|
test "tail threshold removes below quality" {
  let r = @fastq.Record::new(name="a", sequence="AA", quality="5!")
  let d = @pipeline.trim_record(
    r,
    @pipeline.TrimConfig::new(
      left_adapter=None,
      right_adapter=None,
      fixed_left=0,
      fixed_right=0,
      low_quality_tail=Some(20),
    ),
  )
  assert_true(d is @pipeline.Trimmed(_))
}
