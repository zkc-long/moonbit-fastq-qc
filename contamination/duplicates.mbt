///|
fn find_sequence(counts : Array[(String, Int)], sequence : String) -> Int? {
  for index, entry in counts {
    let (value, _) = entry
    if value == sequence {
      return Some(index)
    }
  }
  None
}

///|
/// Groups upper-cased sequences and preserves the first-seen group order.
pub fn summarize_duplicates(
  reads : Array[@fastq.Record],
  threshold~ : Int,
) -> DuplicationSummary {
  let counts : Array[(String, Int)] = []
  for read in reads {
    let sequence = read.sequence.to_upper()
    match find_sequence(counts, sequence) {
      Some(index) => {
        let (value, count) = counts[index]
        counts[index] = (value, count + 1)
      }
      None => counts.push((sequence, 1))
    }
  }
  let mut duplicate_reads = 0
  let overrepresented : Array[(String, Int)] = []
  for entry in counts {
    let (sequence, count) = entry
    if count > 1 {
      duplicate_reads = duplicate_reads + count - 1
    }
    if count >= threshold {
      overrepresented.push((sequence, count))
    }
  }
  { total_reads: reads.length(), duplicate_reads, overrepresented }
}
