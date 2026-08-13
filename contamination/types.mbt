///|
pub struct AdapterHit {
  name : String
  count : Int
  /// Zero-based location of the first exact match, or -1 when absent.
  first_position : Int
} derive(Debug, Eq)

///|
pub struct DuplicationSummary {
  total_reads : Int
  duplicate_reads : Int
  overrepresented : Array[(String, Int)]
} derive(Debug, Eq)

///|
/// Constructs duplication statistics for report adapters.
pub fn make_duplication_summary(
  total_reads~ : Int,
  duplicate_reads~ : Int,
  overrepresented~ : Array[(String, Int)],
) -> DuplicationSummary {
  { total_reads, duplicate_reads, overrepresented }
}
