///|
fn grow_to(values : Array[Int], size : Int) -> Unit {
  while values.length() < size {
    values.push(0)
  }
}

///|
fn add_length_bin(bins : Array[(Int, Int)], length : Int) -> Unit {
  let mut found = false
  for index, bin in bins {
    let (value, count) = bin
    if value == length {
      bins[index] = (value, count + 1)
      found = true
    }
  }
  if !found {
    bins.push((length, 1))
  }
}

///|
/// Aggregates validated FASTQ records in one pass using the supplied offset.
pub fn analyze(records : Array[@fastq.Record], phred_offset~ : Int) -> Summary {
  if records.length() == 0 {
    return empty_summary()
  }
  let mut total_bases = 0
  let mut min_length = records[0].sequence.length()
  let mut max_length = 0
  let mut gc_bases = 0
  let mut n_bases = 0
  let quality_sums : Array[Int] = []
  let quality_counts : Array[Int] = []
  let length_histogram : Array[(Int, Int)] = []
  for record in records {
    let length = record.sequence.length()
    total_bases = total_bases + length
    if length < min_length {
      min_length = length
    }
    if length > max_length {
      max_length = length
    }
    add_length_bin(length_histogram, length)
    for base in record.sequence {
      match base {
        'G' | 'C' | 'g' | 'c' => gc_bases = gc_bases + 1
        'N' | 'n' => n_bases = n_bases + 1
        _ => ()
      }
    }
    let mut position = 0
    for char in record.quality {
      grow_to(quality_sums, position + 1)
      grow_to(quality_counts, position + 1)
      quality_sums[position] = quality_sums[position] +
        char.to_int() -
        phred_offset
      quality_counts[position] = quality_counts[position] + 1
      position = position + 1
    }
  }
  length_histogram.sort_by(fn(left_bin, right_bin) {
    let (left, _) = left_bin
    let (right, _) = right_bin
    left - right
  })
  let mean_quality_by_position : Array[Int] = []
  for index, sum in quality_sums {
    mean_quality_by_position.push(sum / quality_counts[index])
  }
  {
    total_reads: records.length(),
    total_bases,
    min_length,
    max_length,
    mean_length: total_bases / records.length(),
    gc_bases,
    n_bases,
    mean_quality_by_position,
    length_histogram,
  }
}
