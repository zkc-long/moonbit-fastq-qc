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
