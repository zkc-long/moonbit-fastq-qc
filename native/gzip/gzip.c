#include <limits.h>
#include <string.h>

#include <moonbit.h>
#include "zlib.h"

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
moonbit_bytes_t fastq_qc_gzip_read(moonbit_bytes_t path, int32_t *status) {
  char *path_copy = fastq_qc_copy_path(path);
  if (path_copy == NULL) {
    *status = -6;
    return moonbit_make_bytes(0, 0);
  }
  gzFile file = gzopen(path_copy, "rb");
  libc_free(path_copy);
  if (file == NULL) {
    *status = -1;
    return moonbit_make_bytes(0, 0);
  }

  size_t capacity = 4096;
  size_t length = 0;
  unsigned char *buffer = (unsigned char *)libc_malloc(capacity);
  if (buffer == NULL) {
    gzclose(file);
    *status = -2;
    return moonbit_make_bytes(0, 0);
  }

  for (;;) {
    if (length == capacity) {
      if (capacity > INT_MAX / 2) {
        libc_free(buffer);
        gzclose(file);
        *status = -3;
        return moonbit_make_bytes(0, 0);
      }
      size_t next_capacity = capacity * 2;
      unsigned char *next = (unsigned char *)libc_malloc(next_capacity);
      if (next == NULL) {
        libc_free(buffer);
        gzclose(file);
        *status = -2;
        return moonbit_make_bytes(0, 0);
      }
      memcpy(next, buffer, length);
      libc_free(buffer);
      buffer = next;
      capacity = next_capacity;
    }
    unsigned int request = (unsigned int)(capacity - length);
    int count = gzread(file, buffer + length, request);
    if (count < 0) {
      libc_free(buffer);
      gzclose(file);
      *status = -4;
      return moonbit_make_bytes(0, 0);
    }
    if (count == 0) {
      break;
    }
    length += (size_t)count;
  }

  if (gzclose(file) != Z_OK) {
    libc_free(buffer);
    *status = -5;
    return moonbit_make_bytes(0, 0);
  }
  moonbit_bytes_t result = moonbit_make_bytes((int32_t)length, 0);
  memcpy(result, buffer, length);
  libc_free(buffer);
  *status = 0;
  return result;
}
