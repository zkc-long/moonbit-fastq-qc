///|
/// Creates a validated record for transformation and library tests.
pub fn Record::new(
  name~ : String,
  sequence~ : String,
  quality~ : String,
) -> Record {
  { name, sequence, quality }
}

///|
pub fn Record::name(self : Record) -> String {
  self.name
}

///|
pub fn Record::sequence(self : Record) -> String {
  self.sequence
}

///|
pub fn Record::quality(self : Record) -> String {
  self.quality
}

///|
pub fn Record::with_sequence(
  self : Record,
  sequence~ : String,
  quality~ : String,
) -> Record {
  { name: self.name, sequence, quality }
}
