///|
fn cut_left(value : String, amount : Int) -> String {
  if amount <= 0 {
    value
  } else if amount >= value.length() {
    ""
  } else {
    value.sub(start=amount).to_owned()
  }
}

///|
fn cut_right(value : String, amount : Int) -> String {
  if amount <= 0 {
    value
  } else if amount >= value.length() {
    ""
  } else {
    value.sub(end=value.length() - amount).to_owned()
  }
}

///|
fn trim_adapter_left(
  sequence : String,
  quality : String,
  adapter : String,
) -> (String, String, Bool) {
  match sequence.find(adapter) {
    Some(position) =>
      (
        sequence.sub(end=position).to_owned(),
        quality.sub(end=position).to_owned(),
        true,
      )
    None => (sequence, quality, false)
  }
}

///|
fn trim_adapter_right(
  sequence : String,
  quality : String,
  adapter : String,
) -> (String, String, Bool) {
  match sequence.find(adapter) {
    Some(position) =>
      (
        sequence.sub(end=position).to_owned(),
        quality.sub(end=position).to_owned(),
        true,
      )
    None => (sequence, quality, false)
  }
}

///|
fn trim_low_quality_tail(
  sequence : String,
  quality : String,
  threshold : Int,
) -> (String, String, Bool) {
  let mut end = quality.length()
  while end > 0 && quality[end - 1].to_int() - 33 < threshold {
    end = end - 1
  }
  if end == quality.length() {
    (sequence, quality, false)
  } else {
    (sequence.sub(end~).to_owned(), quality.sub(end~).to_owned(), true)
  }
}

///|
pub fn trim_record(record : @fastq.Record, config : TrimConfig) -> TrimDecision {
  let mut sequence = record.sequence()
  let mut quality = record.quality()
  let mut changed = false
  match config.left_adapter {
    Some(adapter) => {
      let (next_sequence, next_quality, hit) = trim_adapter_left(
        sequence, quality, adapter,
      )
      sequence = next_sequence
      quality = next_quality
      changed = changed || hit
    }
    None => ()
  }
  match config.right_adapter {
    Some(adapter) => {
      let (next_sequence, next_quality, hit) = trim_adapter_right(
        sequence, quality, adapter,
      )
      sequence = next_sequence
      quality = next_quality
      changed = changed || hit
    }
    None => ()
  }
  if config.fixed_left > 0 {
    sequence = cut_left(sequence, config.fixed_left)
    quality = cut_left(quality, config.fixed_left)
    changed = true
  }
  if config.fixed_right > 0 {
    sequence = cut_right(sequence, config.fixed_right)
    quality = cut_right(quality, config.fixed_right)
    changed = true
  }
  match config.low_quality_tail {
    Some(threshold) => {
      let (next_sequence, next_quality, hit) = trim_low_quality_tail(
        sequence, quality, threshold,
      )
      sequence = next_sequence
      quality = next_quality
      changed = changed || hit
    }
    None => ()
  }
  let result = record.with_sequence(sequence~, quality~)
  if changed {
    Trimmed(result)
  } else {
    Unchanged(result)
  }
}
