///|
pub struct LengthProfile {
  reads : Int
  minimum : Int
  maximum : Int
  mean : Int
  sorted_lengths : Array[Int]
} derive(Debug, Eq)

///|
pub fn LengthProfile::reads(self : LengthProfile) -> Int {
  self.reads
}

///|
pub fn LengthProfile::minimum(self : LengthProfile) -> Int {
  self.minimum
}

///|
pub fn LengthProfile::maximum(self : LengthProfile) -> Int {
  self.maximum
}

///|
pub fn LengthProfile::mean(self : LengthProfile) -> Int {
  self.mean
}

///|
pub fn LengthProfile::count_at(self : LengthProfile, length : Int) -> Int {
  let mut count = 0
  for value in self.sorted_lengths {
    if value == length {
      count = count + 1
    }
  }
  count
}

///|
pub fn LengthProfile::median(self : LengthProfile) -> Int {
  if self.sorted_lengths.is_empty() {
    0
  } else if self.sorted_lengths.length() % 2 == 1 {
    self.sorted_lengths[self.sorted_lengths.length() / 2]
  } else {
    let right = self.sorted_lengths.length() / 2
    (self.sorted_lengths[right - 1] + self.sorted_lengths[right]) / 2
  }
}

///|
pub fn LengthProfile::percentile(self : LengthProfile, percentile : Int) -> Int {
  if self.sorted_lengths.is_empty() || percentile < 0 || percentile > 100 {
    0
  } else {
    let index = (self.sorted_lengths.length() - 1) * percentile / 100
    self.sorted_lengths[index]
  }
}

///|
pub fn length_profile(records : Array[@fastq.Record]) -> LengthProfile {
  let lengths : Array[Int] = []
  let mut total = 0
  for record in records {
    let length = record.sequence().length()
    lengths.push(length)
    total = total + length
  }
  lengths.sort()
  let minimum = if lengths.is_empty() { 0 } else { lengths[0] }
  let maximum = if lengths.is_empty() {
    0
  } else {
    lengths[lengths.length() - 1]
  }
  {
    reads: lengths.length(),
    minimum,
    maximum,
    mean: if lengths.is_empty() {
      0
    } else {
      total / lengths.length()
    },
    sorted_lengths: lengths,
  }
}
