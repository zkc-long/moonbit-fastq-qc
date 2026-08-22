///|
pub fn Record::base_count(self : Record) -> Int {
  self.sequence.length()
}

///|
pub fn Record::gc_percent(self : Record) -> Int {
  if self.sequence.is_empty() {
    0
  } else {
    let mut gc = 0
    for base in self.sequence {
      if base == 'G' || base == 'g' || base == 'C' || base == 'c' {
        gc = gc + 1
      }
    }
    gc * 100 / self.sequence.length()
  }
}

///|
pub fn Record::n_percent(self : Record) -> Int {
  if self.sequence.is_empty() {
    0
  } else {
    let mut ns = 0
    for base in self.sequence {
      if base == 'N' || base == 'n' {
        ns = ns + 1
      }
    }
    ns * 100 / self.sequence.length()
  }
}

///|
pub fn Record::is_empty(self : Record) -> Bool {
  self.sequence.is_empty()
}
