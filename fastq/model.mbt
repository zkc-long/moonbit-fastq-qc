///|
/// A validated four-line FASTQ record.
pub struct Record {
  name : String
  sequence : String
  quality : String
} derive(Debug, Eq)

///|
/// A structural or content error encountered while reading a FASTQ record.
pub(all) suberror ParseError {
  InvalidHeader(record~ : Int, header~ : String)
  InvalidSeparator(record~ : Int, separator~ : String)
  LengthMismatch(record~ : Int, sequence_length~ : Int, quality_length~ : Int)
  InvalidBase(record~ : Int, base~ : Char)
  IncompleteRecord(record~ : Int)
} derive(Debug, Eq)
