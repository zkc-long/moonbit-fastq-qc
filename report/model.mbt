///|
pub struct Report {
  input_name : String
  metrics : @metrics.Summary
  duplication : @contamination.DuplicationSummary
  adapters : Array[@contamination.AdapterHit]
} derive(Debug, Eq)

///|
/// Constructs the stable report model used by every renderer.
pub fn make_report(
  input_name~ : String,
  metrics~ : @metrics.Summary,
  duplication~ : @contamination.DuplicationSummary,
  adapters~ : Array[@contamination.AdapterHit],
) -> Report {
  { input_name, metrics, duplication, adapters }
}
