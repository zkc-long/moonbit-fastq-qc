///|
pub(all) suberror GzipError {
  ReadFailed(path~ : String, status~ : Int)
} derive(Debug, Eq)

///|
/// Reads a gzip-compressed UTF-8 text file into a MoonBit String.
pub fn read_gzip_text(path : String) -> String raise GzipError {
  let status = Ref(0)
  let bytes = read_gzip_ffi(@utf8.encode(path), status)
  guard status.val == 0 else {
    raise GzipError::ReadFailed(path~, status=status.val)
  }
  @utf8.decode_lossy(bytes)
}
