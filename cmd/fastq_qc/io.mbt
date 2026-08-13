///|
#borrow(path, status)
extern "c" fn read_file_ffi(path : Bytes, status : Ref[Int]) -> Bytes = "fastq_qc_read_file"

///|
#borrow(path, content)
extern "c" fn write_file_ffi(path : Bytes, content : Bytes) -> Int = "fastq_qc_write_file"

///|
pub fn read_text(path : String) -> String raise CliError {
  let status = Ref(0)
  let bytes = read_file_ffi(@utf8.encode(path), status)
  guard status.val == 0 else {
    raise CliError::InvalidOption("cannot read input: " + path)
  }
  @utf8.decode_lossy(bytes)
}

///|
pub fn write_text(path : String, content : String) -> Unit raise CliError {
  let status = write_file_ffi(@utf8.encode(path), @utf8.encode(content))
  guard status == 0 else {
    raise CliError::InvalidOption("cannot write output: " + path)
  }
}
