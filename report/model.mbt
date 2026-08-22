///|
pub struct Report {
  input_name : String
  metrics : @metrics.Summary
  duplication : @contamination.DuplicationSummary
  adapters : Array[@contamination.AdapterHit]
  pipeline : @pipeline.TransformStats?
  quality_profile : @metrics.QualityProfile?
} derive(Debug, Eq)

///|
/// Constructs the stable report model used by every renderer.
pub fn make_report(
  input_name~ : String,
  metrics~ : @metrics.Summary,
  duplication~ : @contamination.DuplicationSummary,
  adapters~ : Array[@contamination.AdapterHit],
) -> Report {
  {
    input_name,
    metrics,
    duplication,
    adapters,
    pipeline: None,
    quality_profile: None,
  }
}

///|
pub fn make_report_with_pipeline(
  base : Report,
  pipeline~ : @pipeline.TransformStats,
) -> Report {
  { ..base, pipeline: Some(pipeline) }
}

///|
pub fn make_report_with_quality(
  base : Report,
  quality~ : @metrics.QualityProfile,
) -> Report {
  { ..base, quality_profile: Some(quality) }
}
