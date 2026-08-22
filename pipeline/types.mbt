///|
pub struct FilterConfig {
  min_length : Int?
  max_length : Int?
  min_mean_quality : Int?
  max_n_count : Int?
  max_n_ratio_percent : Int?
} derive(Debug, Eq)

///|
pub struct TrimConfig {
  left_adapter : String?
  right_adapter : String?
  fixed_left : Int
  fixed_right : Int
  low_quality_tail : Int?
} derive(Debug, Eq)

///|
pub struct TransformStats {
  input_reads : Int
  kept_reads : Int
  trimmed_reads : Int
  dropped_low_quality : Int
  dropped_length : Int
  dropped_n_count : Int
  dropped_n_ratio : Int
} derive(Debug, Eq)

///|
pub enum FilterReason {
  LengthTooShort(actual~ : Int, minimum~ : Int)
  LengthTooLong(actual~ : Int, maximum~ : Int)
  MeanQualityTooLow(actual~ : Int, minimum~ : Int)
  NCountExceeded(actual~ : Int, maximum~ : Int)
  NRatioExceeded(actual~ : Int, maximum~ : Int)
} derive(Debug, Eq)

///|
pub enum FilterDecision {
  Keep(@fastq.Record)
  Drop(FilterReason)
} derive(Debug, Eq)

///|
pub enum TrimDecision {
  Unchanged(@fastq.Record)
  Trimmed(@fastq.Record)
} derive(Debug, Eq)

///|
pub struct PipelineResult {
  kept : Array[@fastq.Record]
  stats : TransformStats
} derive(Debug, Eq)

///|
pub fn FilterConfig::new(
  min_length~ : Int?,
  max_length~ : Int?,
  min_mean_quality~ : Int?,
  max_n_count~ : Int?,
  max_n_ratio_percent~ : Int?,
) -> FilterConfig {
  { min_length, max_length, min_mean_quality, max_n_count, max_n_ratio_percent }
}

///|
pub fn TrimConfig::new(
  left_adapter~ : String?,
  right_adapter~ : String?,
  fixed_left~ : Int,
  fixed_right~ : Int,
  low_quality_tail~ : Int?,
) -> TrimConfig {
  { left_adapter, right_adapter, fixed_left, fixed_right, low_quality_tail }
}

///|
pub fn PipelineConfig::new(
  filters~ : FilterConfig,
  trim~ : TrimConfig?,
) -> PipelineConfig {
  { filters, trim }
}

///|
pub fn PipelineResult::kept_count(self : PipelineResult) -> Int {
  self.kept.length()
}

///|
pub fn PipelineResult::stats(self : PipelineResult) -> TransformStats {
  self.stats
}

///|
pub fn PipelineResult::kept_records(
  self : PipelineResult,
) -> Array[@fastq.Record] {
  self.kept
}

///|
pub fn TransformStats::dropped_n_count(self : TransformStats) -> Int {
  self.dropped_n_count
}

///|
pub fn TransformStats::kept_reads(self : TransformStats) -> Int {
  self.kept_reads
}

///|
pub fn TransformStats::new(
  input_reads~ : Int,
  kept_reads~ : Int,
  trimmed_reads~ : Int,
  dropped_low_quality~ : Int,
  dropped_length~ : Int,
  dropped_n_count~ : Int,
  dropped_n_ratio~ : Int,
) -> TransformStats {
  {
    input_reads,
    kept_reads,
    trimmed_reads,
    dropped_low_quality,
    dropped_length,
    dropped_n_count,
    dropped_n_ratio,
  }
}

///|
pub fn TransformStats::input_reads(self : TransformStats) -> Int {
  self.input_reads
}

///|
pub fn TransformStats::trimmed_reads(self : TransformStats) -> Int {
  self.trimmed_reads
}

///|
pub fn TransformStats::dropped_low_quality(self : TransformStats) -> Int {
  self.dropped_low_quality
}

///|
pub fn TransformStats::dropped_length(self : TransformStats) -> Int {
  self.dropped_length
}

///|
pub fn TransformStats::dropped_n_ratio(self : TransformStats) -> Int {
  self.dropped_n_ratio
}

///|
/// Returns the number of reads that were rejected by any filter.
pub fn TransformStats::dropped_reads(self : TransformStats) -> Int {
  self.dropped_low_quality +
  self.dropped_length +
  self.dropped_n_count +
  self.dropped_n_ratio
}

///|
/// Returns the number of reads that survived filtering, including zero safely.
pub fn TransformStats::kept_percent(self : TransformStats) -> Int {
  if self.input_reads <= 0 {
    0
  } else {
    self.kept_reads * 100 / self.input_reads
  }
}

///|
/// Returns the number of reads rejected by filtering as a percentage.
pub fn TransformStats::dropped_percent(self : TransformStats) -> Int {
  if self.input_reads <= 0 {
    0
  } else {
    self.dropped_reads() * 100 / self.input_reads
  }
}

///|
/// Returns whether all input reads reached the output.
pub fn TransformStats::is_lossless(self : TransformStats) -> Bool {
  self.input_reads == self.kept_reads && self.dropped_reads() == 0
}

///|
/// Returns whether the counters form a complete accounting of the input.
pub fn TransformStats::is_consistent(self : TransformStats) -> Bool {
  self.input_reads == self.kept_reads + self.dropped_reads()
}

///|
pub struct PipelineConfig {
  filters : FilterConfig
  trim : TrimConfig?
} derive(Debug, Eq)
