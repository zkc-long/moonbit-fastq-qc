///|
fn sample_report(input_name : String) -> Report {
  make_report(
    input_name~,
    metrics=@metrics.make_summary(
      total_reads=2,
      total_bases=6,
      min_length=2,
      max_length=4,
      mean_length=3,
      gc_bases=2,
      n_bases=2,
      mean_quality_by_position=[20, 20, 40, 40],
      length_histogram=[(2, 1), (4, 1)],
    ),
    duplication=@contamination.make_duplication_summary(
      total_reads=2,
      duplicate_reads=0,
      overrepresented=[("AC", 2)],
    ),
    adapters=[],
  )
}

///|
test "renders an ordered JSON report" {
  let report = sample_report("synthetic.fastq")
  inspect(
    to_json(report),
    content="{\"schema_version\":1,\"input_name\":\"synthetic.fastq\",\"metrics\":{\"total_reads\":2,\"total_bases\":6,\"min_length\":2,\"max_length\":4,\"mean_length\":3,\"gc_bases\":2,\"n_bases\":2,\"mean_quality_by_position\":[20,20,40,40],\"length_histogram\":[[2,1],[4,1]]},\"duplication\":{\"total_reads\":2,\"duplicate_reads\":0,\"overrepresented\":[{\"sequence\":\"AC\",\"count\":2}]},\"adapters\":[]}",
  )
}

///|
test "escapes HTML and does not load remote resources" {
  let html = to_html(sample_report("x<&\".fastq"))
  assert_true(html.contains("x&lt;&amp;&quot;.fastq"))
  assert_false(html.contains("http://"))
  assert_false(html.contains("https://"))
  assert_true(html.contains("moonbit-fastq-qc"))
}
