///|
/// Classifies a report using transparent non-clinical screening thresholds.
pub fn health_status(
  total_reads~ : Int,
  n_percent~ : Int,
  mean_quality~ : Int,
) -> String {
  if total_reads <= 0 {
    "empty"
  } else if n_percent > 5 || mean_quality < 20 {
    "warn"
  } else {
    "pass"
  }
}
