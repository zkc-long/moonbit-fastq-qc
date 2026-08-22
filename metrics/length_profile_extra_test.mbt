///|
test "length profile exposes exact bucket counts" {
  let reads = [
    @fastq.Record::new(name="a", sequence="AA", quality="II"),
    @fastq.Record::new(name="b", sequence="AA", quality="II"),
    @fastq.Record::new(name="c", sequence="AAAA", quality="IIII"),
  ]
  let profile = length_profile(reads)
  assert_eq(profile.count_at(2), 2)
  assert_eq(profile.count_at(4), 1)
  assert_eq(profile.count_at(3), 0)
}
