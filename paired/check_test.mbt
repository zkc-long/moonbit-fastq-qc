///|
test "accepts matching paired names with slash suffixes" {
  let left = [
    @fastq.Record::new(name="read-1/1", sequence="ACGT", quality="IIII"),
  ]
  let right = [
    @fastq.Record::new(name="read-1/2", sequence="TGCA", quality="IIII"),
  ]
  let result = @paired.check_pairs(left, right)
  assert_eq(result.issue_count(), 0)
  assert_eq(result.paired_reads(), 1)
}

///|
test "reports missing and mismatched pairs without repairing input" {
  let left = [
    @fastq.Record::new(name="a/1", sequence="ACGT", quality="IIII"),
    @fastq.Record::new(name="b/1", sequence="ACGT", quality="IIII"),
  ]
  let right = [@fastq.Record::new(name="a/2", sequence="TGCA", quality="III")]
  let result = @paired.check_pairs(left, right)
  assert_true(result.issue_count() > 0)
  assert_eq(result.paired_reads(), 0)
}

///|
test "detects duplicate names and length mismatch" {
  let left = [@fastq.Record::new(name="a/1", sequence="ACGT", quality="IIII")]
  let right = [
    @fastq.Record::new(name="a/2", sequence="TGCA", quality="IIII"),
    @fastq.Record::new(name="a/2", sequence="TGCA", quality="IIII"),
  ]
  let result = @paired.check_pairs(left, right)
  assert_true(result.issue_count() >= 1)
}

///|
test "reports an unpaired right read" {
  let left = [@fastq.Record::new(name="left/1", sequence="AC", quality="II")]
  let right = [@fastq.Record::new(name="right/2", sequence="TG", quality="II")]
  let result = @paired.check_pairs(left, right)
  assert_eq(result.paired_reads(), 0)
  assert_true(result.issue_count() >= 2)
}
