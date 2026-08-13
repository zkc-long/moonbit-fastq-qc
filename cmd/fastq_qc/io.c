#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>

#include <moonbit.h>

static char *fastq_qc_copy_path(moonbit_bytes_t path) {
  int32_t length = Moonbit_array_length(path);
  char *copy = (char *)libc_malloc((size_t)length + 1);
  if (copy == NULL) {
    return NULL;
  }
  memcpy(copy, path, (size_t)length);
  copy[length] = '\0';
  return copy;
}

MOONBIT_FFI_EXPORT
moonbit_bytes_t fastq_qc_read_file(moonbit_bytes_t path, int32_t *status) {
  char *path_copy = fastq_qc_copy_path(path);
  if (path_copy == NULL) {
    *status = -5;
    return moonbit_make_bytes(0, 0);
  }
  FILE *file = fopen(path_copy, "rb");
  libc_free(path_copy);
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
  unsigned char *buffer = (unsigned char *)libc_malloc((size_t)size);
  if (buffer == NULL && size != 0) {
    fclose(file);
    *status = -5;
    return moonbit_make_bytes(0, 0);
  }
  size_t read_count = fread(buffer, 1, (size_t)size, file);
  int close_status = fclose(file);
  if (read_count != (size_t)size || close_status != 0) {
    libc_free(buffer);
    *status = -4;
    return moonbit_make_bytes(0, 0);
  }
  moonbit_bytes_t result = moonbit_make_bytes_raw((int32_t)size);
  if (size != 0) {
    memcpy(result, buffer, (size_t)size);
  }
  libc_free(buffer);
  *status = 0;
  return result;
}

MOONBIT_FFI_EXPORT
int32_t fastq_qc_write_file(
    moonbit_bytes_t path, moonbit_bytes_t content) {
  char *path_copy = fastq_qc_copy_path(path);
  if (path_copy == NULL) {
    return -3;
  }
  FILE *file = fopen(path_copy, "wb");
  libc_free(path_copy);
  if (file == NULL) {
    return -1;
  }
  int32_t length = Moonbit_array_length(content);
  size_t written = fwrite(content, 1, (size_t)length, file);
  int close_status = fclose(file);
  return written == (size_t)length && close_status == 0 ? 0 : -2;
}
