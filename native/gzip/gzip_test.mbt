///|
test "reports a contextual error for a missing gzip input" {
  try read_gzip_text("fixtures/does-not-exist.fastq.gz") catch {
    GzipError::ReadFailed(path~, status~) => {
      inspect(path, content="fixtures/does-not-exist.fastq.gz")
      assert_true(status < 0)
    }
  } noraise {
    _ => fail("expected gzip reader to fail")
  }
}

///|
test "decodes the synthetic gzip fixture byte for byte" {
  let expected = "@synthetic-001\nACGTACGT\n+\nIIIIIIII\n@synthetic-002\nNNACGT\n+\n!!IIII\n@synthetic-003\nACGTACGT\n+\nHHHHHHHH\n@synthetic-004\nGATTACAGATCGGAAGAGC\n+\n5555555555555555555\n"
  let actual = read_gzip_text("fixtures/basic.fastq.gz")
  assert_eq(actual, expected)
}
