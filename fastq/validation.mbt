///|
fn is_dna_base(base : Char) -> Bool {
  match base {
    'A' | 'C' | 'G' | 'T' | 'N' | 'a' | 'c' | 'g' | 't' | 'n' => true
    _ => false
  }
}

///|
fn validate_record(
  record_number : Int,
  header : String,
  sequence : String,
  separator : String,
  quality : String,
) -> Record raise ParseError {
  guard header.has_prefix("@") else {
    raise ParseError::InvalidHeader(record=record_number, header~)
  }
  guard separator.has_prefix("+") else {
    raise ParseError::InvalidSeparator(record=record_number, separator~)
  }
  guard sequence.length() == quality.length() else {
    raise ParseError::LengthMismatch(
      record=record_number,
      sequence_length=sequence.length(),
      quality_length=quality.length(),
    )
  }
  for base in sequence {
    guard is_dna_base(base) else {
      raise ParseError::InvalidBase(record=record_number, base~)
    }
  }
  { name: header.sub(start=1).to_owned(), sequence, quality }
}
