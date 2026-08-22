///|
pub(all) struct Options {
  input : String
  json_path : String?
  html_path : String?
  phred_offset : Int?
  adapter_file : String?
  adapters : Array[String]
  min_length : Int?
  max_length : Int?
  min_mean_quality : Int?
  max_n_count : Int?
  max_n_ratio_percent : Int?
  left_adapter : String?
  right_adapter : String?
  trim_left : Int
  trim_right : Int
  low_quality_tail : Int?
} derive(Debug, Eq)

///|
pub(all) suberror CliError {
  MissingInput
  InvalidOption(String)
  MissingValue(String)
  InvalidPhredOffset(String)
} derive(Debug, Eq)

///|
fn parse_phred_offset(value : String) -> Int raise CliError {
  let offset = @string.parse_int(value) catch {
    _ => raise CliError::InvalidPhredOffset(value)
  }
  if offset == 33 || offset == 64 {
    offset
  } else {
    raise CliError::InvalidPhredOffset(value)
  }
}

///|
fn parse_nonnegative(value : String) -> Int raise CliError {
  let parsed = @string.parse_int(value) catch {
    _ => raise CliError::InvalidOption(value)
  }
  if parsed < 0 {
    raise CliError::InvalidOption(value)
  } else {
    parsed
  }
}

///|
pub fn parse_options(args : Array[String]) -> Options raise CliError {
  let mut input : String? = None
  let mut json_path : String? = None
  let mut html_path : String? = None
  let mut phred_offset : Int? = None
  let mut adapter_file : String? = None
  let adapters : Array[String] = []
  let mut min_length : Int? = None
  let mut max_length : Int? = None
  let mut min_mean_quality : Int? = None
  let mut max_n_count : Int? = None
  let mut max_n_ratio_percent : Int? = None
  let mut left_adapter : String? = None
  let mut right_adapter : String? = None
  let mut trim_left = 0
  let mut trim_right = 0
  let mut low_quality_tail : Int? = None
  let mut index = 0
  while index < args.length() {
    let arg = args[index]
    if arg == "--json" ||
      arg == "--html" ||
      arg == "--phred-offset" ||
      arg == "--adapter" ||
      arg == "--adapter-file" ||
      arg == "--min-length" ||
      arg == "--max-length" ||
      arg == "--min-mean-quality" ||
      arg == "--max-n-count" ||
      arg == "--max-n-ratio-percent" ||
      arg == "--left-adapter" ||
      arg == "--right-adapter" ||
      arg == "--trim-left" ||
      arg == "--trim-right" ||
      arg == "--low-quality-tail" {
      guard index + 1 < args.length() else { raise CliError::MissingValue(arg) }
      let value = args[index + 1]
      if arg == "--json" {
        json_path = Some(value)
      } else if arg == "--html" {
        html_path = Some(value)
      } else if arg == "--phred-offset" {
        phred_offset = Some(parse_phred_offset(value))
      } else if arg == "--adapter" {
        adapters.push(value)
      } else if arg == "--adapter-file" {
        adapter_file = Some(value)
      } else if arg == "--min-length" {
        min_length = Some(parse_nonnegative(value))
      } else if arg == "--max-length" {
        max_length = Some(parse_nonnegative(value))
      } else if arg == "--min-mean-quality" {
        min_mean_quality = Some(parse_nonnegative(value))
      } else if arg == "--max-n-count" {
        max_n_count = Some(parse_nonnegative(value))
      } else if arg == "--max-n-ratio-percent" {
        let ratio = parse_nonnegative(value)
        guard ratio <= 100 else { raise CliError::InvalidOption(value) }
        max_n_ratio_percent = Some(ratio)
      } else if arg == "--left-adapter" {
        left_adapter = Some(value)
      } else if arg == "--right-adapter" {
        right_adapter = Some(value)
      } else if arg == "--trim-left" {
        trim_left = parse_nonnegative(value)
      } else if arg == "--trim-right" {
        trim_right = parse_nonnegative(value)
      } else {
        low_quality_tail = Some(parse_nonnegative(value))
      }
      index = index + 2
    } else if arg.has_prefix("--") {
      raise CliError::InvalidOption(arg)
    } else {
      guard input is None else { raise CliError::InvalidOption(arg) }
      input = Some(arg)
      index = index + 1
    }
  }
  let input = match input {
    Some(path) => path
    None => raise CliError::MissingInput
  }
  {
    input,
    json_path,
    html_path,
    phred_offset,
    adapter_file,
    adapters,
    min_length,
    max_length,
    min_mean_quality,
    max_n_count,
    max_n_ratio_percent,
    left_adapter,
    right_adapter,
    trim_left,
    trim_right,
    low_quality_tail,
  }
}
