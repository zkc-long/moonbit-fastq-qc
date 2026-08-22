///|
test "accepts a complete valid configuration" {
  let filters = @pipeline.FilterConfig::new(
    min_length=Some(4),
    max_length=Some(100),
    min_mean_quality=Some(20),
    max_n_count=Some(2),
    max_n_ratio_percent=Some(20),
  )
  let trim = @pipeline.TrimConfig::new(
    left_adapter=Some("ACGT"),
    right_adapter=None,
    fixed_left=1,
    fixed_right=2,
    low_quality_tail=Some(10),
  )
  assert_true(
    @pipeline.validate_config(
      @pipeline.PipelineConfig::new(filters~, trim=Some(trim)),
    )
    is @pipeline.Valid,
  )
}

///|
test "rejects inverted and out of range thresholds" {
  let inverted = @pipeline.FilterConfig::new(
    min_length=Some(20),
    max_length=Some(10),
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(
    @pipeline.validate_config(
      @pipeline.PipelineConfig::new(filters=inverted, trim=None),
    )
    is @pipeline.Invalid(_),
  )
  let ratio = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=Some(101),
  )
  assert_true(
    @pipeline.validate_config(
      @pipeline.PipelineConfig::new(filters=ratio, trim=None),
    )
    is @pipeline.Invalid(_),
  )
}

///|
test "rejects empty adapters and negative construction values" {
  let trim = @pipeline.TrimConfig::new(
    left_adapter=Some(""),
    right_adapter=None,
    fixed_left=-1,
    fixed_right=0,
    low_quality_tail=Some(-1),
  )
  let filters = @pipeline.FilterConfig::new(
    min_length=None,
    max_length=None,
    min_mean_quality=None,
    max_n_count=None,
    max_n_ratio_percent=None,
  )
  assert_true(
    @pipeline.validate_config(
      @pipeline.PipelineConfig::new(filters~, trim=Some(trim)),
    )
    is @pipeline.Invalid(_),
  )
}
