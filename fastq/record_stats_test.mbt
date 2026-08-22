///|
test "record statistics cover GC N and emptiness" {
  let read = Record::new(name="r", sequence="ACGN", quality="IIII")
  assert_eq(read.base_count(), 4)
  assert_eq(read.gc_percent(), 50)
  assert_eq(read.n_percent(), 25)
  assert_false(read.is_empty())
  assert_true(Record::new(name="e", sequence="", quality="").is_empty())
}

///|
test "record percentages handle one-base and all-N reads" {
  assert_eq(Record::new(name="a", sequence="G", quality="I").gc_percent(), 100)
  assert_eq(Record::new(name="n", sequence="NN", quality="II").n_percent(), 100)
}
