///|
/// Counts exact adapter matches and records the first observed position.
pub fn scan_adapters(
  reads : Array[@fastq.Record],
  adapters : Array[(String, String)],
) -> Array[AdapterHit] {
  let hits : Array[AdapterHit] = []
  for adapter in adapters {
    let (name, sequence) = adapter
    let mut count = 0
    let mut first_position = -1
    for read in reads {
      if read.sequence.find(sequence) is Some(position) {
        count = count + 1
        if first_position < 0 {
          first_position = position
        }
      }
    }
    hits.push({ name, count, first_position })
  }
  hits
}
