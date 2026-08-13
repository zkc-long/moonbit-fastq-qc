///|
/// Returns the Phred offset only when the observed range rules out the other
/// supported encoding. Ambiguous ranges require an explicit CLI option.
pub fn detect_phred_offset(quality : String) -> Int? {
  if quality.is_empty() {
    None
  } else {
    let mut minimum = 127
    let mut maximum = 0
    for char in quality {
      let code = char.to_int()
      if code < minimum {
        minimum = code
      }
      if code > maximum {
        maximum = code
      }
    }
    if minimum < 59 {
      Some(33)
    } else if maximum > 74 {
      Some(64)
    } else {
      None
    }
  }
}
