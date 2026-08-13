///|
#borrow(path, status)
extern "c" fn read_gzip_ffi(path : Bytes, status : Ref[Int]) -> Bytes = "fastq_qc_gzip_read"
