///|
pub enum PairIssue {
  MissingLeft(name~ : String)
  MissingRight(name~ : String)
  DuplicateLeft(name~ : String)
  DuplicateRight(name~ : String)
  LengthMismatch(name~ : String, left~ : Int, right~ : Int)
} derive(Debug, Eq)

///|
pub struct PairSummary {
  paired_reads : Int
  issues : Array[PairIssue]
} derive(Debug, Eq)

///|
pub fn PairSummary::issue_count(self : PairSummary) -> Int {
  self.issues.length()
}

///|
pub fn PairSummary::paired_reads(self : PairSummary) -> Int {
  self.paired_reads
}
