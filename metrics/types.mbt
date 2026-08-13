///|
/// Deterministic quality-control metrics computed from FASTQ records.
pub struct Summary {
  total_reads : Int
  total_bases : Int
  min_length : Int
  max_length : Int
  mean_length : Int
  gc_bases : Int
  n_bases : Int
  mean_quality_by_position : Array[Int]
  length_histogram : Array[(Int, Int)]
} derive(Debug, Eq)

///|
fn empty_summary() -> Summary {
  {
    total_reads: 0,
    total_bases: 0,
    min_length: 0,
    max_length: 0,
    mean_length: 0,
    gc_bases: 0,
    n_bases: 0,
    mean_quality_by_position: [],
    length_histogram: [],
  }
}

///|
/// Constructs a summary for adapters that already own their aggregation.
pub fn make_summary(
  total_reads~ : Int,
  total_bases~ : Int,
  min_length~ : Int,
  max_length~ : Int,
  mean_length~ : Int,
  gc_bases~ : Int,
  n_bases~ : Int,
  mean_quality_by_position~ : Array[Int],
  length_histogram~ : Array[(Int, Int)],
) -> Summary {
  {
    total_reads,
    total_bases,
    min_length,
    max_length,
    mean_length,
    gc_bases,
    n_bases,
    mean_quality_by_position,
    length_histogram,
  }
}
