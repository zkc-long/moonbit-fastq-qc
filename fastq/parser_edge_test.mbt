///|
test "empty input produces no records" {
  assert_eq(parse_records("").length(), 0)
}

///|
test "one record without trailing newline is valid" {
  let records = parse_records("@r\nAC\n+\nII")
  assert_eq(records.length(), 1)
  assert_eq(records[0].name(), "r")
}

///|
test "multiple trailing newlines expose incomplete trailing data" {
  try parse_records("@r\nA\n+\nI\n\n") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 2)
    _ => fail("expected incomplete trailing record")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "header metadata is preserved" {
  let records = parse_records("@r instrument=flowcell lane=1\nA\n+\nI\n")
  assert_eq(records[0].name(), "r instrument=flowcell lane=1")
}

///|
test "plus metadata is accepted" {
  let records = parse_records("@r\nAC\n+r\nII\n")
  assert_eq(records[0].sequence(), "AC")
}

///|
test "lowercase canonical bases are accepted" {
  let records = parse_records("@r\nacgtn\n+\nIIIII\n")
  assert_eq(records[0].sequence(), "acgtn")
}

///|
test "all canonical bases are accepted" {
  let records = parse_records("@r\nACGTN\n+\nIIIII\n")
  assert_eq(records[0].sequence(), "ACGTN")
}

///|
test "empty sequence and quality are accepted" {
  let records = parse_records("@r\n\n+\n\n")
  assert_eq(records.length(), 1)
  assert_true(records[0].is_empty())
}

///|
test "blank input line is incomplete" {
  try parse_records("\n") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 1)
    _ => fail("expected incomplete record")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "missing quality line reports record number" {
  try parse_records("@r\nAC\n+\n") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 1)
    _ => fail("expected incomplete record")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "second record error reports second number" {
  try parse_records("@a\nA\n+\nI\n@b\nC\nwrong\nI\n") catch {
    ParseError::InvalidSeparator(record~, ..) => assert_eq(record, 2)
    _ => fail("expected second-record separator error")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "quality may contain punctuation below letter range" {
  let records = parse_records("@r\nAC\n+\n!!\n")
  assert_eq(records[0].quality(), "!!")
}

///|
test "CRLF is normalized for every line" {
  let records = parse_records("@r x\r\nACGT\r\n+ x\r\nIIII\r\n")
  assert_eq(records[0].name(), "r x")
  assert_eq(records[0].quality(), "IIII")
}

///|
test "extra data after complete records is rejected" {
  try parse_records("@r\nA\n+\nI\ntrailing\n") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 2)
    _ => fail("expected trailing header error")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "records retain input order" {
  let records = parse_records("@first\nA\n+\nI\n@second\nC\n+\nI\n")
  assert_eq(records[0].name(), "first")
  assert_eq(records[1].name(), "second")
}

///|
test "long sequence is parsed without truncation" {
  let sequence = "ACGTACGTACGTACGTACGTACGTACGTACGT"
  let records = parse_records(
    "@long\n" + sequence + "\n+\nIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIII\n",
  )
  assert_eq(records[0].sequence().length(), 32)
  assert_eq(records[0].base_count(), 32)
}

///|
test "quality mismatch reports both lengths" {
  try parse_records("@r\nACGT\n+\nIII\n") catch {
    ParseError::LengthMismatch(record~, sequence_length~, quality_length~) => {
      assert_eq(record, 1)
      assert_eq(sequence_length, 4)
      assert_eq(quality_length, 3)
    }
    _ => fail("expected length mismatch")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "invalid symbol reports exact character" {
  try parse_records("@r\nACU\n+\nIII\n") catch {
    ParseError::InvalidBase(record~, base~) => {
      assert_eq(record, 1)
      assert_eq(base, 'U')
    }
    _ => fail("expected invalid base")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "header at sign is removed from public name" {
  let records = parse_records("@@literal\nA\n+\nI\n")
  assert_eq(records[0].name(), "@literal")
}

///|
test "separator may be a bare plus" {
  let records = parse_records("@r\nT\n+\nI\n")
  assert_eq(records[0].sequence(), "T")
}

///|
test "tabs in header remain data" {
  let records = parse_records("@r\tcomment\nC\n+\nI\n")
  assert_eq(records[0].name(), "r\tcomment")
}

///|
test "quality spaces are preserved when lengths match" {
  let records = parse_records("@r\nAC\n+\n  \n")
  assert_eq(records[0].quality(), "  ")
}

///|
test "sequence whitespace is invalid" {
  try parse_records("@r\nA \n+\nII\n") catch {
    ParseError::InvalidBase(record~, base~) => {
      assert_eq(record, 1)
      assert_eq(base, ' ')
    }
    _ => fail("expected whitespace base error")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "empty input with newline is incomplete" {
  try parse_records("\n") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 1)
    _ => fail("expected incomplete record")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "three records preserve all names" {
  let records = parse_records("@a\nA\n+\nI\n@b\nC\n+\nI\n@c\nG\n+\nI\n")
  assert_eq(records.length(), 3)
  assert_eq(records[0].name(), "a")
  assert_eq(records[1].name(), "b")
  assert_eq(records[2].name(), "c")
}

///|
test "mixed case sequence is retained" {
  let records = parse_records("@r\nAaCcGgTtNn\n+\nIIIIIIIIII\n")
  assert_eq(records[0].sequence(), "AaCcGgTtNn")
  assert_eq(records[0].gc_percent(), 40)
}

///|
test "many Ns are accepted structurally" {
  let records = parse_records("@r\nNNNN\n+\n!!!!\n")
  assert_eq(records[0].n_percent(), 100)
  assert_eq(records[0].quality(), "!!!!")
}

///|
test "header-only record still needs three lines" {
  try parse_records("@r") catch {
    ParseError::IncompleteRecord(record~) => assert_eq(record, 1)
    _ => fail("expected incomplete record")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}

///|
test "separator without header is still header error" {
  try parse_records("r\nA\n+\nI\n") catch {
    ParseError::InvalidHeader(record~, header~) => {
      assert_eq(record, 1)
      assert_eq(header, "r")
    }
    _ => fail("expected header error")
  } noraise {
    _ => fail("expected parsing to fail")
  }
}
