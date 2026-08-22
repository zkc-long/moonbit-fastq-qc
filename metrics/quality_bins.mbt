///|
pub struct QualityBins {
  total : Int
  zero : Int
  low : Int
  q20 : Int
  q30 : Int
  q40 : Int
} derive(Debug, Eq)

///|
pub fn QualityBins::total(self : QualityBins) -> Int {
  self.total
}

///|
pub fn QualityBins::zero(self : QualityBins) -> Int {
  self.zero
}

///|
pub fn QualityBins::low(self : QualityBins) -> Int {
  self.low
}

///|
pub fn QualityBins::q20(self : QualityBins) -> Int {
  self.q20
}

///|
pub fn QualityBins::q30(self : QualityBins) -> Int {
  self.q30
}

///|
pub fn QualityBins::q40(self : QualityBins) -> Int {
  self.q40
}

///|
pub fn quality_bins(quality : String, phred_offset~ : Int) -> QualityBins {
  let mut total = 0
  let mut zero = 0
  let mut low = 0
  let mut q20 = 0
  let mut q30 = 0
  let mut q40 = 0
  for char in quality {
    let value = char.to_int() - phred_offset
    let value = if value < 0 { 0 } else { value }
    total = total + 1
    if value == 0 {
      zero = zero + 1
    }
    if value < 20 {
      low = low + 1
    }
    if value >= 20 {
      q20 = q20 + 1
    }
    if value >= 30 {
      q30 = q30 + 1
    }
    if value >= 40 {
      q40 = q40 + 1
    }
  }
  { total, zero, low, q20, q30, q40 }
}
