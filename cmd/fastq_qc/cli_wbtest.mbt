///|
test "parse cli options" {
  let options = parse_options([
    "fixtures/basic.fastq", "--json", "report.json", "--html", "report.html", "--phred-offset",
    "33", "--adapter", "illumina=AGATCGGAAGAGC",
  ]) catch {
    _ => panic()
  }
  inspect(options.input, content="fixtures/basic.fastq")
  @debug.debug_inspect(options.json_path, content="Some(\"report.json\")")
  @debug.debug_inspect(options.html_path, content="Some(\"report.html\")")
  @debug.debug_inspect(options.phred_offset, content="Some(33)")
  @debug.debug_inspect(options.adapter_file, content="None")
  @debug.debug_inspect(options.adapters, content="[\"illumina=AGATCGGAAGAGC\"]")
}

///|
test "parse cli accepts adapter file" {
  let options = parse_options(["input.fastq", "--adapter-file", "adapters.txt"]) catch {
    _ => panic()
  }
  @debug.debug_inspect(options.adapter_file, content="Some(\"adapters.txt\")")
}

///|
test "parse cli rejects missing input" {
  try parse_options(["--json", "report.json"]) catch {
    error => @debug.debug_inspect(error, content="MissingInput")
  } noraise {
    _ => panic()
  }
}

///|
test "parse cli rejects unknown option" {
  try parse_options(["input.fastq", "--wat"]) catch {
    error => @debug.debug_inspect(error, content="InvalidOption(\"--wat\")")
  } noraise {
    _ => panic()
  }
}

///|
test "runs the synthetic fixture and emits deterministic json" {
  let json = run(["fixtures/basic.fastq", "--phred-offset", "33"]) catch {
    _ => panic()
  }
  assert_true(json.contains("\"total_reads\":4"))
  assert_true(json.contains("\"duplicate_reads\":1"))
}

///|
test "parses preprocessing thresholds and trim options" {
  let options = parse_options([
    "input.fastq", "--min-length", "5", "--max-n-count", "2", "--min-mean-quality",
    "20", "--left-adapter", "ADAPTER", "--trim-left", "1", "--low-quality-tail",
    "10",
  ]) catch {
    _ => panic()
  }
  @debug.debug_inspect(options.min_length, content="Some(5)")
  @debug.debug_inspect(options.max_n_count, content="Some(2)")
  @debug.debug_inspect(options.left_adapter, content="Some(\"ADAPTER\")")
  @debug.debug_inspect(options.trim_left, content="1")
}

///|
test "rejects an impossible N ratio" {
  try parse_options(["input.fastq", "--max-n-ratio-percent", "101"]) catch {
    error => @debug.debug_inspect(error, content="InvalidOption(\"101\")")
  } noraise {
    _ => panic()
  }
}

///|
test "rejects negative trim length" {
  try parse_options(["input.fastq", "--trim-left", "-1"]) catch {
    error => @debug.debug_inspect(error, content="InvalidOption(\"-1\")")
  } noraise {
    _ => panic()
  }
}
