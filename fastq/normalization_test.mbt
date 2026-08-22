///|
test "normalizes common FASTQ name conventions" {
  assert_eq(normalize_name("read-1/1"), "read-1")
  assert_eq(normalize_name("read-1/2"), "read-1")
  assert_eq(normalize_name("read-2 1:N:0:1"), "read-2")
  assert_eq(normalize_name("plain"), "plain")
  assert_eq(pair_side("read/1"), Some(1))
  assert_eq(pair_side("read/2"), Some(2))
  assert_eq(pair_side("plain"), None)
}

///|
test "counts bases without treating ambiguous symbols as canonical" {
  let counts = base_counts("AaCcGgTtNnX")
  assert_eq(counts.a, 2)
  assert_eq(counts.c, 2)
  assert_eq(counts.g, 2)
  assert_eq(counts.t, 2)
  assert_eq(counts.n, 2)
  assert_eq(counts.other, 1)
}

///|
test "detects quality bounds from a record collection" {
  let records = [
    @fastq.Record::new(name="a", sequence="AA", quality="!I"),
    @fastq.Record::new(name="b", sequence="AA", quality="5I"),
  ]
  let bounds = quality_bounds(records, phred_offset=33)
  assert_eq(bounds.minimum, 0)
  assert_eq(bounds.maximum, 40)
  assert_eq(bounds.total, 4)
}
