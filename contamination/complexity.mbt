///|
pub struct Complexity {
  distinct_bases : Int
  transitions : Int
  length : Int
} derive(Debug, Eq)

///|
pub fn Complexity::distinct_bases(self : Complexity) -> Int {
  self.distinct_bases
}

///|
pub fn Complexity::transitions(self : Complexity) -> Int {
  self.transitions
}

///|
pub fn Complexity::length(self : Complexity) -> Int {
  self.length
}

///|
pub fn sequence_complexity(sequence : String) -> Complexity {
  let seen : Array[Char] = []
  let mut transitions = 0
  let mut previous : Char? = None
  for base in sequence {
    if !seen.contains(base) {
      seen.push(base)
    }
    match previous {
      Some(value) if value != base => transitions = transitions + 1
      _ => ()
    }
    previous = Some(base)
  }
  { distinct_bases: seen.length(), transitions, length: sequence.length() }
}
