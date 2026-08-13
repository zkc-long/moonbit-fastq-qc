///|
fn parse_adapter(value : String) -> (String, String) raise CliError {
  match value.find("=") {
    Some(index) => {
      let name = value[:index].to_owned()
      let sequence = value[index + 1:].to_owned()
      guard !name.is_empty() && !sequence.is_empty() else {
        raise CliError::InvalidOption(value)
      }
      (name, sequence)
    }
    None => raise CliError::InvalidOption(value)
  }
}

///|
fn input_is_gzip(path : String) -> Bool {
  path.has_suffix(".gz") || path.has_suffix(".gzip")
}

///|
fn parse_adapter_file(path : String) -> Array[(String, String)] raise CliError {
  let text = read_text(path)
  let adapters : Array[(String, String)] = []
  for line in text.split("\n") {
    let line = line.to_owned().replace_all(old="\r", new="")
    if !line.is_empty() && !line.has_prefix("#") {
      adapters.push(parse_adapter(line))
    }
  }
  adapters
}

///|
fn load_input(path : String) -> String raise CliError {
  if input_is_gzip(path) {
    @gzip.read_gzip_text(path) catch {
      @gzip.GzipError::ReadFailed(..) =>
        raise CliError::InvalidOption("cannot read gzip input: " + path)
    }
  } else {
    read_text(path)
  }
}

///|
pub fn run(args : Array[String]) -> String raise CliError {
  let options = parse_options(args)
  let input_text = load_input(options.input)
  let records = @fastq.parse_records(input_text) catch {
    error =>
      raise CliError::InvalidOption(
        "invalid FASTQ input: " + @debug.to_string(error),
      )
  }
  let phred_offset = match options.phred_offset {
    Some(value) => value
    None => {
      let mut detected : Int? = None
      for record in records {
        match @metrics.detect_phred_offset(record.quality) {
          Some(value) =>
            match detected {
              Some(previous) if previous != value =>
                raise CliError::InvalidOption(
                  "conflicting Phred encodings; pass --phred-offset 33 or 64",
                )
              _ => detected = Some(value)
            }
          None => ()
        }
      }
      match detected {
        Some(value) => value
        None =>
          raise CliError::InvalidOption(
            "ambiguous Phred encoding; pass --phred-offset 33 or 64",
          )
      }
    }
  }
  let metrics = @metrics.analyze(records, phred_offset~)
  let adapters = options.adapters.map(parse_adapter)
  let adapters = match options.adapter_file {
    Some(path) => {
      let file_adapters = parse_adapter_file(path)
      for adapter in file_adapters {
        adapters.push(adapter)
      }
      adapters
    }
    None => adapters
  }
  let adapter_hits = @contamination.scan_adapters(records, adapters)
  let duplication = @contamination.summarize_duplicates(records, threshold=2)
  let report = @report.make_report(
    input_name=options.input,
    metrics~,
    duplication~,
    adapters=adapter_hits,
  )
  let json = @report.to_json(report)
  let html = @report.to_html(report)
  match options.json_path {
    Some(path) => write_text(path, json)
    None => ()
  }
  match options.html_path {
    Some(path) => write_text(path, html)
    None => ()
  }
  json
}

///|
fn main {
  let args = @env.args()
  let args = if args.length() > 0 { args[1:].to_owned() } else { [] }
  let result = run(args) catch {
    error => {
      println("fastq-qc error: " + @debug.to_string(error))
      abort("fastq-qc failed")
    }
  }
  println(result)
}
