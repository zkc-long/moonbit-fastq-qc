///|
test "empty stats percentages are zero" {
  let s = @pipeline.TransformStats::new(
    input_reads=0,
    kept_reads=0,
    trimmed_reads=0,
    dropped_low_quality=0,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 0)
  assert_eq(s.kept_percent(), 0)
  assert_eq(s.dropped_percent(), 0)
  assert_true(s.is_lossless())
  assert_true(s.is_consistent())
}

///|
test "lossless stats are identified" {
  let s = @pipeline.TransformStats::new(
    input_reads=4,
    kept_reads=4,
    trimmed_reads=1,
    dropped_low_quality=0,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 0)
  assert_eq(s.kept_percent(), 100)
  assert_eq(s.dropped_percent(), 0)
  assert_true(s.is_lossless())
  assert_true(s.is_consistent())
}

///|
test "mixed drop reasons are aggregated" {
  let s = @pipeline.TransformStats::new(
    input_reads=10,
    kept_reads=5,
    trimmed_reads=2,
    dropped_low_quality=1,
    dropped_length=2,
    dropped_n_count=1,
    dropped_n_ratio=1,
  )
  assert_eq(s.dropped_reads(), 5)
  assert_eq(s.kept_percent(), 50)
  assert_eq(s.dropped_percent(), 50)
  assert_true(!s.is_lossless())
  assert_true(s.is_consistent())
}

///|
test "inconsistent counters are detectable" {
  let s = @pipeline.TransformStats::new(
    input_reads=3,
    kept_reads=3,
    trimmed_reads=0,
    dropped_low_quality=1,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 1)
  assert_true(!s.is_consistent())
}

///|
test "fractional percentages truncate deterministically" {
  let s = @pipeline.TransformStats::new(
    input_reads=3,
    kept_reads=2,
    trimmed_reads=0,
    dropped_low_quality=1,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.kept_percent(), 66)
  assert_eq(s.dropped_percent(), 33)
  assert_true(s.is_consistent())
}

///|
test "only low quality drops are counted" {
  let s = @pipeline.TransformStats::new(
    input_reads=8,
    kept_reads=6,
    trimmed_reads=0,
    dropped_low_quality=2,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 2)
  assert_eq(s.dropped_percent(), 25)
  assert_true(s.is_consistent())
}

///|
test "only length drops are counted" {
  let s = @pipeline.TransformStats::new(
    input_reads=5,
    kept_reads=4,
    trimmed_reads=0,
    dropped_low_quality=0,
    dropped_length=1,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 1)
  assert_eq(s.kept_percent(), 80)
  assert_true(s.is_consistent())
}

///|
test "trimmed reads do not count as drops" {
  let s = @pipeline.TransformStats::new(
    input_reads=2,
    kept_reads=2,
    trimmed_reads=2,
    dropped_low_quality=0,
    dropped_length=0,
    dropped_n_count=0,
    dropped_n_ratio=0,
  )
  assert_eq(s.dropped_reads(), 0)
  assert_true(s.is_lossless())
}

///|
test "zero kept reads report complete rejection" {
  let s = @pipeline.TransformStats::new(
    input_reads=4,
    kept_reads=0,
    trimmed_reads=0,
    dropped_low_quality=0,
    dropped_length=2,
    dropped_n_count=1,
    dropped_n_ratio=1,
  )
  assert_eq(s.dropped_reads(), 4)
  assert_eq(s.kept_percent(), 0)
  assert_eq(s.dropped_percent(), 100)
  assert_true(s.is_consistent())
}

///|
test "all drop categories can coexist" {
  let s = @pipeline.TransformStats::new(
    input_reads=9,
    kept_reads=5,
    trimmed_reads=1,
    dropped_low_quality=1,
    dropped_length=1,
    dropped_n_count=1,
    dropped_n_ratio=1,
  )
  assert_eq(s.dropped_reads(), 4)
  assert_eq(s.kept_percent(), 55)
  assert_eq(s.dropped_percent(), 44)
  assert_true(s.is_consistent())
}
