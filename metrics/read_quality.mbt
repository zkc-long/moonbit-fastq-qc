///|
pub struct ReadQuality {
  length : Int
  minimum : Int
  maximum : Int
  mean : Int
  q20 : Int
  q30 : Int
} derive(Debug, Eq)

///|
pub fn ReadQuality::length(self : ReadQuality) -> Int {
  self.length
}

///|
pub fn ReadQuality::minimum(self : ReadQuality) -> Int {
  self.minimum
}

///|
pub fn ReadQuality::maximum(self : ReadQuality) -> Int {
  self.maximum
}

///|
pub fn ReadQuality::mean(self : ReadQuality) -> Int {
  self.mean
}

///|
pub fn ReadQuality::q20(self : ReadQuality) -> Int {
  self.q20
}

///|
pub fn ReadQuality::q30(self : ReadQuality) -> Int {
  self.q30
}

///|
fn summarize_quality(quality : String, offset : Int) -> ReadQuality {
  let mut total = 0
  let mut sum = 0
  let mut minimum = 0
  let mut maximum = 0
  let mut q20 = 0
  let mut q30 = 0
  for char in quality {
    let value = char.to_int() - offset
    if total == 0 || value < minimum {
      minimum = value
    }
    if total == 0 || value > maximum {
      maximum = value
    }
    if value >= 20 {
      q20 = q20 + 1
    }
    if value >= 30 {
      q30 = q30 + 1
    }
    total = total + 1
    sum = sum + value
  }
  {
    length: total,
    minimum: if total == 0 {
      0
    } else {
      minimum
    },
    maximum: if total == 0 {
      0
    } else {
      maximum
    },
    mean: if total == 0 {
      0
    } else {
      sum / total
    },
    q20,
    q30,
  }
}

///|
pub fn read_quality_summary(
  records : Array[@fastq.Record],
  phred_offset~ : Int,
) -> Array[ReadQuality] {
  records.map(fn(record) { summarize_quality(record.quality(), phred_offset) })
}
