///|
fn window_mean(quality : String, start : Int, end : Int, offset : Int) -> Int {
  let mut total = 0
  for index in start..<end {
    total = total + quality[index].to_int() - offset
  }
  total / (end - start)
}

///|
/// Returns one-based inclusive coordinates for windows below a mean threshold.
pub fn low_quality_windows(
  records : Array[@fastq.Record],
  window~ : Int,
  minimum_mean~ : Int,
  phred_offset~ : Int,
) -> Array[(Int, Int)] {
  let result : Array[(Int, Int)] = []
  if window <= 0 {
    return result
  }
  for record in records {
    let quality = record.quality()
    if quality.length() >= window {
      for start in 0..<(quality.length() - window + 1) {
        let end = start + window
        if window_mean(quality, start, end, phred_offset) < minimum_mean {
          let span = (start + 1, end)
          if !result.contains(span) {
            result.push(span)
          }
        }
      }
    }
  }
  result
}
