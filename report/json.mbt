///|
fn json_escape(value : String) -> String {
  value
  .replace_all(old="\\", new="\\\\")
  .replace_all(old="\"", new="\\\"")
  .replace_all(old="\n", new="\\n")
}

///|
/// Renders the canonical, ordered JSON representation.
pub fn to_json(report : Report) -> String {
  let metrics = report.metrics
  let duplication = report.duplication
  let overrepresented_values = duplication.overrepresented
    .map(fn(entry) {
      let (sequence, count) = entry
      "{\"sequence\":\"\{json_escape(sequence)}\",\"count\":\{count}}"
    })
    .join(",")
  let quality_values = metrics.mean_quality_by_position
    .map(fn(value) { value.to_string() })
    .join(",")
  let length_values = metrics.length_histogram
    .map(fn(bin) {
      let (length, count) = bin
      "[\{length},\{count}]"
    })
    .join(",")
  let adapter_entries = [
    for adapter in report.adapters => {
      "{\"name\":\"\{json_escape(adapter.name)}\",\"count\":\{adapter.count},\"first_position\":\{adapter.first_position}}"
    }
  ].join(",")
  let pipeline_json = match report.pipeline {
    None => ""
    Some(stats) =>
      ",\"pipeline\":{\"input_reads\":\{stats.input_reads()},\"kept_reads\":\{stats.kept_reads()},\"trimmed_reads\":\{stats.trimmed_reads()},\"dropped_low_quality\":\{stats.dropped_low_quality()},\"dropped_length\":\{stats.dropped_length()},\"dropped_n_count\":\{stats.dropped_n_count()},\"dropped_n_ratio\":\{stats.dropped_n_ratio()}}"
  }
  let quality_json = match report.quality_profile {
    None => ""
    Some(profile) =>
      ",\"quality_profile\":{\"total_bases\":\{profile.total_bases()},\"q20_bases\":\{profile.q20_bases()},\"q30_bases\":\{profile.q30_bases()},\"q40_bases\":\{profile.q40_bases()},\"zero_quality_bases\":\{profile.zero_quality_bases()},\"minimum\":\{profile.minimum()},\"maximum\":\{profile.maximum()},\"mean\":\{profile.mean()}}"
  }
  "{\"schema_version\":1,\"input_name\":\"\{json_escape(report.input_name)}\",\"metrics\":{\"total_reads\":\{metrics.total_reads},\"total_bases\":\{metrics.total_bases},\"min_length\":\{metrics.min_length},\"max_length\":\{metrics.max_length},\"mean_length\":\{metrics.mean_length},\"gc_bases\":\{metrics.gc_bases},\"n_bases\":\{metrics.n_bases},\"mean_quality_by_position\":[\{quality_values}],\"length_histogram\":[\{length_values}]},\"duplication\":{\"total_reads\":\{duplication.total_reads},\"duplicate_reads\":\{duplication.duplicate_reads},\"overrepresented\":[\{overrepresented_values}]},\"adapters\":[\{adapter_entries}]\{quality_json}\{pipeline_json}}"
}
