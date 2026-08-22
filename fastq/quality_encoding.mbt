///|
pub enum QualityEncoding {
  Empty
  Phred33
  Phred64
  Ambiguous
  Conflicting
} derive(Debug, Eq)

///|
pub fn QualityEncoding::label(self : QualityEncoding) -> String {
  match self {
    Empty => "empty"
    Phred33 => "phred+33"
    Phred64 => "phred+64"
    Ambiguous => "ambiguous"
    Conflicting => "conflicting"
  }
}

///|
pub fn classify_quality_encoding(
  qualities : Array[String],
  allowed_offsets~ : Array[Int],
) -> QualityEncoding {
  if qualities.is_empty() {
    return Empty
  }
  let mut minimum = 127
  let mut maximum = 0
  for quality in qualities {
    for char in quality {
      if char.to_int() < minimum {
        minimum = char.to_int()
      }
      if char.to_int() > maximum {
        maximum = char.to_int()
      }
    }
  }
  let allow33 = allowed_offsets.contains(33)
  let allow64 = allowed_offsets.contains(64)
  if allow33 && !allow64 {
    Phred33
  } else if allow64 && !allow33 {
    Phred64
  } else if minimum < 59 && maximum > 74 {
    Conflicting
  } else if minimum < 59 {
    Phred33
  } else if maximum > 74 {
    Phred64
  } else {
    Ambiguous
  }
}
