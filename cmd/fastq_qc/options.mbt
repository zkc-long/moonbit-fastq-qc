///|
pub(all) struct Options {
  input : String
  json_path : String?
  html_path : String?
  phred_offset : Int?
  adapter_file : String?
  adapters : Array[String]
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
pub fn parse_options(args : Array[String]) -> Options raise CliError {
  let mut input : String? = None
  let mut json_path : String? = None
  let mut html_path : String? = None
  let mut phred_offset : Int? = None
  let mut adapter_file : String? = None
  let adapters : Array[String] = []
  let mut index = 0
  while index < args.length() {
    let arg = args[index]
    if arg == "--json" ||
      arg == "--html" ||
      arg == "--phred-offset" ||
      arg == "--adapter" ||
      arg == "--adapter-file" {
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
      } else {
        adapter_file = Some(value)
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
  { input, json_path, html_path, phred_offset, adapter_file, adapters }
}
