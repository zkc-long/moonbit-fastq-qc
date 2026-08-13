///|
/// Parses newline-delimited FASTQ text into validated records.
pub fn parse_records(input : String) -> Array[Record] raise ParseError {
  let lines = input
    .split("\n")
    .map(fn(line) { line.to_owned().replace_all(old="\r", new="") })
    .collect()
  let usable_count = if lines.length() > 0 && lines[lines.length() - 1] == "" {
    lines.length() - 1
  } else {
    lines.length()
  }
  let records : Array[Record] = []
  for index = 0; index < usable_count; index = index + 4 {
    let record_number = index / 4 + 1
    guard index + 3 < usable_count else {
      raise ParseError::IncompleteRecord(record=record_number)
    }
    records.push(
      validate_record(
        record_number,
        lines[index],
        lines[index + 1],
        lines[index + 2],
        lines[index + 3],
      ),
    )
  }
  records
}
