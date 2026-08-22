///|
test "parses adapter catalog comments and blank lines" {
  let catalog = parse_adapter_catalog(
    "# comment\nillumina=AGAT\n\npolyA=AAAA\r\n",
  ) catch {
    _ => panic()
  }
  assert_eq(catalog, [("illumina", "AGAT"), ("polyA", "AAAA")])
}

///|
test "rejects malformed and duplicate adapter entries" {
  try parse_adapter_catalog("broken") catch {
    error => assert_true(error is MalformedAdapter(_))
  } noraise {
    _ => panic()
  }
  try parse_adapter_catalog("a=AAAA\na=TTTT") catch {
    error => assert_true(error is DuplicateAdapter(..))
  } noraise {
    _ => panic()
  }
}

///|
test "rejects empty adapter values" {
  try parse_adapter_catalog("adapter=") catch {
    error => assert_true(error is MalformedAdapter(_))
  } noraise {
    _ => panic()
  }
}
