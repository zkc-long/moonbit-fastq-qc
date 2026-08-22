///|
fn reason_label(reason : FilterReason) -> String {
  match reason {
    LengthTooShort(..) | LengthTooLong(..) => "length"
    MeanQualityTooLow(..) => "quality"
    NCountExceeded(..) => "n_count"
    NRatioExceeded(..) => "n_ratio"
  }
}

///|
/// Produces a deterministic per-read audit trace without changing records.
pub fn trace_filters(
  records : Array[@fastq.Record],
  config : FilterConfig,
) -> Array[(String, String)] {
  let trace : Array[(String, String)] = []
  for record in records {
    let action = match apply_filters(record, config) {
      Keep(_) => "kept"
      Drop(reason) => reason_label(reason)
    }
    trace.push((record.name(), action))
  }
  trace
}
