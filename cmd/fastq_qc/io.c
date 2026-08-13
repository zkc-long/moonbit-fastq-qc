#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#include <moonbit.h>

MOONBIT_FFI_EXPORT
moonbit_bytes_t fastq_qc_read_file(moonbit_bytes_t path, int32_t *status) {
  FILE *file = fopen((const char *)path, "rb");
  if (file == NULL) {
    *status = -1;
    return moonbit_make_bytes(0, 0);
  }
  if (fseek(file, 0, SEEK_END) != 0) {
    fclose(file);
    *status = -2;
    return moonbit_make_bytes(0, 0);
  }
  long size = ftell(file);
  if (size < 0 || size > INT32_MAX) {
    fclose(file);
    *status = -3;
    return moonbit_make_bytes(0, 0);
  }
  rewind(file);
  moonbit_bytes_t result = moonbit_make_bytes((int32_t)size, 0);
  size_t read_count = fread(result, 1, (size_t)size, file);
  int close_status = fclose(file);
  if (read_count != (size_t)size || close_status != 0) {
    *status = -4;
    return moonbit_make_bytes(0, 0);
  }
  *status = 0;
  return result;
}

MOONBIT_FFI_EXPORT
int32_t fastq_qc_write_file(
    moonbit_bytes_t path, moonbit_bytes_t content) {
  FILE *file = fopen((const char *)path, "wb");
  if (file == NULL) {
    return -1;
  }
  int32_t length = Moonbit_array_length(content);
  size_t written = fwrite(content, 1, (size_t)length, file);
  int close_status = fclose(file);
  return written == (size_t)length && close_status == 0 ? 0 : -2;
}
