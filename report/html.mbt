///|
fn html_escape(value : String) -> String {
  value
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old="\"", new="&quot;")
}

///|
/// Renders a standalone report with no externally fetched assets.
pub fn to_html(report : Report) -> String {
  let metrics = report.metrics
  let input_name = html_escape(report.input_name)
  let quality_values = metrics.mean_quality_by_position
    .map(fn(value) { value.to_string() })
    .join(", ")
  let length_values = metrics.length_histogram
    .map(fn(bin) {
      let (length, count) = bin
      "\{length}:\{count}"
    })
    .join(", ")
  let duplicate_values = report.duplication.overrepresented
    .map(fn(entry) {
      let (sequence, count) = entry
      "\{html_escape(sequence)}:\{count}"
    })
    .join(", ")
  let pipeline_rows = match report.pipeline {
    None => ""
    Some(stats) =>
      "<tr><td>Input reads</td><td>\{stats.input_reads()}</td></tr><tr><td>Kept reads</td><td>\{stats.kept_reads()}</td></tr><tr><td>Trimmed reads</td><td>\{stats.trimmed_reads()}</td></tr><tr><td>Dropped low quality</td><td>\{stats.dropped_low_quality()}</td></tr><tr><td>Dropped length</td><td>\{stats.dropped_length()}</td></tr><tr><td>Dropped N count</td><td>\{stats.dropped_n_count()}</td></tr><tr><td>Dropped N ratio</td><td>\{stats.dropped_n_ratio()}</td></tr>"
  }
  let quality_rows = match report.quality_profile {
    None => ""
    Some(profile) =>
      "<tr><td>Total quality bases</td><td>\{profile.total_bases()}</td></tr><tr><td>Q20 bases</td><td>\{profile.q20_bases()}</td></tr><tr><td>Q30 bases</td><td>\{profile.q30_bases()}</td></tr><tr><td>Q40 bases</td><td>\{profile.q40_bases()}</td></tr><tr><td>Zero quality bases</td><td>\{profile.zero_quality_bases()}</td></tr><tr><td>Quality range</td><td>\{profile.minimum()}..\{profile.maximum()}</td></tr><tr><td>Mean quality</td><td>\{profile.mean()}</td></tr>"
  }
  let json = to_json(report).replace_all(old="<", new="\\u003c")
  let output =
    $|<!doctype html>
    $|<html lang="en"><head><meta charset="utf-8"><title>moonbit-fastq-qc</title>
    $|<style>body{font:16px system-ui;margin:2rem;max-width:60rem}table{border-collapse:collapse}th,td{padding:.4rem .7rem;border:1px solid #ccc;text-align:left}</style></head>
    $|<body><h1>moonbit-fastq-qc</h1><p>Input: <strong>\{input_name}</strong></p>
    $|<table><thead><tr><th>Metric</th><th>Value</th></tr></thead><tbody>
    $|<tr><td>Reads</td><td>\{metrics.total_reads}</td></tr><tr><td>Bases</td><td>\{metrics.total_bases}</td></tr>
    $|<tr><td>GC bases</td><td>\{metrics.gc_bases}</td></tr><tr><td>N bases</td><td>\{metrics.n_bases}</td></tr>
    $|<tr><td>Mean quality by position</td><td>\{quality_values}</td></tr>
    $|<tr><td>Length histogram</td><td>\{length_values}</td></tr>
    $|<tr><td>Overrepresented sequences</td><td>\{duplicate_values}</td></tr>
    $|\{quality_rows}
    $|\{pipeline_rows}
    $|</tbody></table><script type="application/json" id="fastq-qc-report">\{json}</script></body></html>
    $|
  output
}
