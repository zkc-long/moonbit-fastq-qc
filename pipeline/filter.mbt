///|
fn mean_quality(record : @fastq.Record) -> Int {
  if record.quality().is_empty() {
    0
  } else {
    let total = record
      .quality()
      .fold(init=0, fn(sum, char) { sum + char.to_int() - 33 })
    total / record.quality().length()
  }
}

///|
fn n_count(record : @fastq.Record) -> Int {
  record
  .sequence()
  .fold(init=0, fn(total, base) {
    if base == 'N' || base == 'n' {
      total + 1
    } else {
      total
    }
  })
}

///|
pub fn apply_filters(
  record : @fastq.Record,
  config : FilterConfig,
) -> FilterDecision {
  let length = record.sequence().length()
  match config.min_length {
    Some(minimum) if length < minimum =>
      return Drop(LengthTooShort(actual=length, minimum~))
    _ => ()
  }
  match config.max_length {
    Some(maximum) if length > maximum =>
      return Drop(LengthTooLong(actual=length, maximum~))
    _ => ()
  }
  match config.min_mean_quality {
    Some(minimum) => {
      let actual = mean_quality(record)
      if actual < minimum {
        return Drop(MeanQualityTooLow(actual~, minimum~))
      }
    }
    None => ()
  }
  let ns = n_count(record)
  match config.max_n_count {
    Some(maximum) if ns > maximum =>
      return Drop(NCountExceeded(actual=ns, maximum~))
    _ => ()
  }
  match config.max_n_ratio_percent {
    Some(maximum) if length > 0 && ns * 100 > length * maximum =>
      return Drop(NRatioExceeded(actual=ns * 100 / length, maximum~))
    _ => ()
  }
  Keep(record)
}
