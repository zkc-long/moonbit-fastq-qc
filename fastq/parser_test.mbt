///|
test "parses two valid FASTQ records" {
  let records = parse_records(
    "@read-1\nACGT\n+\nIIII\n@read-2\nNN\n+read-2\n!!\n",
  )
  inspect(records.length(), content="2")
  inspect(records[0].name, content="read-1")
  inspect(records[1].sequence, content="NN")
}

///|
test "accepts Windows CRLF input" {
  let records = parse_records("@read-1\r\nACGT\r\n+\r\nIIII\r\n")
  inspect(records.length(), content="1")
  inspect(records[0].sequence, content="ACGT")
}

///|
test "rejects a header without at sign" {
  try parse_records("read-1\nAC\n+\nII\n") catch {
    ParseError::InvalidHeader(record~, ..) => inspect(record, content="1")
    _ => fail("expected InvalidHeader")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "rejects a separator without plus sign" {
  try parse_records("@read-1\nAC\nseparator\nII\n") catch {
    ParseError::InvalidSeparator(record~, ..) => inspect(record, content="1")
    _ => fail("expected InvalidSeparator")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "rejects an unequal quality length" {
  try parse_records("@read-1\nACG\n+\nII\n") catch {
    ParseError::LengthMismatch(record~, sequence_length~, quality_length~) => {
      inspect(record, content="1")
      inspect(sequence_length, content="3")
      inspect(quality_length, content="2")
    }
    _ => fail("expected LengthMismatch")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "rejects an invalid base" {
  try parse_records("@read-1\nACX\n+\nIII\n") catch {
    ParseError::InvalidBase(record=_, base~) => inspect(base, content="X")
    _ => fail("expected InvalidBase")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "rejects incomplete records" {
  try parse_records("@read-1\nAC\n+\n") catch {
    ParseError::IncompleteRecord(record~) => inspect(record, content="1")
    _ => fail("expected IncompleteRecord")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}
