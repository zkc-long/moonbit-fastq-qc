///|
/// Quality distribution and threshold counts for a collection of reads.
pub struct QualityProfile {
  total_bases : Int
  q20_bases : Int
  q30_bases : Int
  q40_bases : Int
  zero_quality_bases : Int
  minimum : Int
  maximum : Int
  sum : Int
  histogram : Array[Int]
} derive(Debug, Eq)

///|
pub fn QualityProfile::new(
  total_bases~ : Int,
  q20_bases~ : Int,
  q30_bases~ : Int,
  q40_bases~ : Int,
  zero_quality_bases~ : Int,
  minimum~ : Int,
  maximum~ : Int,
  mean~ : Int,
) -> QualityProfile {
  {
    total_bases,
    q20_bases,
    q30_bases,
    q40_bases,
    zero_quality_bases,
    minimum,
    maximum,
    sum: mean * total_bases,
    histogram: [],
  }
}

///|
pub fn QualityProfile::total_bases(self : QualityProfile) -> Int {
  self.total_bases
}

///|
pub fn QualityProfile::q20_bases(self : QualityProfile) -> Int {
  self.q20_bases
}

///|
pub fn QualityProfile::q30_bases(self : QualityProfile) -> Int {
  self.q30_bases
}

///|
pub fn QualityProfile::q40_bases(self : QualityProfile) -> Int {
  self.q40_bases
}

///|
pub fn QualityProfile::zero_quality_bases(self : QualityProfile) -> Int {
  self.zero_quality_bases
}

///|
pub fn QualityProfile::minimum(self : QualityProfile) -> Int {
  self.minimum
}

///|
pub fn QualityProfile::maximum(self : QualityProfile) -> Int {
  self.maximum
}

///|
pub fn QualityProfile::mean(self : QualityProfile) -> Int {
  if self.total_bases == 0 {
    0
  } else {
    self.sum / self.total_bases
  }
}

///|
pub fn QualityProfile::histogram_at(
  self : QualityProfile,
  quality : Int,
) -> Int {
  if quality < 0 || quality >= self.histogram.length() {
    0
  } else {
    self.histogram[quality]
  }
}

///|
fn percent(value : Int, total : Int) -> Int {
  if total == 0 {
    0
  } else {
    value * 100 / total
  }
}

///|
pub fn QualityProfile::q20_percent(self : QualityProfile) -> Int {
  percent(self.q20_bases, self.total_bases)
}

///|
pub fn QualityProfile::q30_percent(self : QualityProfile) -> Int {
  percent(self.q30_bases, self.total_bases)
}

///|
pub fn QualityProfile::q40_percent(self : QualityProfile) -> Int {
  percent(self.q40_bases, self.total_bases)
}

///|
pub fn QualityProfile::zero_percent(self : QualityProfile) -> Int {
  percent(self.zero_quality_bases, self.total_bases)
}

///|
fn grow_histogram(histogram : Array[Int], quality : Int) -> Unit {
  while histogram.length() <= quality {
    histogram.push(0)
  }
}

///|
/// Computes threshold counts using the supplied Phred offset.
pub fn quality_profile(
  records : Array[@fastq.Record],
  phred_offset~ : Int,
) -> QualityProfile {
  let histogram : Array[Int] = []
  let mut total_bases = 0
  let mut q20_bases = 0
  let mut q30_bases = 0
  let mut q40_bases = 0
  let mut zero_quality_bases = 0
  let mut minimum = 0
  let mut maximum = 0
  let mut sum = 0
  for record in records {
    for char in record.quality() {
      let quality = char.to_int() - phred_offset
      grow_histogram(histogram, if quality < 0 { 0 } else { quality })
      let bin = if quality < 0 { 0 } else { quality }
      histogram[bin] = histogram[bin] + 1
      total_bases = total_bases + 1
      sum = sum + quality
      if quality == 0 {
        zero_quality_bases = zero_quality_bases + 1
      }
      if quality >= 20 {
        q20_bases = q20_bases + 1
      }
      if quality >= 30 {
        q30_bases = q30_bases + 1
      }
      if quality >= 40 {
        q40_bases = q40_bases + 1
      }
      if total_bases == 1 || quality < minimum {
        minimum = quality
      }
      if total_bases == 1 || quality > maximum {
        maximum = quality
      }
    }
  }
  {
    total_bases,
    q20_bases,
    q30_bases,
    q40_bases,
    zero_quality_bases,
    minimum: if total_bases == 0 {
      0
    } else {
      minimum
    },
    maximum: if total_bases == 0 {
      0
    } else {
      maximum
    },
    sum,
    histogram,
  }
}
