///|
fn empty_stats(input_reads : Int) -> TransformStats {
  {
    input_reads,
    kept_reads: 0,
    trimmed_reads: 0,
    dropped_low_quality: 0,
    dropped_length: 0,
    dropped_n_count: 0,
    dropped_n_ratio: 0,
  }
}

///|
fn add_drop(stats : TransformStats, reason : FilterReason) -> TransformStats {
  match reason {
    LengthTooShort(..) | LengthTooLong(..) =>
      { ..stats, dropped_length: stats.dropped_length + 1 }
    MeanQualityTooLow(..) =>
      { ..stats, dropped_low_quality: stats.dropped_low_quality + 1 }
    NCountExceeded(..) =>
      { ..stats, dropped_n_count: stats.dropped_n_count + 1 }
    NRatioExceeded(..) =>
      { ..stats, dropped_n_ratio: stats.dropped_n_ratio + 1 }
  }
}

///|
fn add_kept(
  stats : TransformStats,
  record : @fastq.Record,
  kept : Array[@fastq.Record],
) -> TransformStats {
  kept.push(record)
  {
    input_reads: stats.input_reads,
    kept_reads: stats.kept_reads + 1,
    trimmed_reads: stats.trimmed_reads,
    dropped_low_quality: stats.dropped_low_quality,
    dropped_length: stats.dropped_length,
    dropped_n_count: stats.dropped_n_count,
    dropped_n_ratio: stats.dropped_n_ratio,
  }
}

///|
pub fn process_records(
  records : Array[@fastq.Record],
  config : PipelineConfig,
) -> PipelineResult {
  let kept : Array[@fastq.Record] = []
  let mut stats = empty_stats(records.length())
  for record in records {
    let transformed = match config.trim {
      Some(trim_config) => trim_record(record, trim_config)
      None => Unchanged(record)
    }
    let candidate = match transformed {
      Unchanged(value) => value
      Trimmed(value) => {
        stats = { ..stats, trimmed_reads: stats.trimmed_reads + 1 }
        value
      }
    }
    match apply_filters(candidate, config.filters) {
      Keep(value) => stats = add_kept(stats, value, kept)
      Drop(reason) => stats = add_drop(stats, reason)
    }
  }
  { kept, stats }
}
