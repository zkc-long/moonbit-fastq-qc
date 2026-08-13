///|
test "aggregates length base and quality statistics" {
  let records = try! @fastq.parse_records(
    "@r1\nACGT\n+\nIIII\n@r2\nNN\n+\n!!\n",
  )
  let summary = analyze(records, phred_offset=33)
  inspect(summary.total_reads, content="2")
  inspect(summary.total_bases, content="6")
  inspect(summary.min_length, content="2")
  inspect(summary.max_length, content="4")
  inspect(summary.mean_length, content="3")
  inspect(summary.gc_bases, content="2")
  inspect(summary.n_bases, content="2")
  debug_inspect(summary.mean_quality_by_position, content="[20, 20, 40, 40]")
  debug_inspect(summary.length_histogram, content="[(2, 1), (4, 1)]")
}

///|
test "detects unambiguous Phred offsets" {
  debug_inspect(detect_phred_offset("!!!!"), content="Some(33)")
  debug_inspect(detect_phred_offset("hhhh"), content="Some(64)")
  debug_inspect(detect_phred_offset("IIII"), content="None")
}
