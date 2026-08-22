///|
pub struct BaseProfile {
  total_bases : Int
  a : Int
  c : Int
  g : Int
  t : Int
  n : Int
  other : Int
} derive(Debug, Eq)

///|
pub fn BaseProfile::total_bases(self : BaseProfile) -> Int {
  self.total_bases
}

///|
pub fn BaseProfile::a(self : BaseProfile) -> Int {
  self.a
}

///|
pub fn BaseProfile::c(self : BaseProfile) -> Int {
  self.c
}

///|
pub fn BaseProfile::g(self : BaseProfile) -> Int {
  self.g
}

///|
pub fn BaseProfile::t(self : BaseProfile) -> Int {
  self.t
}

///|
pub fn BaseProfile::n(self : BaseProfile) -> Int {
  self.n
}

///|
pub fn BaseProfile::other(self : BaseProfile) -> Int {
  self.other
}

///|
pub fn BaseProfile::gc_percent(self : BaseProfile) -> Int {
  if self.total_bases == 0 {
    0
  } else {
    (self.g + self.c) * 100 / self.total_bases
  }
}

///|
pub fn BaseProfile::n_percent(self : BaseProfile) -> Int {
  if self.total_bases == 0 {
    0
  } else {
    self.n * 100 / self.total_bases
  }
}

///|
pub fn base_profile(records : Array[@fastq.Record]) -> BaseProfile {
  let mut total_bases = 0
  let mut a = 0
  let mut c = 0
  let mut g = 0
  let mut t = 0
  let mut n = 0
  let mut other = 0
  for record in records {
    for base in record.sequence() {
      total_bases = total_bases + 1
      match base {
        'A' | 'a' => a = a + 1
        'C' | 'c' => c = c + 1
        'G' | 'g' => g = g + 1
        'T' | 't' => t = t + 1
        'N' | 'n' => n = n + 1
        _ => other = other + 1
      }
    }
  }
  { total_bases, a, c, g, t, n, other }
}
