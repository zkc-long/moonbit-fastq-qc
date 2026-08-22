///|
pub struct KmerProfile {
  k : Int
  total_kmers : Int
  counts : Array[(String, Int)]
  top : Array[(String, Int)]
} derive(Debug, Eq)

///|
pub fn KmerProfile::k(self : KmerProfile) -> Int {
  self.k
}

///|
pub fn KmerProfile::total_kmers(self : KmerProfile) -> Int {
  self.total_kmers
}

///|
pub fn KmerProfile::unique_kmers(self : KmerProfile) -> Int {
  self.counts.length()
}

///|
pub fn KmerProfile::top(self : KmerProfile) -> Array[(String, Int)] {
  self.top
}

///|
pub fn KmerProfile::count(self : KmerProfile, query : String) -> Int {
  for entry in self.counts {
    let (value, count) = entry
    if value == query.to_upper() {
      return count
    }
  }
  0
}

///|
pub fn KmerProfile::percent(self : KmerProfile, query : String) -> Int {
  if self.total_kmers == 0 {
    0
  } else {
    self.count(query) * 100 / self.total_kmers
  }
}

///|
fn find_kmer(counts : Array[(String, Int)], kmer : String) -> Int? {
  for index, entry in counts {
    let (value, _) = entry
    if value == kmer {
      return Some(index)
    }
  }
  None
}

///|
fn sort_kmers(values : Array[(String, Int)]) -> Unit {
  values.sort_by(fn(left, right) {
    let (left_value, left_count) = left
    let (right_value, right_count) = right
    if left_count == right_count {
      left_value.compare(right_value)
    } else {
      right_count - left_count
    }
  })
}

///|
pub fn kmer_profile(
  records : Array[@fastq.Record],
  k~ : Int,
  limit~ : Int,
) -> KmerProfile {
  let counts : Array[(String, Int)] = []
  let mut total = 0
  if k > 0 {
    for record in records {
      let sequence = record.sequence().to_upper()
      if sequence.length() >= k {
        for start in 0..<(sequence.length() - k + 1) {
          let kmer = sequence.sub(start~, end=start + k).to_owned()
          total = total + 1
          match find_kmer(counts, kmer) {
            Some(index) => {
              let (value, count) = counts[index]
              counts[index] = (value, count + 1)
            }
            None => counts.push((kmer, 1))
          }
        }
      }
    }
  }
  let ordered = counts.copy()
  sort_kmers(ordered)
  let top = if limit <= 0 {
    []
  } else if limit >= ordered.length() {
    ordered
  } else {
    ordered[:limit].to_owned()
  }
  { k, total_kmers: total, counts, top }
}
