$ErrorActionPreference = "Stop"
$source = Join-Path $PSScriptRoot "..\fixtures\basic.fastq"
$destination = Join-Path $PSScriptRoot "..\fixtures\basic.fastq.gz"
$input = [System.IO.File]::OpenRead($source)
$output = [System.IO.File]::Create($destination)
try {
  $gzip = [System.IO.Compression.GzipStream]::new($output, [System.IO.Compression.CompressionLevel]::Optimal)
  try {
    $input.CopyTo($gzip)
  } finally {
    $gzip.Dispose()
  }
} finally {
  $input.Dispose()
  $output.Dispose()
}
